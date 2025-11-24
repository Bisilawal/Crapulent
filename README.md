# Crapulent - Decentralized Radio Station Network

A Web3 broadcasting platform built on Stacks blockchain that enables decentralized radio stations with ad revenue distribution, listener staking, and quality consensus mechanisms.

## Overview

Crapulent revolutionizes online broadcasting by creating a decentralized network where broadcasters, listeners, and advertisers interact through smart contracts. The platform ensures fair revenue distribution, incentivizes quality content through listener ratings, and provides transparency through blockchain technology.

## Key Features

### For Broadcasters
- **Station Creation**: Create and manage multiple radio stations with unique names and genres
- **Broadcast Management**: Start time-limited broadcasts with customizable ad slot availability
- **Stake-to-Broadcast**: Lock STX tokens to demonstrate commitment to quality content
- **Revenue Sharing**: Earn 60% of all advertising revenue generated during broadcasts
- **Quality Metrics**: Build reputation through listener ratings and engagement

### For Listeners
- **Earn While You Listen**: Stake STX tokens and earn rewards based on broadcast ad revenue
- **Quality Voting**: Rate broadcasts to influence station quality scores
- **Flexible Participation**: Join and leave broadcasts at any time
- **Reward Distribution**: Claim proportional rewards based on stake amount (30% of ad revenue pool)

### For Advertisers
- **Targeted Placement**: Purchase ad slots during active broadcasts
- **Transparent Metrics**: Track impressions and campaign performance on-chain
- **Flexible Budgeting**: Set custom ad budgets and durations
- **Direct Access**: Connect directly with engaged audiences

## How It Works

### Station Lifecycle

**Creating a Station**
Broadcasters stake a minimum of 1 STX to create a station with a unique name and genre. Each station maintains metrics including total listeners, broadcasts, and quality score.

**Starting a Broadcast**
Broadcasters initiate time-limited broadcasts by specifying content hash (IPFS), duration in blocks, and available ad slots. A 24-hour cooldown period applies between broadcasts.

**Listener Participation**
Listeners stake a minimum of 0.1 STX to join active broadcasts. Their stake determines their share of the listener reward pool when ads are sold.

**Ad Placement**
Advertisers purchase available ad slots during broadcasts with a minimum budget of 0.5 STX. Ad revenue is collected in the contract for distribution.

**Broadcast Completion**
When broadcasts end, the broadcaster triggers completion to distribute revenues:
- 60% to broadcaster
- 30% to listener pool
- 10% to protocol treasury

**Reward Claims**
Listeners claim their proportional share of the listener pool plus their original stake after broadcast completion.

## Revenue Distribution Model

The platform uses a transparent revenue distribution system:

- **Broadcaster Share**: 60% of total ad revenue
- **Listener Share**: 30% distributed proportionally by stake
- **Protocol Share**: 10% allocated to platform treasury

Listener rewards are calculated based on their stake relative to total listener stakes in a broadcast.

## Quality Consensus System

Stations build reputation through a quality scoring system:

- Listeners can rate broadcasts from 1-10 within a 7-day window after completion
- Ratings are aggregated to calculate average broadcast quality
- Station quality scores are weighted averages of all broadcast ratings
- Higher quality scores attract more listeners and advertisers

## Smart Contract Functions

### Station Management
- `create-station`: Register a new radio station
- `add-station-stake`: Increase station stake amount
- `deactivate-station`: Temporarily disable a station
- `reactivate-station`: Re-enable a deactivated station

### Broadcasting
- `start-broadcast`: Initiate a new broadcast session
- `complete-broadcast`: Finalize broadcast and distribute revenue

### Listener Actions
- `join-broadcast`: Enter an active broadcast with stake
- `leave-broadcast`: Exit a broadcast session
- `rate-broadcast`: Submit quality rating for a broadcast
- `claim-listener-rewards`: Withdraw earned rewards and stake

### Advertising
- `purchase-ad-slot`: Buy advertising space during a broadcast

### Read-Only Functions
- `get-station`: Retrieve station information
- `get-broadcast`: Get broadcast details
- `get-listener-session`: Check listener participation data
- `get-broadcaster-stake`: View broadcaster stake information
- `get-listener-account`: Access listener account details
- `get-ad-slot`: Retrieve advertisement information
- `get-protocol-stats`: View platform-wide statistics
- `calculate-listener-rewards`: Estimate listener earnings
- `get-station-quality-score`: Check station reputation

## Staking Requirements

- **Broadcaster Stake**: 1 STX minimum per station
- **Listener Stake**: 0.1 STX minimum per broadcast
- **Ad Budget**: 0.5 STX minimum per ad slot

## Timing Parameters

- **Broadcast Cooldown**: 144 blocks (~24 hours) between broadcasts
- **Rating Window**: 1008 blocks (~7 days) after broadcast ends

## Use Cases

**Independent Podcasters**: Monetize content directly without platform intermediaries while rewarding engaged listeners.

**Music Stations**: Create genre-specific stations with listener-curated quality through ratings and staking.

**Educational Content**: Broadcast lectures or courses with listener participation incentives.

**Community Radio**: Build decentralized community broadcasting networks with transparent governance.

**Live Events**: Stream concerts, conferences, or sports with real-time audience engagement.

## Technical Architecture

The platform is built as a Clarity smart contract on the Stacks blockchain, leveraging:

- **STX Token**: Native currency for staking and payments
- **IPFS Integration**: Content storage via content hashing
- **Block-Based Timing**: Precise scheduling using block height
- **Data Maps**: Efficient storage of stations, broadcasts, and user data
- **Revenue Automation**: Smart contract-based payment distribution

## Security Features

- **Stake Locks**: Funds secured in contract until broadcast completion
- **Authorization Checks**: Only station owners can manage their stations
- **Cooldown Periods**: Prevent broadcast spam and abuse
- **Unique Naming**: Station name collision prevention
- **Rating Windows**: Time-limited voting to ensure relevance

## Protocol Economics

The protocol treasury accumulates 10% of all ad revenue, which can be used for:
- Platform development and maintenance
- Community grants and incentives
- Protocol upgrades and improvements
- Emergency reserves

## Data Storage

All data is stored on-chain in structured maps:
- Station registry with broadcaster information
- Broadcast records with timing and revenue data
- Listener sessions tracking participation and rewards
- Advertisement slots with campaign details
- Rating aggregation for quality metrics

## Future Enhancements

Potential improvements for future versions:
- Multi-token support for payments
- Governance token for protocol decisions
- Advanced analytics and reporting
- Cross-chain broadcasting capabilities
- NFT integration for exclusive content
- Automated content moderation
- Subscription-based listening tiers

## Getting Started

To interact with the Crapulent platform:

1. Deploy the smart contract to Stacks blockchain
2. Connect your Stacks wallet
3. Choose your role: Broadcaster, Listener, or Advertiser
4. Follow the respective workflows for your role
5. Stake tokens and participate in the network

## Contract Deployment

The contract can be deployed using Clarinet or directly through the Stacks blockchain. Ensure you have sufficient STX for deployment and initial transactions.
