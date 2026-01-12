# SpeedRunEthereum — Build a DEX (Solution)

## Context
My Solidity solution for a minimal AMM-style DEX for one pair (ETH ↔ BAL ERC20).
Implements reserve-based pricing, swaps (ETH→token and token→ETH), and liquidity add/remove logic.

## Official challenge link
https://speedrunethereum.com/challenge/dex

## What this folder contains
Only the Solidity file(s) I modified/wrote for the challenge (no template or frontend files).

## How to apply my solution
Replace the template contract:
- packages/hardhat/contracts/DEX.sol
with the DEX.sol file in this folder.

## Notes
- Fee and slippage behavior follow the constant-product AMM approach used in the challenge.
- Use the challenge page for full setup, deployment, and UI steps.
