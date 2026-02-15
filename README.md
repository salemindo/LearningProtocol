# LearningProtocol

A decentralized learning coordination platform for educational content selection and academic standards governance, built on the Stacks blockchain using Clarity smart contracts. LearningProtocol enables transparent student-faculty collaboration through on-chain voting for syllabus evolution and educational standards.

## Overview

LearningProtocol provides a blockchain-based governance system for educational institutions, allowing students, faculty, and administrators to collaboratively manage educational content, course syllabi, and academic standards through a transparent voting mechanism. All decisions are recorded immutably on the Stacks blockchain, ensuring accountability and transparency in the educational governance process.

## Features

### Role-Based Access Control
- Three distinct user roles: Students, Faculty, and Administrators
- Role-based permissions for proposal creation, voting, and execution
- Admin-controlled role management and updates
- Automatic contract owner registration as administrator

### Proposal System
- Create proposals for educational content, syllabus changes, or academic standards
- Three proposal types:
  - Content proposals (educational materials and resources)
  - Syllabus proposals (course curriculum modifications)
  - Standard proposals (academic governance policies)
- Configurable voting periods (default: ~1 day or 144 blocks)
- Transparent vote tracking with support/opposition counts
- Automatic proposal finalization after voting period

### Democratic Voting
- One-vote-per-user mechanism to prevent duplicate voting
- Real-time vote counting (for and against)
- Vote result calculation with majority-based decision making
- Block height-based voting period enforcement
- Public vote verification and transparency

### Syllabus Management
- Version-controlled syllabus tracking
- Content hash storage for immutable syllabus references
- Faculty and admin approval workflow
- Blockchain-based audit trail for all syllabus changes

### Academic Standards Governance
- Create and manage institution-wide academic standards
- Toggleable enforcement status for standards
- Admin-only standard creation and modification
- Transparent standard documentation on-chain

### Configurable Parameters
- Adjustable minimum voting period
- Configurable quorum percentage (default: 30%)
- Admin-controlled governance parameter updates

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity 3
- **Contract Version**: 1.0.0
- **Clarity Version**: 3
- **Epoch**: Latest

### Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-authorized | User lacks authorization for this action |
| u102 | err-invalid-role | Invalid role specification |
| u103 | err-already-registered | User is already registered |
| u104 | err-not-registered | User is not registered in the system |
| u105 | err-proposal-not-found | Proposal ID does not exist |
| u106 | err-already-voted | User has already voted on this proposal |
| u107 | err-voting-closed | Voting period has ended or not yet started |
| u108 | err-invalid-status | Invalid proposal status for this operation |
| u109 | err-insufficient-votes | Not enough votes to meet quorum |

### Role Constants

- `role-student` (u1): Student role with voting rights
- `role-faculty` (u2): Faculty role with voting, execution, and syllabus approval rights
- `role-admin` (u3): Administrator role with full system control

### Proposal Types

- `proposal-content` (u1): Educational content selection proposals
- `proposal-syllabus` (u2): Course syllabus modification proposals
- `proposal-standard` (u3): Academic standards governance proposals

### Proposal Status Values

