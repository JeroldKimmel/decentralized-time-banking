## Overview

This PR introduces a time banking platform with the time-bank-registry smart contract. The system enables community members to exchange services based on time rather than money, fostering mutual aid and skill sharing on the Stacks blockchain.

## Changes

### Smart Contract: time-bank-registry.clar

A comprehensive Clarity smart contract (427 lines) that manages time-based service exchanges:

**Core Features:**
- **Member Registration**: Join the time bank with skills profile and initial credits
- **Service Listings**: Offer services to the community with descriptions and categories
- **Service Requests**: Request services from other members using time credits
- **Credit System**: 1 hour of service = 1 credit (universal equality)
- **Reputation System**: Rate members after service completion
- **Credit Transfers**: Gift credits to other community members
- **Profile Management**: Update skills and availability

**Data Structures:**
- `members`: Store member profiles, credit balances, ratings, and activity
- `service-listings`: Catalog of available services with provider details
- `service-exchanges`: Track service requests and completions
- `member-services`: Link members to their service offerings
- `service-ratings`: Store ratings and feedback for exchanges

**Public Functions:**
- `register-member`: Join with name and skills (receive 5 initial credits)
- `list-service`: Offer a service with title, description, and category
- `request-service`: Request service from another member (requires sufficient credits)
- `complete-service`: Mark exchange complete and transfer credits
- `rate-member`: Provide 1-5 star rating with comment after service
- `transfer-credits`: Gift time credits to another member
- `update-profile`: Modify name and skills
- `toggle-service-availability`: Enable/disable service listing

**Read-Only Functions:**
- `get-member-profile`: Retrieve complete member information
- `get-credit-balance`: Check time credit balance
- `get-member-rating`: View average rating and total ratings
- `get-service`: Access service listing details
- `get-exchange`: View service exchange information
- `get-rating`: Retrieve rating for specific exchange
- `get-member-service`: Access member's service by index
- `get-community-stats`: View total members, services, and exchanges

**Time Banking Principles:**
1. **Equality**: Everyone's time valued equally (1 hour = 1 credit)
2. **Reciprocity**: Give and receive within community
3. **Community**: Build connections through mutual support
4. **No Money**: Time and skills are the currency

## Benefits

- **Economic Inclusion**: Participate without money
- **Fair Exchange**: Equal valuation of all time
- **Community Building**: Strengthen local support networks
- **Skill Sharing**: Learn while teaching your skills
- **Transparency**: All exchanges recorded on blockchain
- **Trust**: Reputation system ensures quality
- **Flexibility**: Transfer credits, pause services anytime

## Time Banking Features

**Member System:**
- Register with name and skills
- Initial 5 credits to start participating
- Track services provided and received
- Build reputation through ratings
- Update profile anytime

**Service Exchange:**
- List services with descriptions
- Browse available services
- Request services using credits
- Complete exchanges with verification
- Rate service quality

**Credit System:**
- Initial credits: 5 per new member
- Earning: 1 credit per hour of service
- Spending: 1 credit per hour requested
- Transferability: Gift credits to others
- No expiration: Credits valid indefinitely

**Reputation:**
- 1-5 star rating system
- Comments for detailed feedback
- Average rating displayed
- Influences trust and demand
- Prevents duplicate ratings

## Service Categories

Members can offer diverse services:
- Home Services (repairs, gardening, cleaning)
- Professional Skills (consulting, bookkeeping)
- Creative Services (art, music, photography)
- Technology (tutoring, web design)
- Personal Care (childcare, eldercare)
- Education (teaching, language practice)

## Testing

Contract syntax validated with `clarinet check` - all checks passed successfully.

## Documentation

Comprehensive README.md included with:
- Platform overview and principles
- Use cases for communities
- Technical architecture
- Contract function documentation
- Time banking principles
- Credit and reputation systems

## Technical Details

- **Language**: Clarity (Stacks blockchain)
- **Contract Size**: 427 lines
- **Data Maps**: 5 primary maps for structured storage
- **Initial Credits**: 5 per new member
- **Rating Scale**: 1-5 stars
- **Security**: Member verification and rating controls
