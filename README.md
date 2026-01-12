# Solidity-Advance-projects

A collection of my **solutions** to advanced SpeedRunEthereum (Scaffold-ETH 2) challenges—focused on smart contract logic (and minimal supporting code where required). [web:200]

## What’s inside
Each folder corresponds to one SpeedRunEthereum challenge:

- `challenges-dex/` — DEX challenge (ETH ↔ ERC20 swap / AMM mechanics). [web:198]
- `challenge-over-collateralized-lending/` — Over-collateralized lending + liquidation mechanics. [web:276]
- `challenge-stablecoins/` — Crypto-backed stablecoin engine (MyUSD) with interest + liquidations. [web:200]
- `challenge-prediction-markets/` — Binary prediction market (YES/NO tokens) with oracle settlement. [web:258]
- `challenge-zk-voting/` — Privacy-preserving ZK voting using Noir circuits + Solidity verifier. [web:266]

Each subfolder contains its own README describing scope, what was implemented, and what’s planned next. [web:205]

## Important note (scope)
This repo is **not** a full copy of the original challenge templates—those belong to SpeedRunEthereum / Scaffold-ETH. [web:205]  
Only my implementation work (primarily `.sol` files, and in some challenges also Noir circuits / small frontend glue) is included here. [web:205]

## How to run any challenge locally
1. Open the challenge page linked in that folder’s README. [web:200]
2. Create the official template using `npx create-eth ...` (the exact command differs per challenge). [web:200]
3. Replace the target contract(s) with the versions from this repo. [web:205]
4. Run the standard Scaffold-ETH workflow:
   - `yarn chain`
   - `yarn deploy` (or `yarn deploy --reset`)
   - `yarn start` [web:205]

## License / attribution
- My changes in this repo are shared under the MIT license (see `LICENSE`).  
- Challenge descriptions, starter templates, and assets are from SpeedRunEthereum / Scaffold-ETH 2. [web:205]
