# GrowthMint

A decentralized food innovation protocol for the Stacks blockchain that enables tracking and tokenization of breakthroughs in vertical farming, lab-grown meat, cellular agriculture, and food technology. GrowthMint mints synthetic tokens representing verified innovations in the future of food production.

## Overview

GrowthMint creates an incentivized ecosystem for food technology innovators by providing a blockchain-based protocol that:
- Registers and tracks food technology innovations
- Mints fungible tokens (GROWTH tokens) representing innovation contributions
- Implements a verification system for quality control
- Provides category-specific token tracking across four food tech sectors
- Rewards verified innovations with bonus token allocations

## Features

- **Innovation Registration**: Submit and register innovations across four distinct food technology categories
- **Fungible Token System**: GROWTH tokens minted proportionally to innovation contributions
- **Verification Mechanism**: Authorized verifiers can validate innovations, triggering 20% bonus token rewards
- **Category Tracking**: Separate balance tracking for each innovation category
- **Access Control**: Role-based permissions for contract owner and authorized verifiers
- **Token Management**: Transfer, burn, and balance query capabilities
- **Minting Control**: Owner-controlled toggle for enabling/disabling token minting
- **Transparency**: Public read-only functions for querying contract state and innovation details

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Clarity Version**: 3
- **Token Standard**: SIP-010 Compatible Fungible Token
- **Contract Name**: GrowthMint

### Innovation Categories

1. **Vertical Farming** (Category ID: 1) - Indoor agriculture and controlled environment systems
2. **Lab-Grown Meat** (Category ID: 2) - Cultured meat and alternative protein production
3. **Cellular Agriculture** (Category ID: 3) - Cell-based food production technologies
4. **Food Tech** (Category ID: 4) - General food technology innovations and breakthroughs

### Token Details

