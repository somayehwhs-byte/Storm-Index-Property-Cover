# Storm Index Property Cover

## Overview

Storm Index Property Cover is a parametric insurance system built on the Stacks blockchain using Clarity smart contracts. This system provides automated coverage for farm infrastructure against wind and hail damage using weather index data from radar networks.

## Description

Parametric cover for farm infrastructure against wind/hail indices. This decentralized insurance platform eliminates traditional claims processes by automatically triggering payouts based on objective weather data measurements, making coverage more accessible and transparent for agricultural operations.

## System Architecture

The Storm Index Property Cover system consists of three core smart contracts:

### 1. Storm Oracle Contract (`storm-oracle.clar`)
The storm oracle contract serves as the weather data feed provider, delivering real-time hail size and wind speed measurements from radar networks.

**Key Features:**
- Accepts verified weather data submissions from authorized oracle operators
- Records hail size measurements (in millimeters)
- Records wind speed data (in km/h)
- Maintains timestamp and location data for each weather event
- Implements access controls to ensure data integrity

### 2. Asset Registry Contract (`asset-registry.clar`)
The asset registry maintains a comprehensive database of insurable farm assets including barns, irrigation pivots, and solar panels.

**Key Features:**
- Registers farm infrastructure assets with detailed specifications
- Stores asset valuations and replacement costs
- Tracks asset locations and ownership
- Maintains asset categories (barns, pivots, panels)
- Enables asset verification and lookups

### 3. Index Payouts Contract (`index-payouts.clar`)
The index payouts contract implements the payout logic based on weather index severity and asset classification.

**Key Features:**
- Defines payout curves based on weather severity thresholds
- Calculates automated payouts for different asset classes
- Processes claims based on oracle data and registered assets
- Maintains payout history and audit trail
- Implements fair and transparent payout calculations

## How It Works

1. **Asset Registration**: Farmers register their infrastructure assets (barns, pivots, solar panels) with valuations
2. **Weather Monitoring**: The oracle continuously receives weather data from radar networks
3. **Automatic Trigger**: When wind/hail indices exceed predefined thresholds, the system automatically triggers
4. **Payout Calculation**: The system calculates payouts based on severity levels and asset classifications
5. **Automated Settlement**: Eligible policyholders receive payouts directly to their wallets

## Benefits

- **Transparency**: All rules and payouts are encoded in immutable smart contracts
- **Speed**: Automated payouts eliminate lengthy claims processes
- **Objectivity**: Weather data from radar networks removes subjective assessments
- **Accessibility**: Blockchain-based system accessible to farmers globally
- **Cost Efficiency**: Reduced administrative overhead compared to traditional insurance

## Technology Stack

- **Blockchain**: Stacks (Bitcoin Layer 2)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Data Source**: Radar network weather feeds

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/somayehwhs-byte/Storm-Index-Property-Cover.git

# Navigate to project directory
cd Storm-Index-Property-Cover

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

## Development

### Contract Structure
```
contracts/
├── storm-oracle.clar       # Weather data oracle
├── asset-registry.clar     # Asset management
└── index-payouts.clar      # Payout logic
```

### Testing
```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check

# Open Clarinet console
clarinet console
```

## Use Cases

- **Farm Infrastructure Protection**: Coverage for barns, storage facilities, and processing buildings
- **Irrigation System Coverage**: Protection for center pivot irrigation systems and equipment
- **Solar Panel Insurance**: Coverage for agricultural solar installations against hail damage
- **Multi-Asset Portfolios**: Comprehensive coverage for diverse farm infrastructure

## Security Considerations

- Oracle data is verified and restricted to authorized providers
- Asset ownership is validated during registration
- Payout calculations are transparent and auditable
- All transactions are recorded on the blockchain for accountability

## Roadmap

- [ ] Integration with multiple weather data providers
- [ ] Mobile application for farmers
- [ ] Advanced analytics dashboard
- [ ] Multi-currency support
- [ ] Expansion to additional weather parameters (drought, flood indices)

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

This project is licensed under the MIT License.

## Contact

For questions or support, please open an issue on GitHub or contact the development team.

## Acknowledgments

Built with Clarity on the Stacks blockchain, leveraging Bitcoin's security for agricultural risk management.
