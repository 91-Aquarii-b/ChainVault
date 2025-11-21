# ChainVault

A comprehensive oracle smart contract for tracking cryptocurrency adoption metrics, including institutional investments, digital currency integrations, and blockchain infrastructure maturation. Built on the Stacks blockchain using Clarity.

## Overview

ChainVault serves as a decentralized oracle that aggregates and verifies real-world data about cryptocurrency adoption. The contract enables authorized reporters to submit adoption data across three key categories while maintaining data integrity through an administrative verification system. The platform calculates a weighted adoption score based on institutional investments (40%), digital currency integrations (35%), and infrastructure reports (25%).

## Features

- **Institutional Investment Tracking**: Record and monitor institutional cryptocurrency investments with detailed metadata including institution name, investment amount, asset type, and timestamp
- **Digital Currency Integration Monitoring**: Track mainstream company integrations of digital currencies, including payment processors, financial services, and e-commerce platforms
- **Blockchain Infrastructure Reporting**: Capture metrics related to blockchain infrastructure maturation such as network growth, transaction volumes, and development activity
- **Authorized Reporter System**: Role-based access control with authorized reporters who can submit data for admin verification
- **Data Verification**: Administrative verification workflow to ensure data accuracy and prevent false reporting
- **Adoption Score Calculation**: Weighted algorithmic scoring system that quantifies overall cryptocurrency adoption progress
- **Reporter Statistics**: Track individual reporter contributions and submission history
- **Custom Adoption Metrics**: Flexible metric tracking system for various adoption indicators

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Clarity Version**: 3
- **Epoch**: Latest

### Data Structures

The contract maintains five primary data maps:

1. **institutional-investments**: Tracks institutional investment records
2. **digital-currency-integrations**: Monitors digital currency adoption by companies
3. **infrastructure-reports**: Records blockchain infrastructure metrics
4. **authorized-reporters**: Manages reporter authorization and statistics
5. **adoption-metrics**: Stores custom adoption metric values

### Error Codes

- `ERR_UNAUTHORIZED (u100)`: Caller lacks required permissions
- `ERR_NOT_FOUND (u101)`: Requested record does not exist
- `ERR_INVALID_DATA (u102)`: Submitted data fails validation
- `ERR_ALREADY_EXISTS (u103)`: Record already exists in the system

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js (v14 or higher)
- A Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ChainVault
```

2. Navigate to the contract directory:
```bash
cd ChainVault_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the installation:
```bash
clarinet check
```

### Running Tests

Execute the test suite using Clarinet:

```bash
clarinet test
```

## Usage Examples

### Reading Oracle Data

#### Get Institutional Investment by ID
```clarity
(contract-call? .ChainVault get-institutional-investment u1)
```

#### Get Digital Currency Integration by ID
```clarity
(contract-call? .ChainVault get-digital-currency-integration u1)
```

#### Get Infrastructure Report by ID
```clarity
(contract-call? .ChainVault get-infrastructure-report u1)
```

#### Check Total Counts
```clarity
(contract-call? .ChainVault get-total-institutional-investments)
(contract-call? .ChainVault get-total-digital-currency-integrations)
(contract-call? .ChainVault get-total-infrastructure-reports)
```

#### Calculate Current Adoption Score
```clarity
(contract-call? .ChainVault calculate-adoption-score)
```

### Submitting Data (Authorized Reporters Only)

#### Submit Institutional Investment
```clarity
(contract-call? .ChainVault submit-institutional-investment
    "BlackRock"
    u500000000
    "Bitcoin ETF"
)
```

#### Submit Digital Currency Integration
```clarity
(contract-call? .ChainVault submit-digital-currency-integration
    "PayPal"
    "Payment Processing"
    "BTC"
)
```

#### Submit Infrastructure Report
```clarity
(contract-call? .ChainVault submit-infrastructure-report
    "Network Growth"
    "Active Addresses"
    u1000000
)
```

### Administrative Functions

