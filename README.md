# Digital Will Executor

A blockchain-based automated digital asset inheritance system with time-locked transfers, built on the Stacks blockchain using Clarity smart contracts.

## Overview

Digital Will Executor provides a trustless, automated solution for digital asset inheritance. The system monitors benefactor liveness through periodic check-ins and automatically executes asset transfers to designated beneficiaries when predetermined conditions are met.

## Features

- **Beneficiary Management**: Store and manage multiple beneficiaries with customizable inheritance allocations
- **Liveness Monitoring**: Automated tracking of benefactor activity through regular check-ins
- **Time-Locked Transfers**: Configurable inactivity periods before inheritance execution
- **Secure Vault Storage**: Encrypted beneficiary information and asset management
- **Automated Execution**: Smart contract-driven asset distribution upon condition fulfillment
- **Emergency Override**: Benefactor can always update or revoke inheritance plans

## Architecture

### Inheritance Vault Contract

The core contract manages the complete lifecycle of digital inheritance:

- Stores beneficiary information with percentage allocations
- Tracks last check-in timestamps for liveness detection
- Enforces configurable inactivity thresholds
- Executes automated transfers when conditions are met
- Provides emergency controls for the benefactor

## Use Cases

1. **Cryptocurrency Inheritance**: Automatically transfer digital assets to heirs
2. **Digital Asset Management**: Ensure access to important accounts and data
3. **Business Continuity**: Transfer control of digital business assets
4. **Estate Planning**: Modern solution for digital estate management

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet test suite

## Getting Started

### Prerequisites

- Clarinet installed
- Node.js and npm
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/TeshaHackbarth/digital-will-executor.git

# Navigate to project directory
cd digital-will-executor

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Configuration

Edit `Clarinet.toml` to configure deployment settings for different networks (Devnet, Testnet, Mainnet).

## Usage

### Setting Up Inheritance

1. Deploy the inheritance-vault contract
2. Register beneficiaries with their wallet addresses and allocation percentages
3. Fund the vault with assets to be inherited
4. Configure the inactivity threshold period
5. Perform regular check-ins to maintain liveness

### Claiming Inheritance

Beneficiaries can claim their allocated assets once:
- The inactivity threshold has been exceeded
- No check-in has been recorded within the specified period
- Smart contract conditions are validated

## Security Considerations

- All beneficiary data is stored on-chain with controlled access
- Only the benefactor can modify beneficiary allocations
- Time-locks prevent premature inheritance claims
- Immutable smart contract logic ensures trustless execution

## Development

```bash
# Create new contract
clarinet contract new <contract-name>

# Run tests
clarinet test

# Console for interactive testing
clarinet console
```

## License

MIT License

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.

## Contact

For questions or support, please open an issue in the repository.

---

**Note**: This is experimental software. Use at your own risk and conduct thorough testing before deploying to mainnet.
