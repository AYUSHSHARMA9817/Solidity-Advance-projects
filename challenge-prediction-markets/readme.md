# SpeedRunEthereum — Prediction Markets (Solution)

## Context
This project is my Solidity solution for the SpeedRunEthereum “Prediction Markets” challenge: a binary on-chain prediction market (YES/NO) where users can buy/sell ERC20 outcome shares before resolution, and redeem winning shares after an oracle reports the final outcome.
The market is bootstrapped by a liquidity provider (ETH collateral), uses an AMM-style pricing approach, and settles based on an oracle-reported outcome.

## Official challenge link
https://speedrunethereum.com/challenge/prediction-markets

## What this folder contains
Only the Solidity file(s) I wrote/modified for the challenge (no template repo, no frontend files).

## Contracts I worked on (typical)
- `packages/hardhat/contracts/PredictionMarket.sol` (main market logic)

## Implemented features (high level)
- Market initialization with ETH collateral + basic parameter validation
- YES/NO outcome token minting + initial probability bootstrapping via token locking
- Liquidity management (add/remove liquidity for the owner)
- Oracle outcome reporting + market resolution flow
- Pricing helpers for buy/sell quotes based on current reserves / implied probability
- User trading: buy outcome tokens with ETH, sell outcome tokens back for ETH
- User settlement: redeem winning tokens after market is reported

## How to apply my solution
Replace the template contract with my version from this folder:
- `packages/hardhat/contracts/PredictionMarket.sol`

## Future work / improvements (not implemented)
The challenge suggests several “production-grade” upgrades. I have **not** implemented these extras in this repo yet:
- Add a deadline / time-based market close (stop trading after a fixed end time)
- Upgrade the oracle model (e.g., optimistic oracle, dispute mechanism, or decentralized oracle network)
- Improve token-locking / bootstrapping mechanism (e.g., alternative liquidity bootstrapping designs)
- Add explicit LP fee model and better fee accounting (beyond basic tracking)
- Replace the simplified linear pricing model with a more realistic market design (e.g., proper AMM curve or an order book)
- Hardening for real deployments: stronger invariants, fuzz/property tests, formal verification targets, and gas optimizations

## Notes / disclaimer
This is an educational implementation to learn prediction market mechanics. It is not audited and should not be used as-is in production.
