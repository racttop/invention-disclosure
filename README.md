# Invention Disclosure Smart Contract

An IP registry smart contract for invention disclosure documentation and prior art establishment on the Stacks blockchain. This contract enables inventors to register their inventions, establish verifiable prior art, and maintain a decentralized intellectual property registry.

## Features

- **Invention Registration**: Register inventions with detailed descriptions, IPFS document storage, and categorization
- **Prior Art Submission**: Allow community members to submit prior art claims against registered inventions
- **Prior Art Verification**: Contract owner verification system for submitted prior art
- **Visibility Control**: Inventors can control whether their inventions are publicly visible
- **Fee-based Registration**: Registration fee system to prevent spam (1 STX per registration)
- **Blockchain Timestamping**: Immutable block height timestamps for all registrations
- **IPFS Integration**: Optional IPFS hash storage for detailed documentation
- **Emergency Controls**: Contract owner can disable contract functionality if needed

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Epoch**: 2.5
- **Registration Fee**: 1 STX (1,000,000 microSTX)
- **Maximum Inventions per User**: 100
- **Maximum Prior Art per Invention**: 50
- **Title Length**: Up to 100 ASCII characters
- **Description Length**: Up to 1,000 ASCII characters
- **Category Length**: Up to 50 ASCII characters
- **Prior Art Description**: Up to 500 ASCII characters
- **IPFS Hash Length**: Up to 64 ASCII characters

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development toolkit
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Git](https://git-scm.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd invention-disclosure
```

2. Navigate to the contract directory:
```bash
cd invention-disclosure_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

5. Run tests with coverage:
```bash
npm run test:report
```

## Usage Examples

### Register an Invention

```clarity
(contract-call? .invention-disclosure register-invention
    "Revolutionary Widget"
    "A detailed description of my revolutionary widget invention that solves common problems in the industry"
    (some "QmAbCdEfGhIjKlMnOpQrStUvWxYz1234567890")
    "Electronics"
    true)
```

### Submit Prior Art

```clarity
(contract-call? .invention-disclosure submit-prior-art
    u1
    "Similar invention was disclosed in patent US123456 filed in 2020"
    (some "QmPriorArtHash1234567890"))
```

### Update Invention Visibility

```clarity
(contract-call? .invention-disclosure update-invention-visibility
    u1
    false)
```

### Query Invention Details

```clarity
(contract-call? .invention-disclosure get-invention u1)
```

## Contract Functions Documentation

### Public Functions

#### `register-invention`
Registers a new invention disclosure.

**Parameters:**
- `title` (string-ascii 100): Invention title
- `description` (string-ascii 1000): Detailed description
- `ipfs-hash` (optional string-ascii 64): IPFS document hash
- `category` (string-ascii 50): Invention category
- `is-public` (bool): Whether invention is publicly visible

**Returns:** `(response uint uint)` - Invention ID on success

**Fee:** 1 STX

#### `submit-prior-art`
Submits prior art evidence for an existing invention.

**Parameters:**
- `invention-id` (uint): Target invention ID
- `description` (string-ascii 500): Prior art description
- `evidence-hash` (optional string-ascii 64): Evidence IPFS hash

**Returns:** `(response uint uint)` - Prior art ID on success

#### `verify-prior-art`
Verifies submitted prior art (contract owner only).

**Parameters:**
- `prior-art-id` (uint): Prior art entry ID

**Returns:** `(response bool uint)` - Success confirmation

**Access:** Contract owner only

#### `update-invention-visibility`
Updates invention public visibility setting.

**Parameters:**
- `invention-id` (uint): Invention ID
- `is-public` (bool): New visibility setting

**Returns:** `(response bool uint)` - Success confirmation

**Access:** Invention owner only

#### `toggle-contract`
Enables or disables contract functionality.

**Parameters:**
- `enabled` (bool): Contract enabled state

**Returns:** `(response bool uint)` - New state

**Access:** Contract owner only

### Read-Only Functions

#### `get-invention`
Retrieves invention details by ID.

#### `get-inventions-by-inventor`
Gets list of invention IDs for a specific inventor.

#### `get-prior-art`
Retrieves prior art details by ID.

#### `get-invention-prior-art`
Gets list of prior art IDs for an invention.

#### `get-next-invention-id`
Returns the next invention ID to be assigned.

#### `get-next-prior-art-id`
Returns the next prior art ID to be assigned.

#### `is-contract-enabled`
Checks if contract is currently enabled.

#### `get-contract-owner`
Returns the contract owner address.

#### `get-registration-fee`
Returns the current registration fee.

#### `can-view-invention`
Checks if a viewer can access invention details.

## Deployment Guide

### Development Deployment (Devnet)

1. Ensure Clarinet is installed and configured
2. Navigate to the contract directory
3. Deploy to devnet:
```bash
clarinet deploy --devnet
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Ensure sufficient STX for deployment fees
3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Security Notes

### Access Controls
- Contract owner has administrative privileges including prior art verification and emergency contract disabling
- Inventors maintain exclusive control over their invention visibility settings
- Registration fee prevents spam submissions

### Data Integrity
- All registrations are timestamped with immutable block heights
- IPFS integration allows for decentralized document storage
- Prior art submissions are permanently recorded on-chain

### Economic Security
- 1 STX registration fee creates economic barrier to spam
- Fees are transferred to contract owner
- No refund mechanism exists for registration fees

### Limitations
- Maximum limits enforced on data structures (100 inventions per user, 50 prior art per invention)
- String length restrictions prevent excessive data storage
- No mechanism for invention deletion or modification after registration
- Contract owner centralization for prior art verification

### Best Practices
- Always verify IPFS hashes correspond to actual documents
- Keep private keys secure for invention ownership
- Consider legal implications of public invention disclosures
- Regularly backup IPFS documents for long-term accessibility

## Testing

The contract includes comprehensive test coverage using Vitest and the Clarinet SDK:

```bash
# Run all tests
npm test

# Run tests with coverage report
npm run test:report

# Watch mode for development
npm run test:watch
```

Test files are located in the `tests/` directory and cover:
- Invention registration functionality
- Prior art submission and verification
- Access control mechanisms
- Error handling scenarios
- Fee payment validation

## License

This project is licensed under the ISC License.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## Support

For questions or issues related to this smart contract, please open an issue in the repository.