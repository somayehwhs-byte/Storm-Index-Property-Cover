## Overview

This pull request introduces three core smart contracts that form the foundation of the Storm Index Property Cover system - a parametric insurance platform for agricultural infrastructure built on the Stacks blockchain.

## Changes Made

### New Contracts

#### 1. Storm Oracle Contract (`storm-oracle.clar`)
- **Purpose**: Weather data feed provider for hail size and wind speed from radar networks
- **Lines of Code**: 203
- **Key Features**:
  - Authorization system for oracle operators
  - Weather event submission and tracking (hail size in mm, wind speed in km/h)
  - Location-based event indexing with latitude/longitude coordinates
  - Severity threshold checking for automated triggers
  - Historical weather data queries and aggregation

#### 2. Asset Registry Contract (`asset-registry.clar`)
- **Purpose**: Comprehensive database of insurable farm assets
- **Lines of Code**: 258
- **Key Features**:
  - Asset registration for barns, irrigation pivots, and solar panels
  - Valuation and replacement cost tracking
  - Owner-based asset portfolios
  - Location-based asset indexing
  - Metadata management (construction year, square footage, material type)
  - Asset activation/deactivation controls
  - Portfolio value aggregation

#### 3. Index Payouts Contract (`index-payouts.clar`)
- **Purpose**: Automated payout calculation and processing engine
- **Lines of Code**: 298
- **Key Features**:
  - Policy creation and management
  - Severity-based payout curves (Low: 25%, Medium: 50%, High: 75%, Extreme: 100%)
  - Automated claim submission and processing
  - Multiple severity thresholds for hail and wind
  - STX token integration for premiums and payouts
  - Contract balance management
  - Policy lifecycle tracking

## Technical Implementation

### Data Structures

**Weather Events**: Store comprehensive weather data including coordinates, measurements, timestamps, and oracle information

**Assets**: Track farm infrastructure with detailed specifications, valuations, and location data

**Policies**: Manage insurance policies with coverage amounts, premiums, block-based durations

**Claims**: Process payouts based on severity calculations and policy terms

### Payout Logic

The system implements a tiered payout structure:

- **Low Severity** (Hail ≥10mm or Wind ≥80km/h): 25% of coverage
- **Medium Severity** (Hail ≥25mm or Wind ≥120km/h): 50% of coverage
- **High Severity** (Hail ≥50mm or Wind ≥160km/h): 75% of coverage
- **Extreme Severity** (Hail ≥75mm or Wind ≥200km/h): 100% of coverage

### Security Considerations

- Owner-only functions for critical operations
- Authorization checks for oracle data submissions
- Input validation for all user-provided data
- Asset ownership verification for updates
- Policy expiration checks for claims
- Sufficient funds validation before payouts

## Testing

All contracts pass `clarinet check` with only informational warnings about unchecked data (expected for flexible input handling).

## Benefits

- **Transparency**: All payout rules encoded in immutable smart contracts
- **Speed**: Automated processing eliminates manual claims review
- **Objectivity**: Weather measurements from radar networks prevent disputes
- **Accessibility**: Blockchain-based system accessible globally
- **Efficiency**: Reduced overhead compared to traditional insurance

## Next Steps

- Deploy contracts to testnet for integration testing
- Develop frontend interface for farmers and oracles
- Integrate with weather data providers
- Implement comprehensive test suite
- Conduct security audit

## Contract Statistics

- **Total Lines**: 759 lines of Clarity code
- **Public Functions**: 20+
- **Read-Only Functions**: 25+
- **Data Maps**: 12
- **No cross-contract dependencies** (standalone architecture)
