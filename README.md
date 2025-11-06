# Social Accountability Mesh

A decentralized behavior change platform leveraging peer pressure and social dynamics to drive habit formation and personal accountability.

## Overview

The Social Accountability Mesh creates powerful peer pressure mechanisms for sustainable behavior change. By combining public commitment with social broadcasting, the system amplifies motivation through community engagement and shared accountability.

## Core Concept

Traditional habit formation often fails due to lack of accountability. This platform solves that problem by:

- **Public Stakes**: Users commit to habits publicly with optional financial consequences
- **Social Amplification**: Successes are broadcast to encourage peer participation
- **Peer Pressure**: Community visibility creates positive pressure to maintain commitments
- **Behavioral Contagion**: Wins inspire others, creating cascading behavior change

## Smart Contracts

### 1. Public Commitment Vault

The `public-commitment-vault` contract enables users to stake their habits publicly with real consequences:

**Key Features:**
- Create public commitments with custom goals and timeframes
- Stake STX tokens as financial motivation
- Track progress and completion status
- Automated consequence enforcement for failed commitments
- Beneficiary designation for forfeited stakes
- Commitment history and reputation tracking

**Use Cases:**
- Fitness goals (workout X times per week)
- Learning objectives (study daily, complete courses)
- Productivity targets (write, code, create daily)
- Health habits (meditation, diet, sleep)

### 2. Social Contagion Amplifier

The `social-contagion-amplifier` contract broadcasts achievements to maximize peer influence:

**Key Features:**
- Broadcast commitment completions to the network
- Track social influence and engagement metrics
- Reward consistent achievers with reputation points
- Create visibility chains showing how wins inspire others
- Generate social proof for behavior change
- Amplify positive peer pressure through public celebration

**Use Cases:**
- Celebrate milestone achievements
- Inspire peers to join similar commitments
- Build accountability networks
- Create healthy competition
- Track behavioral contagion effects

## System Architecture

```
┌─────────────────────────────────────────────┐
│         Social Accountability Mesh          │
├─────────────────────────────────────────────┤
│                                             │
│  ┌────────────────────────────────────┐   │
│  │  Public Commitment Vault           │   │
│  │  • Create commitments              │   │
│  │  • Stake tokens                    │   │
│  │  • Track progress                  │   │
│  │  • Enforce consequences            │   │
│  └────────────┬───────────────────────┘   │
│               │                             │
│               │ Completion Events           │
│               ↓                             │
│  ┌────────────────────────────────────┐   │
│  │  Social Contagion Amplifier        │   │
│  │  • Broadcast wins                  │   │
│  │  • Track influence                 │   │
│  │  • Build reputation                │   │
│  │  • Amplify peer pressure           │   │
│  └────────────────────────────────────┘   │
│                                             │
└─────────────────────────────────────────────┘
```

## How It Works

1. **Commitment Creation**: Users create a public commitment with specific goals, timeframes, and optional financial stakes
2. **Public Visibility**: Commitments are visible to the network, creating immediate accountability
3. **Progress Tracking**: Users log progress against their commitments
4. **Outcome Resolution**: Successful completion releases stakes; failures trigger consequences
5. **Social Broadcast**: Wins are amplified across the network, inspiring others
6. **Reputation Building**: Consistent achievement builds social proof and influence

## Benefits

### For Individuals
- Increased commitment success rates through accountability
- Financial motivation via optional stakes
- Social support and recognition
- Reputation building through consistent achievement

### For Communities
- Collective behavior improvement
- Positive peer pressure dynamics
- Shared accountability networks
- Measurable behavioral contagion

## Technology Stack

- **Blockchain**: Stacks (Bitcoin Layer 2)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Consensus**: Proof of Transfer (PoX)

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet configured
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/egisaba21-sketch/Social-Accountability-Mesh.git

# Navigate to project directory
cd Social-Accountability-Mesh

# Run contract checks
clarinet check

# Run tests
clarinet test
```

### Contract Deployment

```bash
# Deploy to devnet
clarinet integrate

# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Contract Interaction

### Creating a Commitment

```clarity
(contract-call? .public-commitment-vault create-commitment 
  u30 ;; 30 day commitment
  u1000000 ;; 1 STX stake
  "Complete daily meditation"
  'SP2BENEFICIARY...)
```

### Broadcasting a Win

```clarity
(contract-call? .social-contagion-amplifier broadcast-win 
  commitment-id
  "30 days of meditation complete!")
```

## Development

### Running Tests

```bash
clarinet test
```

### Checking Contract Syntax

```bash
clarinet check
```

### Local Console

```bash
clarinet console
```

## Security Considerations

- All commitments are immutable once created
- Stakes are held in contract escrow
- Only commitment creators can update their progress
- Automated enforcement prevents manipulation
- Public visibility ensures transparency

## Roadmap

- [ ] Multi-signature commitment support
- [ ] Group challenges and team accountability
- [ ] Integration with fitness/productivity APIs
- [ ] NFT badges for achievement milestones
- [ ] Advanced reputation algorithms
- [ ] Mobile app integration

## Contributing

Contributions are welcome! Please read our contributing guidelines before submitting pull requests.

## License

MIT License - see LICENSE file for details

## Contact

- GitHub: [@egisaba21-sketch](https://github.com/egisaba21-sketch)
- Email: egisaba21@gmail.com

## Acknowledgments

Built on the Stacks blockchain, securing smart contracts with Bitcoin's security model.

---

*Transform habits through the power of peer accountability.*
