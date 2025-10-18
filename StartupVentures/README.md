# StartupVentures Smart Contract

## Overview
StartupVentures is a decentralized funding platform for tech startups and early-stage companies. It connects founders with angel investors through milestone-based funding with transparent objective tracking on the blockchain.

## Features
- **Objective-based Milestones**: Startups must achieve key objectives to unlock capital
- **Angel Investor Network**: Direct investment from supporters
- **Runway Management**: Time-bound funding rounds with clear deadlines
- **Investor Protection**: Automatic exits if objectives aren't met

## Key Functions

### `establish-venture`
Establish a new startup venture and funding round.

**Parameters:**
- `capital-required` (uint): Total STX capital needed
- `key-objectives` (uint): Number of key business objectives (1-10)
- `runway` (uint): Time to achieve objectives in blocks (max 52,560 blocks ≈ 1 year)

**Returns:** Venture ID

### `provide-backing`
Invest in a startup venture as an angel investor.

**Parameters:**
- `venture-id` (uint): ID of the startup venture
- `backing` (uint): Amount of STX to invest

### `achieve-objective`
Mark a key business objective as achieved (founder only).

**Parameters:**
- `venture-id` (uint): ID of the startup venture

### `disburse-capital`
Disburse raised capital after achieving all objectives (founder only).

**Parameters:**
- `venture-id` (uint): ID of the startup venture

### `exit-investment`
Exit investment if objectives aren't achieved or venture becomes dormant.

**Parameters:**
- `venture-id` (uint): ID of the startup venture

## Venture Phases
- `PHASE-LAUNCH (1)`: Active launch phase, seeking backing
- `PHASE-SCALING (2)`: All objectives achieved, ready to scale
- `PHASE-DISSOLVED (3)`: Venture dissolved, investments returned
- `PHASE-DORMANT (4)`: Runway expired without achieving objectives

## Usage Example
```clarity
;; Establish a SaaS startup venture
(establish-venture u2000000 u7 u30000)

;; Angel investor provides backing
(provide-backing u0 u250000)

;; Founder achieves objectives
(achieve-objective u0)

;; After all objectives, disburse capital
(disburse-capital u0)
```

## Typical Key Objectives for Startups

### Early Stage (MVP)
1. **Product Development**: Complete minimum viable product
2. **User Acquisition**: Reach first 100 active users
3. **Revenue Generation**: Generate first $10K in revenue
4. **Team Building**: Hire core team members

### Growth Stage
1. **Market Validation**: Achieve product-market fit
2. **Revenue Milestone**: Hit $100K ARR (Annual Recurring Revenue)
3. **User Growth**: Reach 10,000 active users
4. **Partnership**: Secure strategic partnership
5. **Fundraising**: Close next funding round

### Scale Stage
1. **Revenue Scale**: Reach $1M ARR
2. **Market Expansion**: Launch in new markets
3. **Team Scale**: Build team to 50+ employees
4. **Profitability**: Achieve break-even or profitability

## Error Codes
- `ERR_VENTURE_NOT_FOUND (600)`: Venture doesn't exist
- `ERR_NOT_FOUNDER (603)`: Only founder can perform this action
- `ERR_OBJECTIVES_INCOMPLETE (604)`: All objectives must be achieved
- `ERR_INVALID_CAPITAL (605)`: Capital requirement must be greater than 0
- `ERR_VENTURE_DORMANT (610)`: Venture runway expired
- `ERR_INVALID_RUNWAY (611)`: Invalid runway duration

## Startup Categories Supported
- **SaaS (Software as a Service)**: Subscription-based software
- **Mobile Apps**: iOS/Android applications
- **Web3/Blockchain**: Decentralized applications
- **E-commerce**: Online retail platforms
- **Fintech**: Financial technology solutions
- **HealthTech**: Healthcare technology
- **EdTech**: Educational technology
- **AI/ML**: Artificial intelligence applications

## Investment Strategies

### For Founders
- Set realistic capital requirements based on burn rate
- Define clear, measurable objectives
- Communicate progress transparently to angels
- Achieve milestones on schedule
- Use runway wisely (12-18 months typical)

### For Angel Investors
- Diversify across multiple ventures
- Evaluate founder track record
- Assess market opportunity
- Review objective feasibility
- Monitor progress regularly
- Exit if milestones consistently missed

## Security Features
- Only founder can mark objectives as achieved and disburse capital
- Angels can only exit their own investments
- Runway enforcement prevents indefinite funding rounds
- All capital transfers validated before execution
- Transparent objective tracking on-chain

## Advantages Over Traditional Funding
- **Transparency**: All milestones and progress on-chain
- **Lower Fees**: No intermediary platform fees
- **Global Access**: Angels can invest from anywhere
- **Automated Protection**: Smart contract enforces terms
- **Fast Settlement**: Instant fund transfers
- **Milestone Accountability**: Capital tied to achievement

## Best Practices
- **For Founders**: 
  - Set SMART objectives (Specific, Measurable, Achievable, Relevant, Time-bound)
  - Provide regular updates to investors
  - Build buffer into runway estimates
  - Focus on revenue-generating objectives

- **For Angels**:
  - Conduct due diligence before investing
  - Start with smaller investments
  - Engage with founder regularly
  - Understand the market and competition
  - Monitor objective completion rate

## Runway Calculation Example
```
Monthly Burn Rate: $50,000
Desired Runway: 18 months
Capital Required: $50,000 × 18 = $900,000

With 30% buffer: $900,000 × 1.3 = $1,170,000
Convert to STX at current rates
```

## Legal Considerations
This smart contract handles the technical mechanics of funding. Founders and investors should:
- Consult legal counsel for compliance
- Draft separate investment agreements
- Understand tax implications
- Comply with securities regulations
- Consider jurisdiction-specific requirements
