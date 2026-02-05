# Dependency Update Anxiety Monitor

A Clarity smart contract system designed to track and manage the existential dread associated with software dependency management. This project provides a decentralized solution for monitoring package update anxiety and vulnerability management decisions.

## Overview

The Dependency Update Anxiety Monitor consists of two core smart contracts that work together to help developers track and manage the psychological and technical challenges of maintaining modern software dependencies.

### Core Features

- **Breaking Change Collision Prediction**: Estimates the probability that updating dependencies will catastrophically destroy your build pipeline
- **Vulnerability Justification Management**: Generates and stores increasingly creative reasons for deferring critical security updates
- **Anxiety Level Tracking**: Monitors and records the stress levels associated with outdated package counts
- **Decision History**: Maintains an immutable record of all dependency-related decisions and their justifications

## Smart Contracts

### 1. Breaking Change Collision Predictor

This contract provides functionality to:
- Estimate collision probability when updating packages
- Track dependency update history
- Calculate risk scores based on package age and dependency depth
- Maintain records of successful and failed updates

### 2. Vulnerability Ignore Justification Generator

This contract enables:
- Creation of justifications for ignoring security vulnerabilities
- Tracking of deferred security updates
- Categorization of vulnerability severity vs. business priority
- Historical record of security decisions

## Architecture

The system is built using Clarity smart contracts on the Stacks blockchain, ensuring:
- **Immutability**: All decisions and predictions are permanently recorded
- **Transparency**: Complete audit trail of dependency management decisions
- **Decentralization**: No single point of failure or control
- **Security**: Built-in Clarity safety guarantees

## Technical Stack

- **Language**: Clarity
- **Blockchain**: Stacks
- **Development Tool**: Clarinet
- **Testing Framework**: Clarinet Test Harness

## Getting Started

### Prerequisites

- Clarinet installed ([Installation Guide](https://docs.hiro.so/clarinet))
- Node.js and npm (for testing)
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/isbsisbsns-tech/Dependency-Update-Anxiety-Monitor.git

# Navigate to the project directory
cd Dependency-Update-Anxiety-Monitor

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

## Usage

### Predicting Breaking Change Collisions

```clarity
;; Estimate collision probability for a package update
(contract-call? .breaking-change-collision-predictor 
    estimate-collision-risk 
    "react" 
    "16.8.0" 
    "18.2.0"
    u42)
```

### Generating Vulnerability Justifications

```clarity
;; Create a justification for ignoring a vulnerability
(contract-call? .vulnerability-ignore-justification-generator
    create-justification
    "CVE-2024-12345"
    "critical"
    "We'll fix it in the next sprint (definitely)")
```

## Contract Functions

### Breaking Change Collision Predictor
- `estimate-collision-risk`: Calculate probability of breaking changes
- `record-update-attempt`: Log update attempts and outcomes
- `get-risk-history`: Retrieve historical risk data
- `calculate-anxiety-score`: Compute current anxiety levels

### Vulnerability Ignore Justification Generator
- `create-justification`: Generate and store a new justification
- `get-justification`: Retrieve existing justifications
- `update-severity-assessment`: Modify vulnerability severity
- `list-deferred-vulnerabilities`: View all pending security issues

## Development

### Running Tests

```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check

# Run specific test file
clarinet test tests/breaking-change-collision-predictor_test.ts
```

### Deployment

```bash
# Deploy to testnet
clarinet integrate

# Deploy to mainnet (use with caution)
clarinet deploy --network mainnet
```

## Security Considerations

While this system is designed with humor, it follows smart contract best practices:
- Input validation on all public functions
- Proper error handling with descriptive error codes
- Access control where appropriate
- No cross-contract dependencies to minimize attack surface

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for:
- Bug fixes
- New features
- Documentation improvements
- Test coverage enhancements

## License

MIT License - See LICENSE file for details

## Acknowledgments

Built with anxiety and caffeine. Inspired by every developer who has ever seen "847 outdated packages" and felt their heart sink.

## Contact

For questions, issues, or existential discussions about dependency management:
- GitHub: [@isbsisbsns-tech](https://github.com/isbsisbsns-tech)
- Project: [Dependency-Update-Anxiety-Monitor](https://github.com/isbsisbsns-tech/Dependency-Update-Anxiety-Monitor)

---

*"In production, no one can hear you npm update."*
