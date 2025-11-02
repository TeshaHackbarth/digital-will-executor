## Overview

This PR introduces a comprehensive digital asset inheritance system built on the Stacks blockchain. The inheritance-vault contract enables automated, trustless transfer of digital assets to designated beneficiaries based on configurable liveness monitoring and time-locked conditions.

## Key Features

### Inheritance Vault Contract

- **Will Creation**: Owners can establish digital wills with multiple beneficiaries and customized distribution percentages
- **Liveness Tracking**: Automated monitoring of owner activity through block height tracking
- **Time-Locked Execution**: Configurable inactivity thresholds (minimum 30 days) before inheritance activation
- **STX Deposits**: Owners can fund their vaults with STX tokens for distribution
- **Check-In System**: Regular check-ins reset the inactivity timer, preventing premature execution
- **Beneficiary Claims**: Beneficiaries can claim their allocated percentage once conditions are met
- **Will Revocation**: Owners can revoke active wills and retrieve deposited funds
- **Period Updates**: Inactivity periods can be adjusted while the will remains active

## Technical Implementation

### Data Structures

- **Wills Map**: Stores will metadata including owner, inactivity period, last active block, balance, and execution status
- **Beneficiaries Map**: Tracks beneficiary allocations and claim status
- **Owner-Will Mapping**: Links owners to their will IDs for quick lookups

### Security Features

- Owner-only administrative controls for will management
- Validation of beneficiary percentages (must sum to 100%)
- Prevention of duplicate will creation per owner
- Protection against premature execution through time-lock verification
- Claim tracking to prevent double-claiming by beneficiaries

### Read-Only Functions

- `get-will`: Retrieve will information by ID
- `get-beneficiary`: Query beneficiary allocation details
- `is-will-ready-to-execute`: Check if execution conditions are met
- `get-will-status`: Comprehensive will status including blocks since last activity
- `get-beneficiary-allocation`: Calculate exact STX amount for a beneficiary

### Public Functions

- `create-will`: Initialize a new will with beneficiaries and inactivity period
- `deposit-to-will`: Add STX funds to the vault
- `check-in`: Reset the liveness timer
- `execute-will`: Beneficiary function to claim allocated assets
- `revoke-will`: Owner function to cancel and withdraw funds
- `update-inactivity-period`: Modify the inactivity threshold

## Contract Specifications

- **Lines of Code**: 325+ lines of production Clarity code
- **Minimum Inactivity Period**: 4,320 blocks (~30 days)
- **Maximum Beneficiaries**: 10 per will
- **Percentage Validation**: Total allocations must equal 100%
- **Error Handling**: 13 comprehensive error codes for all edge cases

## Testing Considerations

The contract includes thorough validation for:
- Invalid percentage allocations
- Unauthorized access attempts
- Premature execution attempts
- Duplicate operations
- Zero or negative amounts

## Use Cases

- Cryptocurrency estate planning
- Business continuity for digital assets
- Emergency backup access protocols
- Family wealth transfer automation
- Succession planning for DAOs and organizations

## Contract Validation

All contracts pass `clarinet check` with only standard warnings for unchecked data usage in public function parameters, which is expected behavior for user-input validation.
