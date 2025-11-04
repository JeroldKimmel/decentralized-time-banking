# Decentralized Time Banking

A time-based exchange system for services built on the Stacks blockchain using Clarity smart contracts.

## Overview

The Decentralized Time Banking platform provides a transparent, blockchain-based system for exchanging services based on time rather than money. This platform enables community members to trade skills and services using hour credits, fostering mutual aid networks and skill sharing while maintaining transparent records of all exchanges.

## Features

### Time Bank Registry
- **Member Profiles**: Comprehensive profiles with skills offered and ratings
- **Hour Credits**: Time-based currency where 1 hour = 1 credit regardless of service
- **Service Listings**: Browse and offer services within the community
- **Time Tracking**: Accurate tracking of service hours and credit balances
- **Community Building**: Foster local mutual aid and skill-sharing networks
- **Transaction History**: Complete record of all time exchanges

## Smart Contracts

### time-bank-registry.clar
The core contract that manages time banking operations:
- Manages member profiles with skills offered and ratings
- Tracks time credit balances for all members
- Records service exchanges with verification
- Maintains community membership and participation
- Implements fair exchange rules (1 hour = 1 credit)
- Provides dispute resolution mechanisms

## Use Cases

1. **Community Members**: Exchange skills without money, building strong communities
2. **Mutual Aid Networks**: Support local communities through service sharing
3. **Skill Sharing**: Learn new skills while teaching your own
4. **Retirees**: Continue contributing and receiving help using accumulated skills
5. **Local Organizations**: Facilitate community service exchanges

## Technical Architecture

- **Blockchain**: Stacks blockchain
- **Smart Contract Language**: Clarity
- **Data Storage**: On-chain member profiles and transaction records
- **Time Currency**: 1 hour = 1 credit (universal exchange rate)
- **Verification**: Community-verified service completion

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd decentralized-time-banking

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

## Contract Functions

### Public Functions
- `register-member`: Join the time bank with skills profile
- `list-service`: Offer a service to the community
- `request-service`: Request a specific service from another member
- `complete-service`: Mark service as completed and transfer credits
- `rate-member`: Provide feedback on service quality
- `update-profile`: Modify skills offered or availability
- `transfer-credits`: Transfer time credits between members

### Read-Only Functions
- `get-member-profile`: Retrieve member information and rating
- `get-credit-balance`: Check time credit balance for a member
- `get-service-listing`: View available services
- `get-transaction-history`: Access complete exchange history
- `get-member-rating`: View member reputation score
- `get-community-stats`: See total members and exchanges

## Time Banking Principles

**Core Principles:**
1. **Equality**: Everyone's time is valued equally (1 hour = 1 credit)
2. **Reciprocity**: Give and receive services within the community
3. **Community**: Build connections through mutual support
4. **No Money**: Skills and time are the only currency

**How It Works:**
1. Join the time bank and list your skills
2. Earn credits by providing services (1 hour = 1 credit)
3. Spend credits requesting services from others
4. Build reputation through quality service delivery
5. Strengthen community bonds through exchanges

## Service Categories

Members can offer services in various categories:
- **Home Services**: Repairs, gardening, cleaning
- **Professional Skills**: Consulting, bookkeeping, legal advice
- **Creative Services**: Art, music lessons, photography
- **Technology**: Computer help, web design, tutoring
- **Personal Care**: Childcare, eldercare, pet sitting
- **Education**: Teaching, tutoring, language practice

## Credit System

- **Initial Credits**: New members receive 5 starter credits
- **Earning Credits**: Provide services (1 hour = 1 credit)
- **Spending Credits**: Request services (1 credit = 1 hour)
- **Transferability**: Credits can be gifted to other members
- **No Expiration**: Credits remain valid indefinitely

## Reputation System

- Members rate each other after service completion
- Ratings influence trustworthiness and service demand
- High ratings unlock additional community benefits
- Dispute resolution for disagreements

## Security

- All transactions recorded immutably on blockchain
- Member verification before service exchanges
- Rating system prevents abuse
- Transparent credit tracking
- Community moderation tools

## Benefits

- **Economic Inclusion**: Participate without money
- **Skill Utilization**: Use your talents to help others
- **Community Strength**: Build local support networks
- **Fair Exchange**: Equal valuation of everyone's time
- **Transparency**: All exchanges visible and verifiable
- **Trust Building**: Reputation system ensures quality

## Contributing

Contributions are welcome! Please follow standard Git workflow:
1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

MIT License

## Contact

For questions or support, please open an issue in the repository.

## Acknowledgments

Built with Clarity for the Stacks blockchain ecosystem, enabling equitable time-based service exchanges and community building.