- **Token Name**: growth-token
- **Type**: Fungible Token
- **Minting**: Dynamic minting based on innovation registration
- **Burning**: User-initiated token burning supported
- **Verification Bonus**: 20% additional tokens for verified innovations

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0 or higher
- [Node.js](https://nodejs.org/) v16 or higher (optional, for testing)
- [Stacks Wallet](https://www.hiro.so/wallet) for deployment and interaction

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd growthmint
```

2. Navigate to the contract directory:
```bash
cd GrowthMint_contract
```

3. Verify the installation:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

## Usage Examples

### Initialize the Contract

```clarity
(contract-call? .GrowthMint initialize)
```

### Register an Innovation

Register a vertical farming innovation and mint 1000 tokens:

```clarity
(contract-call? .GrowthMint register-innovation
    u1
    "Automated hydroponic system with AI-driven nutrient optimization"
    u1000)
```

### Verify an Innovation

Authorized verifiers can verify innovations (grants 20% bonus tokens):

```clarity
(contract-call? .GrowthMint verify-innovation u1)
```

### Transfer Tokens

```clarity
(contract-call? .GrowthMint transfer
    u100
    tx-sender
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Query Balance

```clarity
(contract-call? .GrowthMint get-balance tx-sender)
```

### Query Category Balance

```clarity
(contract-call? .GrowthMint get-category-balance tx-sender u1)
```

## Contract Functions

### Public Functions

#### `initialize`
Initializes the contract and sets the contract owner as the first authorized verifier.
- **Access**: Contract owner only
- **Returns**: `(ok bool)`

#### `register-innovation`
Registers a new food technology innovation and mints tokens to the creator.
- **Parameters**:
  - `category` (uint): Innovation category (1-4)
  - `description` (string-ascii 256): Innovation description
  - `token-amount` (uint): Number of tokens to mint
- **Returns**: `(response uint uint)` - Innovation ID on success
- **Mints**: Specified token amount to creator
- **Access**: Any user (when minting is enabled)

#### `verify-innovation`
Verifies an innovation and awards 20% bonus tokens to the creator.
- **Parameters**:
  - `innovation-id` (uint): ID of the innovation to verify
- **Returns**: `(response bool uint)`
- **Access**: Authorized verifiers only
- **Bonus**: Mints additional 20% tokens to innovation creator

#### `transfer`
Transfers tokens from sender to recipient.
- **Parameters**:
  - `amount` (uint): Token amount to transfer
  - `sender` (principal): Sender address
  - `recipient` (principal): Recipient address
- **Returns**: `(response bool uint)`
- **Access**: Sender must be transaction sender

#### `add-verifier`
Adds an authorized verifier to the system.
- **Parameters**:
  - `verifier` (principal): Address to authorize
- **Returns**: `(response bool uint)`
- **Access**: Contract owner only

#### `remove-verifier`
Removes an authorized verifier from the system.
- **Parameters**:
  - `verifier` (principal): Address to remove
- **Returns**: `(response bool uint)`
- **Access**: Contract owner only

#### `toggle-minting`
Enables or disables token minting functionality.
- **Parameters**:
  - `enabled` (bool): Minting status
- **Returns**: `(response bool uint)`
- **Access**: Contract owner only

#### `burn`
Burns tokens from the sender's balance.
- **Parameters**:
  - `amount` (uint): Token amount to burn
- **Returns**: `(response bool uint)`
- **Access**: Any token holder

### Read-Only Functions

#### `get-innovation`
Retrieves details of a specific innovation.
- **Parameters**: `innovation-id` (uint)
- **Returns**: Innovation details or none

#### `get-balance`
Returns the total token balance for an account.
- **Parameters**: `account` (principal)
- **Returns**: `(response uint uint)`

#### `get-category-balance`
Returns the category-specific token balance for an account.
- **Parameters**: `account` (principal), `category` (uint)
- **Returns**: `(response uint uint)`

#### `get-total-supply`
Returns the total supply of GROWTH tokens.
- **Returns**: `(response uint uint)`

#### `get-total-innovations`
Returns the total number of registered innovations.
- **Returns**: `(response uint uint)`

#### `get-user-innovation-count`
Returns the number of innovations registered by a specific user.
- **Parameters**: `user` (principal)
- **Returns**: `(response uint uint)`

#### `is-authorized-verifier`
Checks if an address is an authorized verifier.
- **Parameters**: `verifier` (principal)
- **Returns**: `bool`

#### `is-minting-enabled`
Returns whether token minting is currently enabled.
- **Returns**: `(response bool uint)`

#### `get-contract-owner`
Returns the contract owner address.
- **Returns**: `(response principal uint)`

#### `get-category-name`
Returns the human-readable name of a category.
- **Parameters**: `category` (uint)
- **Returns**: `(response string-ascii uint)`

## Deployment Guide

### Local Development (Devnet)

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .GrowthMint initialize)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p testnet
```

3. Initialize the contract after deployment:
```bash
clarinet run initialize --testnet
```

### Mainnet Deployment

1. Review and configure `settings/Mainnet.toml`

2. Ensure thorough testing on testnet

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply -p mainnet
```

4. Initialize the contract:
```bash
clarinet run initialize --mainnet
```

### Post-Deployment Steps

1. Verify the contract on explorers (e.g., Stacks Explorer)
2. Add authorized verifiers using `add-verifier`
3. Communicate contract address to users
4. Monitor initial transactions and token minting

## Security Notes

### Access Control

- **Contract Owner**: Has exclusive rights to add/remove verifiers and toggle minting
- **Authorized Verifiers**: Can verify innovations and trigger bonus token minting
- **Users**: Can register innovations, transfer tokens, and burn their own tokens

### Validation Checks

- Category validation ensures only valid categories (1-4) are accepted
- Amount validation prevents zero-value transactions
- Authorization checks prevent unauthorized access to restricted functions
- Double-verification prevention ensures innovations cannot be verified multiple times

### Best Practices

1. **Verifier Management**: Carefully vet authorized verifiers to maintain innovation quality
2. **Minting Control**: Use the minting toggle to pause token creation during emergencies
3. **Description Limits**: Innovation descriptions are limited to 256 ASCII characters
4. **Token Amounts**: Establish governance guidelines for appropriate token amounts per innovation
5. **Verification Standards**: Define clear criteria for innovation verification

### Known Limitations

- Innovation descriptions are limited to ASCII characters (256 max)
- Categories are fixed at deployment (no dynamic category addition)
- No built-in dispute resolution mechanism for verification disputes
- Token transfers are irreversible once confirmed

### Audit Recommendations

Before mainnet deployment, consider:
- Third-party smart contract security audit
- Formal verification of critical functions
- Stress testing with high transaction volumes
- Economic modeling of token distribution and verification incentives

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-authorized | Unauthorized access attempt |
| u102 | err-invalid-category | Invalid innovation category specified |
| u103 | err-already-exists | Innovation already verified |
| u104 | err-not-found | Innovation not found |
| u105 | err-insufficient-balance | Insufficient token balance |
| u106 | err-invalid-amount | Invalid token amount (zero or negative) |

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/innovation-name`)
3. Commit your changes (`git commit -m 'Add new feature'`)
4. Push to the branch (`git push origin feature/innovation-name`)
5. Open a Pull Request

## License

This project is licensed under the MIT License. See the LICENSE file for details.

## Support

For questions, issues, or suggestions:
- Open an issue on GitHub
- Contact the development team
- Join the community discussions

## Roadmap

Future enhancements under consideration:
- Integration with external data oracles for automated verification
- Governance token for decentralized protocol management
- NFT representations for landmark innovations
- Cross-chain bridge compatibility
- Enhanced category system with sub-categories
- Reputation scoring for innovators and verifiers

## Acknowledgments

Built on the Stacks blockchain to leverage Bitcoin's security while enabling smart contract functionality for the future of food technology innovation.
