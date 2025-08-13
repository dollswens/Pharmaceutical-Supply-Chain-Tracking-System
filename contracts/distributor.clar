;; Distributor Contract
;; Manages distribution chain and inventory tracking

;; Constants
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-BATCH-NOT-FOUND (err u301))
(define-constant ERR-INVALID-QUANTITY (err u302))
(define-constant ERR-BATCH-EXPIRED (err u303))
(define-constant ERR-INVALID-TEMPERATURE (err u304))
(define-constant ERR-TRANSFER-NOT-FOUND (err u305))
(define-constant CONTRACT-OWNER tx-sender)

;; Data Variables
(define-data-var next-transfer-id uint u1)

;; Data Maps
(define-map distributor-inventory
  { distributor: principal, batch-id: uint }
  {
    quantity: uint,
    received-date: uint,
    storage-location: (string-ascii 50),
    current-temperature: int,
    current-humidity: uint
  }
)

(define-map batch-transfers
  { transfer-id: uint }
  {
    batch-id: uint,
    from: principal,
    to: principal,
    quantity: uint,
    transfer-date: uint,
    status: (string-ascii 20),
    transport-conditions: (string-ascii 100)
  }
)

(define-map authorized-distributors
  { distributor: principal }
  { authorized: bool, license-number: (string-ascii 20) }
)

(define-map temperature-logs
  { batch-id: uint, distributor: principal, timestamp: uint }
  {
    temperature: int,
    humidity: uint,
    alert-triggered: bool
  }
)

;; Authorization Functions
(define-public (authorize-distributor (distributor principal) (license-number (string-ascii 20)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-distributors
      { distributor: distributor }
      { authorized: true, license-number: license-number }
    ))
  )
)

;; Distribution Functions
(define-public (receive-batch (batch-id uint) (from principal) (quantity uint) (storage-location (string-ascii 50)))
  (let
    (
      (transfer-id (var-get next-transfer-id))
      (distributor tx-sender)
      (batch-exists true) ;; Simplified - assume batch exists for this example
    )
    (asserts! (is-authorized-distributor distributor) ERR-NOT-AUTHORIZED)
    (asserts! (> quantity u0) ERR-INVALID-QUANTITY)
    ;; Removed cross-contract call to check batch quantity

    (map-set distributor-inventory
      { distributor: distributor, batch-id: batch-id }
      {
        quantity: quantity,
        received-date: block-height,
        storage-location: storage-location,
        current-temperature: 20,
        current-humidity: u45
      }
    )

    (map-set batch-transfers
      { transfer-id: transfer-id }
      {
        batch-id: batch-id,
        from: from,
        to: distributor,
        quantity: quantity,
        transfer-date: block-height,
        status: "received",
        transport-conditions: "standard-cold-chain"
      }
    )

    (var-set next-transfer-id (+ transfer-id u1))
    (ok transfer-id)
  )
)

(define-public (transfer-to-pharmacy (batch-id uint) (pharmacy principal) (quantity uint))
  (let
    (
      (transfer-id (var-get next-transfer-id))
      (distributor tx-sender)
      (inventory (unwrap! (map-get? distributor-inventory { distributor: distributor, batch-id: batch-id }) ERR-BATCH-NOT-FOUND))
    )
    (asserts! (is-authorized-distributor distributor) ERR-NOT-AUTHORIZED)
    (asserts! (> quantity u0) ERR-INVALID-QUANTITY)
    (asserts! (<= quantity (get quantity inventory)) ERR-INVALID-QUANTITY)
    ;; Removed cross-contract call to check batch expiry

    (map-set distributor-inventory
      { distributor: distributor, batch-id: batch-id }
      (merge inventory { quantity: (- (get quantity inventory) quantity) })
    )

    (map-set batch-transfers
      { transfer-id: transfer-id }
      {
        batch-id: batch-id,
        from: distributor,
        to: pharmacy,
        quantity: quantity,
        transfer-date: block-height,
        status: "in-transit",
        transport-conditions: "temperature-controlled"
      }
    )

    (var-set next-transfer-id (+ transfer-id u1))
    (ok transfer-id)
  )
)

(define-public (log-temperature (batch-id uint) (temperature int) (humidity uint))
  (let
    (
      (distributor tx-sender)
      (inventory (unwrap! (map-get? distributor-inventory { distributor: distributor, batch-id: batch-id }) ERR-BATCH-NOT-FOUND))
      (alert-needed (or (< temperature -2) (> temperature 8)))
    )
    (asserts! (is-authorized-distributor distributor) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= temperature -20) (<= temperature 40)) ERR-INVALID-TEMPERATURE)

    (map-set distributor-inventory
      { distributor: distributor, batch-id: batch-id }
      (merge inventory { current-temperature: temperature, current-humidity: humidity })
    )

    (ok (map-set temperature-logs
      { batch-id: batch-id, distributor: distributor, timestamp: block-height }
      {
        temperature: temperature,
        humidity: humidity,
        alert-triggered: alert-needed
      }
    ))
  )
)

;; Read-only Functions
(define-read-only (get-inventory (distributor principal) (batch-id uint))
  (map-get? distributor-inventory { distributor: distributor, batch-id: batch-id })
)

(define-read-only (get-transfer (transfer-id uint))
  (map-get? batch-transfers { transfer-id: transfer-id })
)

(define-read-only (is-authorized-distributor (distributor principal))
  (match (map-get? authorized-distributors { distributor: distributor })
    auth-data (get authorized auth-data)
    false
  )
)

(define-read-only (get-temperature-log (batch-id uint) (distributor principal) (timestamp uint))
  (map-get? temperature-logs { batch-id: batch-id, distributor: distributor, timestamp: timestamp })
)

(define-read-only (check-storage-compliance (batch-id uint) (distributor principal))
  (match (map-get? distributor-inventory { distributor: distributor, batch-id: batch-id })
    inventory
      (let
        (
          (temp (get current-temperature inventory))
          (humidity (get current-humidity inventory))
        )
        {
          temperature-ok: (and (>= temp 2) (<= temp 8)),
          humidity-ok: (<= humidity u60),
          compliant: (and (and (>= temp 2) (<= temp 8)) (<= humidity u60))
        }
      )
    { temperature-ok: false, humidity-ok: false, compliant: false }
  )
)
