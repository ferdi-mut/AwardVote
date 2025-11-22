# AwardVote

A Clarity smart contract for academic achievement voting that enables transparent grant distribution and student recognition through peer evaluation and reputation-weighted scoring on the Stacks blockchain.

## Overview

AwardVote is a decentralized academic recognition system that allows communities to evaluate and reward student achievements transparently. The contract implements a reputation-based voting mechanism where community members can create proposals for student recognition, vote on them with weighted influence based on their reputation, and automatically distribute grants from a community-funded pool.

## Features

### Reputation System
- Students and community members have reputation scores that determine their voting power and participation rights
- Only users meeting the minimum reputation threshold (default: 10) can create proposals and cast votes
- Reputation management is controlled by the contract owner to maintain system integrity
- Transparent reputation tracking for all participants

### Proposal Management
- Create proposals for student recognition with customizable grant amounts
- Each proposal includes a title, description, and target student
- Automatic time-based voting periods (default: 1440 blocks, approximately 10 days)
- Track proposal lifecycle: active, voting closed, executed, approved/rejected
- Unique proposal IDs for easy reference and tracking

### Reputation-Weighted Voting
- Democratic voting system where each vote carries weight proportional to voter reputation
- Prevents double-voting through on-chain vote tracking
- Support or oppose proposals with boolean vote options
- Transparent vote history with timestamps and weights
- Weighted score calculation for fair decision-making

### Grant Pool and Distribution
- Permissionless contribution system allowing anyone to fund the grant pool
- Secure STX token management through contract escrow
- Automatic grant distribution to students upon proposal approval
- Approval criteria: minimum 3 votes and positive weighted score
- Insufficient funds protection prevents execution without adequate pool balance

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 3
- **Contract Version**: 1.0.0
- **Token Standard**: STX (native Stacks token)
- **Default Voting Period**: 1440 blocks (approximately 10 days)
- **Default Minimum Reputation**: 10
- **Minimum Votes for Approval**: 3

## Installation

### Prerequisites

- Node.js (v18 or higher)
- Clarinet CLI (for local development and testing)
- Stacks wallet (for deployment and interaction)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd AwardVote
```

2. Install dependencies:
```bash
cd AwardVote_contract
npm install
```

3. Run tests:
```bash
npm test
```

4. Run tests with coverage and cost analysis:
```bash
npm run test:report
```

5. Watch mode for development:
```bash
npm run test:watch
```

## Usage Examples

### For Contract Owner

#### Setting Student Reputation
```clarity
(contract-call? .AwardVote set-reputation 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u50)
```

#### Updating Minimum Reputation Threshold
```clarity
(contract-call? .AwardVote update-min-reputation u20)
```

#### Adjusting Voting Period
```clarity
(contract-call? .AwardVote update-voting-period u2880) ;; ~20 days
```

### For Community Members

#### Contributing to Grant Pool
```clarity
(contract-call? .AwardVote contribute-to-pool u1000000) ;; 1 STX in micro-STX
```

#### Creating a Proposal
```clarity
(contract-call? .AwardVote create-proposal
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM ;; student principal
    "Outstanding Research Achievement"
    u"This student has demonstrated exceptional research capabilities in blockchain technology, publishing papers and contributing to open-source projects."
    u500000) ;; 0.5 STX grant
```

#### Voting on a Proposal
```clarity
;; Vote in support
(contract-call? .AwardVote vote-on-proposal u0 true)

