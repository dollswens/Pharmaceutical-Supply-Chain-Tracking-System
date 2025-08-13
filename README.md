# Pharmaceutical Supply Chain Tracking System

A blockchain-based pharmaceutical supply chain tracking system built with Clarity smart contracts to ensure drug authenticity, safety, and transparency from manufacturing to patient delivery.

## Overview

This system prevents counterfeit drugs from entering the supply chain by providing immutable tracking of medications throughout their journey. It ensures proper storage conditions, monitors expiration dates, enables rapid recalls, and provides complete transparency in drug pricing and distribution.

## Key Features

### 🔒 Anti-Counterfeiting
- Unique drug identification and authentication
- Immutable manufacturing records
- Verification at each supply chain step

### 📦 Complete Traceability
- Track medications from manufacturing to patient delivery
- Real-time location and custody tracking
- Complete audit trail for regulatory compliance

### 🌡️ Storage Condition Monitoring
- Temperature and humidity tracking
- Automated alerts for storage violations
- Quality assurance throughout the supply chain

### ⚠️ Rapid Recall System
- Instant identification of affected batches
- Automated notification to all stakeholders
- Complete recall traceability and reporting

### 💰 Pricing Transparency
- Clear pricing at each supply chain level
- Prevention of price manipulation
- Regulatory compliance reporting

## Smart Contracts

### 1. Drug Registry (`drug-registry.clar`)
- Central registry for all pharmaceutical products
- Drug registration and approval tracking
- Manufacturer authorization management

### 2. Manufacturer (`manufacturer.clar`)
- Manufacturing batch creation and tracking
- Quality control record management
- Production facility verification

### 3. Distributor (`distributor.clar`)
- Distribution chain management
- Inventory tracking and transfers
- Storage condition monitoring

### 4. Pharmacy (`pharmacy.clar`)
- Retail pharmacy operations
- Patient dispensing records
- Prescription verification

### 5. Recall System (`recall-system.clar`)
- Emergency recall initiation and management
- Affected batch identification
- Stakeholder notification system

## Architecture

\`\`\`
Manufacturing → Distribution → Pharmacy → Patient
↓              ↓           ↓
Drug Registry ← Recall System → Monitoring
\`\`\`

## Data Flow

1. **Drug Registration**: Manufacturers register drugs in the central registry
2. **Manufacturing**: Batch creation with quality control data
3. **Distribution**: Transfer tracking with storage condition monitoring
4. **Retail**: Pharmacy inventory management and patient dispensing
5. **Monitoring**: Continuous tracking and recall capability

## Storage Conditions

The system monitors critical storage parameters:
- Temperature ranges (2-8°C for refrigerated, 15-25°C for room temperature)
- Humidity levels (< 60% RH)
- Light exposure protection
- Expiration date tracking

## Recall Process

1. **Initiation**: Authorized parties can initiate recalls
2. **Identification**: System identifies all affected batches
3. **Notification**: Automatic alerts to all stakeholders
4. **Tracking**: Monitor recall progress and completion
5. **Reporting**: Generate compliance reports

## Getting Started

### Prerequisites
- Clarinet CLI
- Node.js and npm
- Stacks blockchain testnet access

### Installation

\`\`\`bash
# Clone the repository
git clone <repository-url>
cd pharma-supply-chain

# Install dependencies
npm install

# Run tests
npm test

# Deploy contracts
clarinet deploy
\`\`\`

### Usage

1. **Register a Drug**:
   \`\`\`clarity
   (contract-call? .drug-registry register-drug "Aspirin" "ASP001" u100)
   \`\`\`

2. **Create Manufacturing Batch**:
   \`\`\`clarity
   (contract-call? .manufacturer create-batch "ASP001" u1000 u1735689600)
   \`\`\`

3. **Transfer to Distributor**:
   \`\`\`clarity
   (contract-call? .distributor receive-batch u1 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
   \`\`\`

## Testing

The system includes comprehensive tests covering:
- Contract functionality
- Error handling
- Edge cases
- Integration scenarios

Run tests with:
\`\`\`bash
npm test
\`\`\`

## Security Considerations

- Only authorized manufacturers can register drugs
- Batch transfers require proper authorization
- Storage condition violations are immutable
- Recall authority is restricted to authorized parties

## Compliance

The system supports compliance with:
- FDA regulations
- Good Manufacturing Practice (GMP)
- Good Distribution Practice (GDP)
- Pharmacovigilance requirements

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.
