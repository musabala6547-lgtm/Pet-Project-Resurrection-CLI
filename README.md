# Pet-Project-Resurrection-CLI

**Revives abandoned repos with tiny commits that matter.**

## Overview

Pet-Project-Resurrection-CLI is a smart contract system built on the Stacks blockchain using Clarity. It's designed to help developers and teams breathe new life into abandoned repositories by breaking down overwhelming projects into manageable, actionable pieces that create momentum and drive consistent progress.

## The Problem

Many promising projects get abandoned not because they lack value, but because they become overwhelming. Large epics feel insurmountable, momentum stalls, and repositories collect dust. Traditional project management tools don't solve the psychological barriers that prevent developers from taking that first step back into a neglected codebase.

## The Solution

This system provides two complementary smart contracts that work together to transform how you approach dormant projects:

### 1. **Scope-Trim-Pass Contract**
Intelligently slices large, daunting epics into 20-minute shippable pieces. By enforcing strict time boundaries and clear deliverables, it removes the paralysis of overwhelming scope and provides concrete, achievable targets.

**Key Features:**
- Epic decomposition into micro-tasks
- 20-minute time-boxing enforcement
- Automatic validation of task granularity
- Progress tracking and completion metrics
- Owner-based access control

### 2. **Momentum-Bootstrapper Contract**
Seeds development streaks with low-friction wins that build confidence and habit. It gamifies the resurrection process by tracking consecutive contributions and rewarding consistency over intensity.

**Key Features:**
- Streak tracking and management
- Win recording with timestamps
- Automated streak preservation logic
- Achievement milestones
- Contribution history

## How It Works

1. **Submit Your Epic**: Break down your abandoned project's goals into the Scope-Trim-Pass contract
2. **Get Micro-Tasks**: Receive a series of 20-minute tasks that feel achievable
3. **Build Momentum**: Use the Momentum-Bootstrapper to track your daily wins
4. **Watch Streaks Grow**: Small daily commits compound into substantial progress
5. **Revive Your Project**: What felt impossible becomes inevitable through consistent micro-progress

## Technical Architecture

### Smart Contract Design
- Built with **Clarity** for Stacks blockchain
- Stateful data management using maps and variables
- Event-driven architecture with contract responses
- Immutable audit trails for accountability
- Zero cross-contract dependencies for simplicity

### Data Structures
- **Epics**: Stored with ID, description, status, and time estimates
- **Tasks**: Linked to epics with completion tracking
- **Streaks**: Time-stamped contribution chains
- **Wins**: Individual achievement records

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) CLI installed
- Node.js and npm (for testing)
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/musabala6547-lgtm/Pet-Project-Resurrection-CLI.git

# Navigate to project directory
cd Pet-Project-Resurrection-CLI

# Install dependencies
npm install

# Verify contracts
clarinet check
```

### Running Tests

```bash
# Run all contract tests
npm test

# Check contract syntax
clarinet check

# Open Clarinet console for interactive testing
clarinet console
```

## Contract Specifications

### Scope-Trim-Pass
- **Purpose**: Epic decomposition and task management
- **Primary Functions**: 
  - `create-epic`: Initialize new project epic
  - `slice-epic`: Break epic into 20-minute tasks
  - `complete-task`: Mark tasks as done
  - `get-epic-status`: Query epic progress

### Momentum-Bootstrapper
- **Purpose**: Streak tracking and motivation
- **Primary Functions**:
  - `start-streak`: Begin new contribution streak
  - `record-win`: Log daily achievement
  - `check-streak`: Verify streak status
  - `get-win-count`: Retrieve total wins

## Use Cases

- **Solo Developers**: Restart personal projects gathering dust
- **Open Source Maintainers**: Re-engage with abandoned repositories
- **Dev Teams**: Coordinate resurrection of legacy codebases
- **Hackathon Projects**: Transform one-weekend projects into sustained efforts
- **Learning Projects**: Build consistent study habits with micro-commitments

## Philosophy

This system is built on three core principles:

1. **Micro-Progress Over Perfection**: 20 minutes of focused work beats hours of overwhelm
2. **Consistency Over Intensity**: Daily small wins create lasting change
3. **Psychological Safety**: Low-friction wins reduce activation energy

## Development Roadmap

- ✅ Core contract implementation
- ✅ Comprehensive testing suite
- ⬜ Web3 frontend interface
- ⬜ GitHub integration for automatic tracking
- ⬜ Mobile app for streak monitoring
- ⬜ Community features and leaderboards

## Contributing

Contributions are welcome! This project practices what it preaches - submit small, focused PRs that ship value in 20 minutes or less.

1. Fork the repository
2. Create a feature branch
3. Make your focused changes
4. Add tests
5. Submit a PR with clear description

## License

MIT License - see LICENSE file for details

## Community

- **Issues**: Report bugs or request features
- **Discussions**: Share your resurrection stories
- **Twitter**: Follow for tips on sustained momentum

## Acknowledgments

Built with ❤️ for developers who refuse to let good ideas die. Every abandoned repo has potential - sometimes it just needs the right system to come back to life.

---

*"The best way to resurrect a project is to make the next step so small you can't say no."*
