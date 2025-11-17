
A blockchain-based loyalty platform that recognizes and compensates dedicated fans through verified engagement tracking.

## Overview

This system enables creators and communities to acknowledge their most active supporters by distributing rewards based on documented participation. Fans accumulate points through various activities, unlock tier-based membership levels, and redeem earned points for exclusive benefits.

## Core Features

### Member Management
- Registration with unique identifiers
- Activity tracking per member
- Tier progression based on accumulated points
- Comprehensive member statistics

### Engagement Tracking
- Multiple engagement types (social media interactions, event attendance, content creation, purchases)
- Point allocation per verified activity
- Historical record of all member actions
- Timestamp-based activity logging

### Tier System
- Bronze: 0-999 points
- Silver: 1,000-4,999 points  
- Gold: 5,000-14,999 points
- Platinum: 15,000-49,999 points
- Diamond: 50,000+ points

### Rewards Distribution
- Point-based redemption mechanism
- Multiple reward categories
- Availability tracking
- Claim history per member

### Administrative Controls
- Owner-only privilege management
- Point adjustment capabilities
- Reward catalog management
- Emergency pause functionality

## Technical Specifications

- **Language**: Clarity
- **Blockchain**: Stacks
- **Tool**: Clarinet CLI

## Data Structures

- **Members**: Principal mapping with points, tier, join date, activity count
- **Engagements**: Sequential tracking of verified activities
- **Rewards**: Catalog of redeemable items with point costs
- **Claims**: Historical record of reward redemptions

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts

### Installation

```bash
clarinet check
clarinet test
```

### Deployment

```bash
clarinet integrate
```

## Usage Examples

### Register a New Member
```clarity
(contract-call? .fan-club-rewards register-member)
```

### Log Engagement Activity
```clarity
(contract-call? .fan-club-rewards log-engagement u1 u100)
```

### Check Member Status
```clarity
(contract-call? .fan-club-rewards get-member-info tx-sender)
```

### Redeem Rewards
```clarity
(contract-call? .fan-club-rewards claim-reward u1)
```

## Security Considerations

- Only contract owner can adjust points manually
- Members can only register once
- Engagements require valid type identifiers
- Reward claims validate sufficient points and availability
- All state changes are atomic

## Project Structure

```
fan-club-rewards/
├── contracts/
│   └── fan-club-rewards.clar
├── tests/
├── settings/
├── docs/
├── Clarinet.toml
├── package.json
└── README.md
```

## License

MIT License
