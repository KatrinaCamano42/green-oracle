# Green Oracle

A decentralized oracle service enabling permissionless access and programmable workflows on the Stacks blockchain.

## Overview

Green Oracle provides a trustless infrastructure for bringing off-chain data onto the blockchain through a routing and orchestration system. The oracle-router contract manages data requests, validates responses, and ensures reliable data delivery to smart contracts.

## Features

- **Permissionless Access**: Any user or contract can request oracle data without authorization requirements
- **Programmable Workflows**: Flexible request and response handling with customizable parameters
- **Decentralized Architecture**: Multiple oracle providers can participate in data delivery
- **Request Management**: Structured system for tracking and fulfilling data requests
- **Fee Management**: Built-in payment mechanism for oracle services
- **Provider Registry**: Maintain a list of verified oracle providers

## Smart Contracts

### oracle-router

The core routing and orchestration contract that handles:
- Data request creation and management
- Oracle provider registration
- Response validation and delivery
- Fee collection and distribution
- Request status tracking

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime and development tool
- Node.js and npm (for testing)

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd green-oracle

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Development

```bash
# Create a new contract
clarinet contract new <contract-name>

# Run tests
npm test

# Open Clarinet console
clarinet console
```

## Architecture

The oracle system follows a request-response pattern:

1. **Request Creation**: Users submit data requests with parameters and fees
2. **Provider Selection**: The router identifies eligible oracle providers
3. **Data Fulfillment**: Providers submit responses with requested data
4. **Validation**: The contract validates responses and distributes fees
5. **Data Delivery**: Validated data is made available to requesting contracts

## Use Cases

- Price feeds for DeFi applications
- Sports scores and event results
- Weather data for parametric insurance
- Random number generation
- API integration for dApps
- Cross-chain data verification

## Security Considerations

- All oracle responses are validated before acceptance
- Fee mechanism prevents spam and ensures provider incentives
- Multiple providers can be used for data verification
- Timestamp validation prevents stale data usage

## Testing

The project includes comprehensive test coverage for all contract functions:

```bash
# Run all tests
npm test

# Run specific test file
npm test tests/oracle-router.test.ts
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License - see LICENSE file for details

## Contact

For questions and support, please open an issue in the repository.
