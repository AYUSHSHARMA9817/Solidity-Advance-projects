# Solidity-Advanced-projects

A collection of my **solutions** to advanced SpeedRunEthereum (Scaffold-ETH 2) challenges—focused on smart contract logic (and minimal supporting code where required).

## What’s inside
Each folder corresponds to one SpeedRunEthereum challenge:

- `challenges-dex/` — DEX challenge (ETH ↔ ERC20 swap / AMM mechanics).
- `challenge-over-collateralized-lending/` — Over-collateralized lending + liquidation mechanics.
- `challenge-stablecoins/` — Crypto-backed stablecoin engine (MyUSD) with interest + liquidations.
- `challenge-prediction-markets/` — Binary prediction market (YES/NO tokens) with oracle settlement.
- `challenge-zk-voting/` — Privacy-preserving ZK voting using Noir circuits + Solidity verifier. 

Each subfolder contains its own README describing scope, what was implemented, and what’s planned next. 

## Important note (scope)
This repo is **not** a full copy of the original challenge templates—those belong to SpeedRunEthereum / Scaffold-ETH.  
Only my implementation work (primarily `.sol` files, and in some challenges also Noir circuits / small frontend glue) is included here. 

## How to run any challenge locally
1. Open the challenge page linked in that folder’s README. 
2. Create the official template using `npx create-eth ...` (the exact command differs per challenge). 
3. Replace the target contract(s) with the versions from this repo. 
4. Run the standard Scaffold-ETH workflow:
   - `yarn chain`
   - `yarn deploy` (or `yarn deploy --reset`)
   - `yarn start` 

## License / attribution
- My changes in this repo are shared under the MIT license (see `LICENSE`).  
- Challenge descriptions, starter templates, and assets are from SpeedRunEthereum / Scaffold-ETH 2.
