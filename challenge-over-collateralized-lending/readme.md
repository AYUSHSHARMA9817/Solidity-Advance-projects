# SpeedRunEthereum — Over-Collateralized Lending (Solution)

## Context
This challenge focuses on building a simplified on-chain lending protocol using over-collateralized borrowing.
Users deposit ETH as collateral and borrow an ERC20 token (CORN). Positions must remain above a minimum collateral ratio,
and unsafe positions can be liquidated by a third party for an incentive reward.

## Official challenge link
https://speedrunethereum.com/challenge/over-collateralized-lending.

## What this folder contains
Only the Solidity contract file(s) I wrote/modified for the challenge (no template / frontend files).

## Core features implemented (high level)
- Collateral deposit and withdrawal (ETH)
- Borrow and repay flow for CORN
- Collateral valuation using the challenge’s DEX-based price reference
- Liquidation of unsafe positions with liquidator incentive reward
- Safety checks to prevent users from withdrawing into an unsafe ratio

## How to apply my solution
Replace the template contract(s) with the `.sol` file(s) in this folder.
For example, the main implementation target in this challenge is typically:
- packages/hardhat/contracts/Lending.sol

## Notes
- This is an educational implementation (not production-ready). The challenge uses a simplified pricing reference and
  is intended to teach lending + liquidation mechanics, not oracle-security best practices.