#### Authorize a Reporter
```clarity
(contract-call? .ChainVault authorize-reporter 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Verify Submitted Data
```clarity
(contract-call? .ChainVault verify-institutional-investment u1)
(contract-call? .ChainVault verify-digital-currency-integration u1)
(contract-call? .ChainVault verify-infrastructure-report u1)
```

#### Update Adoption Metric
```clarity
(contract-call? .ChainVault update-adoption-metric
    "total-market-cap"
    u2500000000000
)
```

#### Transfer Admin Role
```clarity
(contract-call? .ChainVault set-oracle-admin 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Contract Functions Documentation

### Read-Only Functions

#### get-oracle-admin
Returns the current oracle administrator principal.
- **Parameters**: None
- **Returns**: `(response principal uint)`

#### get-institutional-investment
Retrieves institutional investment data by ID.
- **Parameters**: `investment-id (uint)`
- **Returns**: `(response (optional {...}) uint)`

#### get-digital-currency-integration
Retrieves digital currency integration data by ID.
- **Parameters**: `integration-id (uint)`
- **Returns**: `(response (optional {...}) uint)`

#### get-infrastructure-report
Retrieves infrastructure report data by ID.
- **Parameters**: `report-id (uint)`
- **Returns**: `(response (optional {...}) uint)`

#### get-total-institutional-investments
Returns the total count of institutional investment records.
- **Parameters**: None
- **Returns**: `(response uint uint)`

#### get-total-digital-currency-integrations
Returns the total count of digital currency integration records.
- **Parameters**: None
- **Returns**: `(response uint uint)`

#### get-total-infrastructure-reports
Returns the total count of infrastructure report records.
- **Parameters**: None
- **Returns**: `(response uint uint)`

#### is-reporter-authorized
Checks if a principal is an authorized reporter.
- **Parameters**: `reporter (principal)`
- **Returns**: `(response bool uint)`

#### get-reporter-stats
Retrieves statistics for a specific reporter.
- **Parameters**: `reporter (principal)`
- **Returns**: `(response (optional {...}) uint)`

#### get-adoption-metric
Retrieves a custom adoption metric value.
- **Parameters**: `metric-type (string-ascii 50)`
- **Returns**: `(response (optional {...}) uint)`

#### calculate-adoption-score
Calculates the weighted adoption score based on all tracked data.
- **Parameters**: None
- **Returns**: `(response uint uint)`
- **Formula**: `(institutional-count * 40) + (integration-count * 35) + (infrastructure-count * 25)`

### Public Functions

#### set-oracle-admin
Transfers administrative control to a new principal.
- **Parameters**: `new-admin (principal)`
- **Authorization**: Admin only
- **Returns**: `(response bool uint)`

#### authorize-reporter
Grants data submission privileges to a reporter.
- **Parameters**: `reporter (principal)`
- **Authorization**: Admin only
- **Returns**: `(response bool uint)`

#### revoke-reporter
Revokes data submission privileges from a reporter.
- **Parameters**: `reporter (principal)`
- **Authorization**: Admin only
- **Returns**: `(response bool uint)`

#### submit-institutional-investment
Records a new institutional investment in cryptocurrency.
- **Parameters**:
  - `institution-name (string-ascii 100)`
  - `investment-amount (uint)`
  - `asset-type (string-ascii 50)`
- **Authorization**: Admin or authorized reporter
- **Returns**: `(response uint uint)` - Returns the new investment ID
- **Validation**: Investment amount must be greater than 0

#### submit-digital-currency-integration
Records a new digital currency integration by a company.
- **Parameters**:
  - `company-name (string-ascii 100)`
  - `integration-type (string-ascii 50)`
  - `currency-supported (string-ascii 20)`
- **Authorization**: Admin or authorized reporter
- **Returns**: `(response uint uint)` - Returns the new integration ID

#### submit-infrastructure-report
Records a new blockchain infrastructure metric.
- **Parameters**:
  - `category (string-ascii 50)`
  - `metric-name (string-ascii 100)`
  - `metric-value (uint)`
- **Authorization**: Admin or authorized reporter
- **Returns**: `(response uint uint)` - Returns the new report ID
- **Validation**: Metric value must be greater than 0

#### verify-institutional-investment
Marks an institutional investment record as verified.
- **Parameters**: `investment-id (uint)`
- **Authorization**: Admin only
- **Returns**: `(response bool uint)`

#### verify-digital-currency-integration
Marks a digital currency integration record as verified.
- **Parameters**: `integration-id (uint)`
- **Authorization**: Admin only
- **Returns**: `(response bool uint)`

#### verify-infrastructure-report
Marks an infrastructure report as verified.
- **Parameters**: `report-id (uint)`
- **Authorization**: Admin only
- **Returns**: `(response bool uint)`

#### update-adoption-metric
Updates or creates a custom adoption metric.
- **Parameters**:
  - `metric-type (string-ascii 50)`
  - `metric-value (uint)`
- **Authorization**: Admin only
- **Returns**: `(response bool uint)`
- **Validation**: Metric value must be greater than 0

## Deployment Guide

### Local Deployment (Devnet)

1. Start the local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contract ChainVault ChainVault_contract/contracts/ChainVault.clar
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml` with production parameters

2. Thoroughly test all functionality on testnet before proceeding

3. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Review the deployment plan carefully

5. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

### Post-Deployment Steps

1. **Verify Contract Deployment**: Confirm the contract address and initial state
2. **Authorize Initial Reporters**: Add trusted data reporters using `authorize-reporter`
3. **Set Up Monitoring**: Implement monitoring for contract interactions and data submissions
4. **Document Contract Address**: Record the deployed contract principal for integration
5. **Test Reporter Workflow**: Verify that authorized reporters can submit and admins can verify data

## Security Notes

### Access Control

- **Admin Privileges**: The oracle admin has exclusive rights to authorize reporters, verify data, and transfer admin control. The initial admin is set to the contract deployer (`tx-sender`).
- **Reporter Authorization**: Only admin-authorized reporters can submit data. Each submission is tracked with the reporter's principal.
- **Verification System**: Data submitted by regular reporters requires admin verification, while admin submissions are auto-verified.

### Data Validation

- **Input Validation**: The contract validates that investment amounts and metric values are greater than zero.
- **Immutable Records**: Once created, record IDs are permanent and sequential. Records can be verified but not deleted or modified except for verification status.
- **Reporter Tracking**: All submissions are attributed to the reporter's principal, creating an audit trail.

### Best Practices

1. **Admin Key Security**: Store the admin private key in a secure hardware wallet or multi-signature setup.
2. **Reporter Vetting**: Carefully vet reporters before authorization to maintain data quality.
3. **Regular Audits**: Periodically review submitted data and reporter statistics for anomalies.
4. **Verification Workflow**: Implement a systematic process for verifying reporter submissions.
5. **Multi-Signature Admin**: Consider using a multi-signature wallet for the admin role in production.
6. **Rate Limiting**: Implement off-chain monitoring to detect and respond to spam submissions.
7. **Data Sources**: Establish clear guidelines for acceptable data sources and reporting standards.

### Known Limitations

- No mechanism to delete or edit submitted records (by design for data immutability)
- Reporter authorization is binary (no granular permissions)
- Adoption score weights are hardcoded and cannot be adjusted without contract upgrade
- No built-in dispute resolution mechanism for contested data

### Audit Recommendations

Before production deployment, consider obtaining a professional security audit focusing on:
- Access control implementation
- Data validation logic
- Potential for spam or griefing attacks
- Admin key compromise scenarios
- Reporter collusion risks

## Contributing

Contributions are welcome. Please ensure any modifications maintain the security and integrity of the oracle data system.

## License

This project's licensing terms should be specified by the project maintainers.

## Contact

For questions, issues, or collaboration opportunities, please refer to the project's issue tracker or contact the development team.
