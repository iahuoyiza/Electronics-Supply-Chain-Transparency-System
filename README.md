# Electronics Supply Chain Transparency System

A comprehensive blockchain-based system for tracking and verifying the entire lifecycle of electronic components, from sourcing to disposal.

## Overview

This system consists of five interconnected smart contracts that ensure transparency, ethical sourcing, and environmental compliance in electronics manufacturing:

1. **Component Origin Verification** - Tracks the source and authenticity of electronic components
2. **Conflict Minerals Tracking** - Ensures components don't contain conflict minerals
3. **Environmental Compliance Monitoring** - Tracks environmental impact during production
4. **Recycling Program Verification** - Manages proper disposal and recycling
5. **Counterfeit Prevention** - Prevents unauthorized copies and ensures authenticity

## Key Features

- **Immutable Records**: All supply chain data is permanently recorded on the blockchain
- **Multi-stakeholder Verification**: Suppliers, manufacturers, and auditors can verify compliance
- **Real-time Monitoring**: Track environmental metrics and compliance status
- **Counterfeit Protection**: Cryptographic verification of component authenticity
- **Recycling Accountability**: End-to-end tracking including proper disposal

## Contract Architecture

### Component Origin Verification Contract
- Records component manufacturing details
- Tracks supplier information and certifications
- Manages component lifecycle status
- Provides authenticity verification

### Conflict Minerals Tracking Contract
- Verifies mineral sourcing compliance
- Tracks 3TG minerals (Tin, Tantalum, Tungsten, Gold)
- Records audit results and certifications
- Manages supplier compliance status

### Environmental Compliance Monitoring Contract
- Tracks water usage, chemical discharge, and carbon emissions
- Records environmental certifications
- Monitors compliance with environmental standards
- Provides sustainability metrics

### Recycling Program Verification Contract
- Manages electronic waste disposal records
- Tracks recycling certifications
- Records proper disposal methods
- Monitors recycling program compliance

### Counterfeit Prevention Contract
- Generates unique component identifiers
- Manages authentication keys
- Tracks authorized distributors
- Prevents unauthorized reproduction

## Data Types

### Component Information
- Component ID (unique identifier)
- Manufacturer details
- Production date and location
- Material composition
- Certification status

### Environmental Metrics
- Water usage (liters)
- Chemical discharge (kg)
- Carbon emissions (kg CO2)
- Energy consumption (kWh)

### Compliance Status
- Certification level (1-5)
- Audit date
- Compliance score
- Renewal requirements

## Getting Started

### Prerequisites
- Clarinet CLI
- Node.js 18+
- Stacks blockchain testnet access

### Installation

\`\`\`bash
git clone <repository-url>
cd electronics-supply-chain
npm install
clarinet check
\`\`\`

### Running Tests

\`\`\`bash
npm test
\`\`\`

### Deployment

\`\`\`bash
clarinet deploy --testnet
\`\`\`

## Usage Examples

### Register a New Component
\`\`\`clarity
(contract-call? .component-origin register-component
"COMP-001"
"TechCorp Manufacturing"
"2024-01-15"
"Shenzhen, China"
"Silicon, Gold, Copper")
\`\`\`

### Verify Conflict Minerals Compliance
\`\`\`clarity
(contract-call? .conflict-minerals verify-compliance
"COMP-001"
true
"Certified conflict-free by RMI")
\`\`\`

### Record Environmental Data
\`\`\`clarity
(contract-call? .environmental-compliance record-metrics
"COMP-001"
u1500
u25
u180)
\`\`\`

## Security Considerations

- All contracts implement proper access controls
- Component IDs are unique and immutable
- Environmental data requires authorized reporter
- Recycling records are tamper-proof
- Counterfeit prevention uses cryptographic verification

## Compliance Standards

- RBA (Responsible Business Alliance) Code of Conduct
- OECD Due Diligence Guidance for Conflict Minerals
- ISO 14001 Environmental Management
- WEEE Directive for Electronic Waste
- IPC Standards for Electronics Manufacturing

## Contributing

Please read our contributing guidelines and submit pull requests for any improvements.

## License

This project is licensed under the MIT License.
