# SpeedRunEthereum — Stablecoins (MyUSD Engine) — Solution

## Context
This challenge implements the core mechanics of a crypto-backed stablecoin system called **MyUSD**, designed to target a 1 USD peg using ETH collateral.
The system includes collateral deposits, minting/burning, interest accrual via a share-based debt system, safety checks (collateral ratio), and liquidations.
It also introduces peg-management “levers” using borrow and savings rates.

## Official challenge link
https://speedrunethereum.com/challenge/stablecoins

## What this folder contains
Only my Solidity solution contract(s) for the challenge (no template repo, no frontend, no scripts).

## What I implemented (high level)
Core stablecoin engine work (in `MyUSDEngine.sol`):
- Deposit ETH collateral + compute collateral value using an oracle price feed.
- Share-based debt accounting with an exchange-rate mechanism for interest accrual.
- Mint MyUSD against collateral with collateral-ratio enforcement.
- Repay debt (repay up to full amount) and burn MyUSD.
- Withdraw collateral with post-withdraw position validation.
- Liquidation flow for unsafe positions with liquidator incentive reward.
- Borrow-rate updates with interest accrual, and safety constraint vs savings rate.

## How to apply my solution
Replace the template engine contract with my version from this folder.
Typical target file in the template:
- `packages/hardhat/contracts/MyUSDEngine.sol`

## Notes / disclaimer
Educational implementation for learning DeFi/stablecoin mechanics (not production-ready).
The challenge uses simplified assumptions (e.g., fixed ETH/USD reference in the template) to focus on protocol mechanics.
