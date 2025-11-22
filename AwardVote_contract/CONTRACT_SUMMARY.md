# AwardVote Smart Contract

## Overview
A Clarity smart contract for academic achievement voting that enables transparent grant distribution and student recognition through peer evaluation and reputation-weighted scoring.

## Key Features

### 1. Reputation System
- Students have reputation scores that determine voting power
- Only users with minimum reputation (default: 10) can create proposals and vote
- Contract owner manages reputation scores

### 2. Proposal Management
- Create proposals for student recognition with grant amounts
- Proposals have a defined voting period (default: ~10 days)
- Track proposal status (active, executed, approved)

### 3. Reputation-Weighted Voting
- Each vote is weighted by the voter's reputation score
- Prevents double voting
- Transparent vote tracking

### 4. Grant Distribution
- Organizations can contribute to the grant pool
- Approved proposals automatically distribute grants to students
- Approval requires: minimum 3 votes and positive weighted score

## Main Functions

### Public Functions

#### `set-reputation`
- **Access**: Contract owner only
- **Purpose**: Set or update student reputation scores
- **Parameters**: student principal, reputation-score uint

#### `contribute-to-pool`
- **Access**: Anyone
- **Purpose**: Add STX to the grant pool
- **Parameters**: amount uint

#### `create-proposal`
- **Access**: Users with sufficient reputation
- **Purpose**: Create a new proposal for student recognition
- **Parameters**: student principal, title, description, grant-amount uint
- **Returns**: proposal-id

#### `vote-on-proposal`
- **Access**: Users with sufficient reputation
- **Purpose**: Vote on active proposals with reputation-weighted voting
- **Parameters**: proposal-id uint, support bool

#### `execute-proposal`
- **Access**: Anyone (after voting period ends)
- **Purpose**: Execute and distribute grants for approved proposals
- **Parameters**: proposal-id uint

#### `update-min-reputation` / `update-voting-period`
- **Access**: Contract owner only
- **Purpose**: Update voting parameters

### Read-Only Functions

- `get-reputation`: Get student reputation score
- `get-proposal`: Get proposal details
- `get-vote`: Get vote details for specific voter
- `get-grant-pool`: Get contributor's pool balance
- `get-total-grant-pool`: Get total STX available
- `get-proposal-nonce`: Get current proposal counter
- `get-voting-parameters`: Get current voting settings
- `is-proposal-active`: Check if proposal is still accepting votes

## Workflow

1. **Setup**: Contract owner sets student reputations
2. **Funding**: Organizations contribute STX to the grant pool
3. **Proposal**: Users create proposals for student recognition
4. **Voting**: Community votes with reputation-weighted scores
5. **Execution**: After voting period, proposals are executed
6. **Distribution**: Approved proposals distribute grants to students

## Approval Criteria

A proposal is approved if:
- Weighted score > 0 (at least one supportive vote)
- Total votes >= 3 (minimum participation)

## Error Codes

- `u100`: Owner-only operation
- `u101`: Proposal not found
- `u102`: Already exists
- `u103`: Unauthorized
- `u104`: Invalid amount
- `u105`: Insufficient funds
- `u106`: Already voted
- `u107`: Proposal closed
- `u108`: Proposal still active
- `u109`: Invalid reputation

## Technical Details

- **Language**: Clarity 3
- **Blockchain**: Stacks
- **Voting Period**: 1440 blocks (~10 days)
- **Min Reputation**: 10 (configurable)

## Security Features

- Owner-only administrative functions
- Double-voting prevention
- Time-based proposal execution
- Reputation-based access control
- Sufficient fund validation before distribution