- `status-active` (u1): Proposal is open for voting
- `status-passed` (u2): Proposal passed after voting period
- `status-rejected` (u3): Proposal rejected after voting period
- `status-executed` (u4): Proposal has been executed

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0.0 or higher
- [Node.js](https://nodejs.org/) v18 or higher
- [Stacks Wallet](https://www.hiro.so/wallet) for testnet/mainnet deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd LearningProtocol
```

2. Navigate to the contract directory:
```bash
cd LearningProtocol_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
npm test
```

## Usage Examples

### User Registration

Students, faculty, and administrators must register before participating:

```clarity
;; Register as a student
(contract-call? .LearningProtocol register-user u1)

;; Register as faculty
(contract-call? .LearningProtocol register-user u2)

;; Register as administrator
(contract-call? .LearningProtocol register-user u3)
```

### Creating a Proposal

Any registered and active user can create a proposal:

```clarity
;; Create a syllabus modification proposal
(contract-call? .LearningProtocol create-proposal
    "Update CS101 Curriculum"
    u"Propose adding modern web development frameworks to CS101 syllabus"
    u2  ;; proposal-syllabus type
)
```

### Voting on Proposals

Registered users can vote once per proposal during the voting period:

```clarity
;; Vote in favor of proposal #1
(contract-call? .LearningProtocol vote u1 true)

;; Vote against proposal #1
(contract-call? .LearningProtocol vote u1 false)
```

### Finalizing a Proposal

After the voting period ends, anyone can finalize the proposal:

```clarity
;; Finalize proposal #1 after voting period
(contract-call? .LearningProtocol finalize-proposal u1)
```

### Executing a Passed Proposal

Faculty or administrators can execute passed proposals:

```clarity
;; Execute proposal #1 (faculty/admin only)
(contract-call? .LearningProtocol execute-proposal u1)
```

### Approving a Syllabus

Faculty and administrators can approve syllabus versions:

```clarity
;; Approve a new syllabus version
(contract-call? .LearningProtocol approve-syllabus
    "CS101"
    "a1b2c3d4e5f6..."  ;; SHA-256 hash of syllabus content
)
```

### Creating Academic Standards

Administrators can create new academic standards:

```clarity
;; Create a new academic standard
(contract-call? .LearningProtocol create-standard
    "Minimum Attendance Policy"
    u"Students must attend at least 75% of classes to be eligible for final examination"
)
```

### Query Functions

Read-only functions for querying contract state:

```clarity
;; Get user information
(contract-call? .LearningProtocol get-user 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get proposal details
(contract-call? .LearningProtocol get-proposal u1)

;; Check if voting is still open
(contract-call? .LearningProtocol is-voting-open u1)

;; Get vote results
(contract-call? .LearningProtocol calculate-vote-result u1)

;; Check if user has voted
(contract-call? .LearningProtocol has-voted u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get total proposal count
(contract-call? .LearningProtocol get-proposal-count)
```

## Contract Functions Documentation

### Public Functions

#### `register-user`
Registers a new user with a specified role.
- **Parameters**: `role` (uint) - Role type (u1=student, u2=faculty, u3=admin)
- **Returns**: `(response bool uint)`
- **Authorization**: Anyone (self-registration)

#### `update-user-role`
Updates an existing user's role.
- **Parameters**: `user` (principal), `new-role` (uint)
- **Returns**: `(response bool uint)`
- **Authorization**: Admin only

#### `create-proposal`
Creates a new proposal for voting.
- **Parameters**:
  - `title` (string-ascii 100) - Proposal title
  - `description` (string-utf8 500) - Detailed description
  - `proposal-type` (uint) - Type of proposal
- **Returns**: `(response uint uint)` - Returns proposal ID on success
- **Authorization**: Registered and active users

#### `vote`
Cast a vote on an active proposal.
- **Parameters**:
  - `proposal-id` (uint) - ID of the proposal
  - `support` (bool) - true for support, false for opposition
- **Returns**: `(response bool uint)`
- **Authorization**: Registered and active users (one vote per proposal)

#### `finalize-proposal`
Finalizes a proposal after voting period ends.
- **Parameters**: `proposal-id` (uint)
- **Returns**: `(response bool uint)`
- **Authorization**: Anyone (after voting period)

#### `execute-proposal`
Executes a passed proposal.
- **Parameters**: `proposal-id` (uint)
- **Returns**: `(response bool uint)`
- **Authorization**: Faculty or Admin only

#### `approve-syllabus`
Approves a syllabus version with content hash.
- **Parameters**:
  - `course-id` (string-ascii 50)
  - `content-hash` (string-ascii 64)
- **Returns**: `(response uint uint)` - Returns syllabus ID
- **Authorization**: Faculty or Admin only

#### `create-standard`
Creates a new academic standard.
- **Parameters**:
  - `standard-name` (string-ascii 100)
  - `description` (string-utf8 300)
- **Returns**: `(response uint uint)` - Returns standard ID
- **Authorization**: Admin only

#### `toggle-standard`
Updates the enforcement status of a standard.
- **Parameters**:
  - `standard-id` (uint)
  - `enforced` (bool)
- **Returns**: `(response bool uint)`
- **Authorization**: Admin only

#### `set-voting-period`
Updates the minimum voting period.
- **Parameters**: `new-period` (uint) - New period in blocks
- **Returns**: `(response bool uint)`
- **Authorization**: Admin only

#### `set-quorum-percentage`
Updates the quorum percentage requirement.
- **Parameters**: `new-quorum` (uint) - Percentage (0-100)
- **Returns**: `(response bool uint)`
- **Authorization**: Admin only

### Read-Only Functions

#### `get-user`
Retrieves user information.
- **Parameters**: `user` (principal)
- **Returns**: `(optional {role: uint, registered-at: uint, active: bool})`

#### `get-proposal`
Retrieves proposal details.
- **Parameters**: `proposal-id` (uint)
- **Returns**: `(optional {...})` - Complete proposal data

#### `get-vote`
Retrieves a specific vote record.
- **Parameters**: `proposal-id` (uint), `voter` (principal)
- **Returns**: `(optional {vote: bool, voted-at: uint})`

#### `get-syllabus`
Retrieves syllabus information.
- **Parameters**: `syllabus-id` (uint)
- **Returns**: `(optional {...})` - Syllabus data

#### `get-standard`
Retrieves academic standard information.
- **Parameters**: `standard-id` (uint)
- **Returns**: `(optional {...})` - Standard data

#### `get-proposal-count`
Returns the total number of proposals created.
- **Returns**: `uint`

#### `is-voting-open`
Checks if voting is currently open for a proposal.
- **Parameters**: `proposal-id` (uint)
- **Returns**: `bool`

#### `has-voted`
Checks if a user has already voted on a proposal.
- **Parameters**: `proposal-id` (uint), `voter` (principal)
- **Returns**: `bool`

#### `calculate-vote-result`
Calculates the current vote results for a proposal.
- **Parameters**: `proposal-id` (uint)
- **Returns**: `{total: uint, for: uint, against: uint, passed: bool}`

## Deployment Guide

### Local Development (Clarinet)

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .LearningProtocol get-proposal-count)
```

### Testnet Deployment

1. Configure your deployment settings in `Clarinet.toml`

2. Generate a deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Apply the deployment:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Generate mainnet deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review and apply deployment:
```bash
clarinet deployments apply --mainnet
```

## Testing

The project uses Vitest with the Clarinet SDK for testing:

```bash
# Run all tests
npm test

# Run tests with coverage report
npm run test:report

# Watch mode for development
npm run test:watch
```

## Security Considerations

### Access Control
- Role-based permissions enforce proper authorization at the contract level
- Admin functions are restricted to prevent unauthorized governance changes
- User registration is self-service but role updates require admin approval

### Voting Integrity
- One vote per user per proposal prevents vote manipulation
- Block height-based voting periods ensure temporal consistency
- Vote immutability after casting prevents vote changes

### Data Integrity
- Content hashes for syllabi ensure tamper-proof content references
- All state changes are recorded on-chain for complete audit trail
- Proposal execution is separated from voting to prevent premature action

### Best Practices
- Always verify user registration before allowing participation
- Ensure voting periods are appropriate for your institution's needs
- Regularly review and update academic standards as needed
- Monitor proposal execution to ensure proper implementation
- Use content hashing (SHA-256) for syllabus references

### Known Limitations
- No quorum enforcement in current vote finalization (quorum percentage is tracked but not enforced)
- Proposal execution does not automatically apply changes (requires manual implementation)
- No mechanism for proposal amendments or modifications after creation
- Vote delegation is not supported

## Development

### Project Structure

```
LearningProtocol/
├── LearningProtocol_contract/
│   ├── contracts/
│   │   └── LearningProtocol.clar
│   ├── tests/
│   ├── settings/
│   ├── Clarinet.toml
│   ├── package.json
│   └── vitest.config.js
└── README.md
```

### Contributing

When contributing to this project:
1. Ensure all tests pass before submitting changes
2. Follow Clarity best practices and coding standards
3. Add tests for new functionality
4. Update documentation for any API changes

## License

ISC

## Support

For questions, issues, or contributions, please refer to the project repository.

---

Built with Clarity on the Stacks blockchain