;; Vote against
(contract-call? .AwardVote vote-on-proposal u0 false)
```

#### Executing a Proposal
```clarity
(contract-call? .AwardVote execute-proposal u0)
```

### Read-Only Queries

#### Check Student Reputation
```clarity
(contract-call? .AwardVote get-reputation 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Get Proposal Details
```clarity
(contract-call? .AwardVote get-proposal u0)
```

#### Check if Proposal is Active
```clarity
(contract-call? .AwardVote is-proposal-active u0)
```

#### Get Total Grant Pool Balance
```clarity
(contract-call? .AwardVote get-total-grant-pool)
```

#### Get Voting Parameters
```clarity
(contract-call? .AwardVote get-voting-parameters)
```

#### View Vote Details
```clarity
(contract-call? .AwardVote get-vote u0 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Public Functions

#### `set-reputation`
Sets or updates the reputation score for a student.

- **Access**: Contract owner only
- **Parameters**:
  - `student` (principal): The student's principal address
  - `reputation-score` (uint): The reputation value to assign
- **Returns**: `(response bool uint)`
- **Errors**: `err-owner-only (u100)`

#### `contribute-to-pool`
Adds STX tokens to the grant pool.

- **Access**: Public
- **Parameters**:
  - `amount` (uint): Amount of STX to contribute (in micro-STX)
- **Returns**: `(response bool uint)`
- **Errors**: `err-invalid-amount (u104)`

#### `create-proposal`
Creates a new proposal for student recognition.

- **Access**: Users with reputation >= minimum threshold
- **Parameters**:
  - `student` (principal): Student to be recognized
  - `title` (string-ascii 100): Proposal title
  - `description` (string-utf8 500): Detailed description
  - `grant-amount` (uint): Requested grant in micro-STX
- **Returns**: `(response uint uint)` - Returns proposal ID
- **Errors**:
  - `err-invalid-reputation (u109)`
  - `err-invalid-amount (u104)`

#### `vote-on-proposal`
Casts a reputation-weighted vote on an active proposal.

- **Access**: Users with reputation >= minimum threshold
- **Parameters**:
  - `proposal-id` (uint): ID of the proposal to vote on
  - `support` (bool): true for support, false for opposition
- **Returns**: `(response bool uint)`
- **Errors**:
  - `err-not-found (u101)`
  - `err-already-voted (u106)`
  - `err-invalid-reputation (u109)`
  - `err-proposal-closed (u107)`

#### `execute-proposal`
Executes a proposal after the voting period ends and distributes grants if approved.

- **Access**: Public (after voting period)
- **Parameters**:
  - `proposal-id` (uint): ID of the proposal to execute
- **Returns**: `(response {executed: bool, approved: bool, amount: uint} uint)`
- **Errors**:
  - `err-not-found (u101)`
  - `err-proposal-active (u108)`
  - `err-proposal-closed (u107)`
  - `err-insufficient-funds (u105)`

#### `update-min-reputation`
Updates the minimum reputation required to participate.

- **Access**: Contract owner only
- **Parameters**:
  - `new-min` (uint): New minimum reputation threshold
- **Returns**: `(response bool uint)`
- **Errors**: `err-owner-only (u100)`

#### `update-voting-period`
Updates the voting period duration in blocks.

- **Access**: Contract owner only
- **Parameters**:
  - `new-period` (uint): New voting period in blocks
- **Returns**: `(response bool uint)`
- **Errors**: `err-owner-only (u100)`

### Read-Only Functions

#### `get-reputation`
Retrieves the reputation score for a student.

- **Parameters**: `student` (principal)
- **Returns**: `(response uint uint)`

#### `get-proposal`
Retrieves complete proposal details.

- **Parameters**: `proposal-id` (uint)
- **Returns**: `(response (optional proposal) uint)`

#### `get-vote`
Retrieves vote details for a specific voter on a proposal.

- **Parameters**:
  - `proposal-id` (uint)
  - `voter` (principal)
- **Returns**: `(response (optional vote) uint)`

#### `get-grant-pool`
Gets the contributed pool balance for a specific contributor.

- **Parameters**: `contributor` (principal)
- **Returns**: `(response uint uint)`

#### `get-total-grant-pool`
Returns the total STX balance available in the grant pool.

- **Parameters**: None
- **Returns**: `uint`

#### `get-proposal-nonce`
Returns the current proposal counter (next proposal ID).

- **Parameters**: None
- **Returns**: `(response uint uint)`

#### `get-voting-parameters`
Returns current voting configuration.

- **Parameters**: None
- **Returns**: `(response {min-reputation: uint, voting-period: uint} uint)`

#### `is-proposal-active`
Checks if a proposal is currently accepting votes.

- **Parameters**: `proposal-id` (uint)
- **Returns**: `(response bool uint)`

## Workflow

### Standard Usage Flow

1. **Initial Setup**
   - Contract owner deploys the AwardVote contract
   - Owner sets reputation scores for students and community members
   - Organizations and individuals contribute STX to the grant pool

2. **Proposal Creation**
   - Community member (with sufficient reputation) identifies a student achievement
   - Creates a proposal with title, description, and requested grant amount
   - Proposal becomes active immediately and voting period begins

3. **Voting Period**
   - Community members with sufficient reputation cast weighted votes
   - Each vote's weight equals the voter's reputation score
   - Votes can support or oppose the proposal
   - No double-voting allowed

4. **Proposal Execution**
   - After voting period ends (1440 blocks by default)
   - Anyone can call execute-proposal
   - System checks approval criteria:
     - Weighted score > 0 (at least one support vote)
     - Total votes >= 3 (minimum participation)
   - If approved and funds available: grant transfers to student
   - If rejected or insufficient funds: proposal marked as executed but not approved

5. **Post-Execution**
   - Proposal marked as executed to prevent re-execution
   - Grant distribution recorded on-chain
   - Student receives STX tokens automatically

## Deployment Guide

### Local Deployment (Testnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .AwardVote get-voting-parameters)
```

3. Initialize reputation for test users:
```clarity
(contract-call? .AwardVote set-reputation tx-sender u100)
```

### Mainnet Deployment

1. Ensure your Stacks wallet has sufficient STX for deployment fees

2. Use Clarinet or Stacks CLI to deploy:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply -p <deployment-plan>
```

3. Verify contract deployment on Stacks Explorer

4. Initialize contract by setting initial reputations

5. Communicate contract address to community members

### Post-Deployment Configuration

After deployment, the contract owner should:

1. Set reputation scores for initial community members
2. Adjust minimum reputation threshold if needed
3. Modify voting period based on community needs
4. Ensure adequate documentation for community members
5. Monitor initial proposals and voting activity

## Security Considerations

### Access Control
- Owner-only functions protected by `is-eq tx-sender contract-owner` assertion
- Reputation requirements prevent unauthorized participation
- No function allows changing the contract owner after deployment

### Vote Integrity
- Double-voting prevention through vote mapping
- Immutable vote records once cast
- Time-based validation ensures votes only during active period
- Weighted scoring provides fair influence distribution

### Fund Security
- STX tokens held in contract escrow (as-contract tx-sender)
- Sufficient fund validation before distribution
- No direct withdrawal function for accumulated funds
- Only approved proposals trigger fund transfers
- Automatic transfer to intended student recipient only

### Proposal Execution
- Proposals can only be executed once
- Time-lock prevents premature execution
- Approval criteria must be met for fund distribution
- Execution failure does not lock funds

### Known Limitations

1. **Reputation Management**: Centralized through contract owner - consider implementing decentralized reputation systems in future versions

2. **Approval Threshold**: Simple criteria (3 votes + positive score) may need adjustment based on community size

3. **No Proposal Cancellation**: Once created, proposals cannot be cancelled, only rejected through voting

4. **Fixed Voting Period**: All proposals use the same voting period; individual customization not supported

5. **No Vote Delegation**: Users cannot delegate their voting power to others

### Best Practices

- Regularly audit reputation assignments for fairness
- Monitor grant pool balance to ensure adequate funding
- Implement off-chain governance for controversial decisions
- Maintain backup of proposal and vote data
- Test all operations on testnet before mainnet deployment
- Consider implementing proposal deposit mechanisms to prevent spam
- Document reputation criteria transparently for community trust

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | Proposal or entity not found |
| u102 | err-already-exists | Entity already exists in system |
| u103 | err-unauthorized | User lacks permission for operation |
| u104 | err-invalid-amount | Amount must be greater than zero |
| u105 | err-insufficient-funds | Grant pool has insufficient balance |
| u106 | err-already-voted | User has already voted on this proposal |
| u107 | err-proposal-closed | Proposal voting period has ended or executed |
| u108 | err-proposal-active | Proposal still in voting period |
| u109 | err-invalid-reputation | User reputation below minimum threshold |

## Development

### Project Structure

```
AwardVote/
├── AwardVote_contract/
│   ├── contracts/
│   │   └── AwardVote.clar          # Main contract
│   ├── tests/                       # Test files
│   ├── .vscode/                     # VS Code settings
│   ├── package.json                 # Dependencies
│   ├── tsconfig.json                # TypeScript config
│   └── CONTRACT_SUMMARY.md          # Contract summary
├── .git/                            # Git repository
├── .gitignore                       # Git ignore rules
└── README.md                        # This file
```

### Testing

The project uses Vitest with Clarinet SDK for testing:

```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Watch mode for continuous testing
npm run test:watch
```

### Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with clear description

## License

ISC

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Version History

- **v1.0.0**: Initial release with core voting and grant distribution functionality
