# Decentralized Water Resource Conservation and Management System

A comprehensive blockchain-based system for managing water resources, conservation efforts, and coordinating responses to water-related challenges.

## System Overview

This system consists of five interconnected smart contracts that work together to manage water resources efficiently:

### 1. Drought Response Coordination Contract (`drought-response.clar`)
- Implements water conservation measures during shortage periods
- Tracks drought severity levels and triggers appropriate responses
- Manages emergency water allocation protocols
- Coordinates community-wide conservation efforts

### 2. Irrigation Efficiency Incentive Contract (`irrigation-incentives.clar`)
- Rewards farmers and landscapers for water-saving practices
- Tracks water usage efficiency metrics
- Distributes incentive tokens for conservation achievements
- Manages efficiency certification programs

### 3. Stormwater Management Contract (`stormwater-management.clar`)
- Coordinates flood prevention and water quality protection efforts
- Manages stormwater infrastructure projects
- Tracks water quality metrics and pollution prevention
- Handles emergency flood response coordination

### 4. Water Rights Allocation Contract (`water-rights.clar`)
- Manages competing demands for limited water resources
- Handles water rights registration and transfers
- Implements fair allocation algorithms during shortages
- Tracks water usage against allocated rights

### 5. Aquifer Protection Monitoring Contract (`aquifer-protection.clar`)
- Prevents over-pumping and contamination of groundwater sources
- Monitors groundwater levels and quality
- Manages well permits and usage tracking
- Implements protection zones and restrictions

## Key Features

- **Decentralized Governance**: Community-driven decision making for water management
- **Transparent Tracking**: All water usage and conservation efforts recorded on-chain
- **Incentive Mechanisms**: Token rewards for conservation and efficiency improvements
- **Emergency Response**: Automated triggers for drought and flood responses
- **Data Integrity**: Immutable records of water rights and usage history

## Technical Architecture

### Data Types
- Water usage measurements in gallons/liters
- Efficiency ratings as percentages
- Drought severity levels (1-5 scale)
- Water quality indices
- Geographic coordinates for monitoring points

### Access Control
- Admin functions for system configuration
- User registration for water rights holders
- Validator roles for data verification
- Emergency response coordinators

### Error Handling
- Comprehensive error codes for all failure scenarios
- Input validation for all user interactions
- Overflow protection for numerical calculations
- Authorization checks for sensitive operations

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository
2. Install dependencies:
   \`\`\`bash
   npm install
   \`\`\`

3. Run tests:
   \`\`\`bash
   npm test
   \`\`\`

4. Deploy contracts:
   \`\`\`bash
   clarinet deploy
   \`\`\`

### Usage Examples

#### Register for Water Rights
\`\`\`clarity
(contract-call? .water-rights register-water-right u1000 "Agricultural use")
\`\`\`

#### Report Water Usage
\`\`\`clarity
(contract-call? .irrigation-incentives report-usage u750 u1000)
\`\`\`

#### Declare Drought Emergency
\`\`\`clarity
(contract-call? .drought-response declare-drought-level u4)
\`\`\`

## Contract Interactions

The contracts are designed to work independently while sharing common data structures and error codes. Each contract maintains its own state and provides specific functionality for its domain.

## Testing

The system includes comprehensive tests using Vitest:
- Unit tests for each contract function
- Integration tests for cross-contract scenarios
- Edge case testing for error conditions
- Performance tests for large-scale operations

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions or support, please open an issue in the repository or contact the development team.
