# Not-Invented-Here-Syndrome-Severity-Scanner

> There's a library for that. You wrote your own anyway. It has bugs. The library doesn't.

## Overview

The **Not-Invented-Here-Syndrome-Severity-Scanner** is a blockchain-based system designed to track and quantify the real costs of reinventing wheels in software development. This smart contract platform helps developers understand the true impact of choosing to build custom implementations over using existing, battle-tested libraries.

## The Problem

Every developer has fallen into the trap: "How hard can it be to build our own version?" This system provides objective metrics to answer questions like:
- How much time was wasted building a custom solution vs. using existing tools?
- What's the real cost of discovering edge cases the hard way?
- When do teams finally admit they need that dependency they initially rejected?

## System Architecture

This project consists of two independent smart contracts:

### 1. Wheel Reinvention Cost Calculator
Compares the instant gratification of `npm install` (typically 2 seconds) against custom implementations (often 40+ hours). Tracks:
- Time spent on initial implementation
- Time spent debugging
- Time spent on maintenance
- Cumulative cost metrics

### 2. Edge Case Discovery Pain Metric
Monitors the painful journey of discovering why that mature library you rejected is actually 50KB for good reasons. Measures:
- Number of edge cases discovered post-deployment
- Severity of bugs caused by missing edge case handling
- Time to fix vs. library adoption time
- The eventual "okay fine, installing lodash" admission timeline

## Core Features

- **Cost Tracking**: Quantify development time, debugging hours, and maintenance overhead
- **Pain Metrics**: Measure the severity and frequency of edge case discoveries
- **Dependency Admission Timeline**: Track the journey from "dependencies bloat my app" to pragmatic acceptance
- **Historical Analysis**: Review past decisions and their actual outcomes
- **Comparative Analytics**: Benchmark custom solutions against industry-standard alternatives

## Contract Details

### wheel-reinvention-cost-calculator.clar
Compares quick dependency installation (2 seconds) versus custom implementation (40+ hours):
- Records project start time and implementation choice
- Tracks cumulative hours spent on custom solutions
- Calculates true cost including debugging and maintenance
- Provides comparative analysis with standard installation time

### edge-case-discovery-pain-metric.clar
Tracks the slow realization of why mature libraries exist:
- Monitors edge case discoveries over time
- Measures bug severity and impact
- Tracks the timeline from resistance to acceptance
- Records the "actually I need that dependency" admission point

## Use Cases

1. **Project Planning**: Make informed decisions about build vs. buy
2. **Team Education**: Demonstrate real costs of NIH syndrome to stakeholders
3. **Technical Debt Tracking**: Quantify the ongoing cost of custom implementations
4. **Post-Mortem Analysis**: Review past decisions objectively
5. **Budget Justification**: Provide data-driven arguments for using existing solutions

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks blockchain development environment
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/isayakubu542-dotcom/Not-Invented-Here-Syndrome-Severity-Scanner.git

# Navigate to project directory
cd Not-Invented-Here-Syndrome-Severity-Scanner

# Install dependencies
npm install

# Run syntax checks
clarinet check

# Run tests
clarinet test
```

## Development

### Project Structure
```
Not-Invented-Here-Syndrome-Severity-Scanner/
├── contracts/
│   ├── wheel-reinvention-cost-calculator.clar
│   └── edge-case-discovery-pain-metric.clar
├── tests/
├── settings/
├── Clarinet.toml
├── package.json
└── README.md
```

### Running Tests
```bash
clarinet test
```

### Checking Contracts
```bash
clarinet check
```

## Why This Matters

The Not-Invented-Here syndrome is one of the most expensive anti-patterns in software development. This system provides:
- **Visibility**: Clear metrics on what reinventing wheels actually costs
- **Accountability**: Track decisions and their outcomes over time
- **Learning**: Help teams learn from past mistakes
- **Prevention**: Data to prevent future NIH decisions

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contracts**: 2 independent smart contracts
- **Dependencies**: None (by design - we learned our lesson)
- **Test Framework**: Clarinet

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

MIT License - feel free to use this to track your own NIH syndrome experiences.

## Acknowledgments

Inspired by every developer who has ever said "How hard can it be?" and then spent weeks discovering the answer.

---

**Remember**: There's usually a library for that. It probably works better than what you're about to build. But hey, learning is valuable too... just expensive.
