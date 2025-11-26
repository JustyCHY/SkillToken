# SkillToken - Decentralized Professional Skills Credential Platform

A blockchain-based marketplace for trading and verifying professional skill credentials built on the Stacks blockchain using Clarity smart contracts.

## Overview

SkillToken revolutionizes professional credential verification by providing a transparent, decentralized platform where learners can acquire verifiable skill credentials while endorsed validators ensure credential authenticity and market pricing.

## Features

### For Skill Endorsers
- **Endorser Registration**: Register as an authorized skill credential endorser
- **Valuation Submission**: Submit market valuations for three credential tiers (beginner, intermediate, expert)
- **Endorsement Tracking**: Monitor the number of credentials endorsed over time
- **Proficiency Assessment**: Include proficiency scores (0-100) with each valuation submission

### For Learners
- **Tiered Credentials**: Acquire credentials across three skill levels (basic, standard, premium)
- **Profile Customization**: Set budget caps, enable auto-enrollment, and select preferred skill tiers
- **Credential Management**: Issue and verify credentials with complete on-chain records
- **Transparent Pricing**: Access real-time market valuations for all credential tiers

### For Platform Administrators
- **Valuation Management**: Update base credential pricing based on market dynamics
- **Endorsement Controls**: Adjust endorsement multipliers
- **Access Administration**: Revoke endorser authorizations when necessary

## Credential Tiers

1. **Basic (Beginner)**: Entry-level professional skill credentials
2. **Standard (Intermediate)**: Mid-level competency credentials (2x base value)
3. **Premium (Expert)**: Advanced mastery credentials (3x base value)

## Smart Contract Functions

### Read-Only Functions

- `get-current-market-valuation`: Retrieve current valuations across all credential tiers
- `get-credential-by-tier`: Get valuation for a specific credential tier
- `get-learner-profile`: View learner profile settings and preferences
- `calculate-total-credential-value`: Calculate total cost for a given quantity and tier
- `get-proficiency-level`: Get the current proficiency assessment level
- `verify-endorser-status`: Check if an address is an authorized endorser

### Public Functions

- `register-as-endorser`: Register as a skill credential endorser
- `submit-credential-valuation`: Submit valuation and proficiency data (endorsers only)
- `configure-learner-settings`: Set up learner profile preferences
- `issue-credential`: Issue a new skill credential
- `verify-credential`: Verify and finalize a credential

### Admin Functions

- `update-base-credential-value`: Update the base credential valuation
- `update-endorsement-multiplier`: Adjust endorsement multiplier
- `revoke-endorser-authorization`: Remove endorser authorization status

## Getting Started

### Prerequisites
- Stacks wallet
- STX tokens for transaction fees
- Clarity CLI (for development/testing)

### Deployment

1. Deploy the contract to Stacks blockchain:
```bash
clarinet contract deploy skill-token
```

2. Initialize as platform owner (automatic upon deployment - deployer becomes owner)

### Usage Examples

**Register as an Endorser:**
```clarity
(contract-call? .skill-token register-as-endorser)
```

**Configure Learner Settings:**
```clarity
(contract-call? .skill-token configure-learner-settings u5000000 true "premium")
```

**Issue a Credential:**
```clarity
(contract-call? .skill-token issue-credential 0x1234... "standard")
```

**Verify a Credential:**
```clarity
(contract-call? .skill-token verify-credential 0x1234...)
```

## Security Considerations

- Only authorized endorsers can submit credential valuations
- Endorsers must submit valuations in ascending order (beginner < intermediate < expert)
- Proficiency scores are capped at 100
- Only credential holders can verify their own credentials
- Admin functions are restricted to contract deployer
- Prevention of duplicate endorser registrations

## Development

### Testing

Run the test suite:
```bash
clarinet test
```

### Local Development

Start a local Stacks node:
```bash
clarinet integrate
```

## Error Codes

- `u700`: Owner-only function called by non-owner
- `u701`: Invalid credential value provided
- `u702`: Invalid proficiency level (must be ≤ 100)
- `u703`: Access forbidden - unauthorized attempt
- `u704`: Already registered as endorser
- `u705`: Endorser not registered

## Use Cases

### Professional Development
- Track skill acquisition journey across career progression
- Build verifiable portfolio of competencies
- Enable transparent skill-based hiring

### Educational Institutions
- Issue blockchain-verified certifications
- Create immutable academic records
- Facilitate credential portability across institutions

### Corporate Training
- Manage employee skill development programs
- Track training completion and proficiency
- Enable skill-based role assignments

## Architecture

### Data Structure
- **Market Valuations**: Block-height indexed pricing snapshots
- **Skill Endorsers**: Registry of authorized credential validators
- **Learner Profiles**: Customizable learner preferences and limits
- **Credential Registry**: Complete history of issued credentials

### Access Control
- **Platform Owner**: Full administrative control
- **Endorsers**: Valuation submission rights
- **Learners**: Credential issuance and verification rights
