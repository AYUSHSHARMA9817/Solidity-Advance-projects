# SpeedRunEthereum — ZK Voting (Solution)

## Context
This project is my solution for the SpeedRunEthereum **ZK Voting** challenge: a privacy-preserving on-chain voting dApp where eligible users can vote **exactly once** without revealing their identity or linking their vote to their registration address.
It uses a commitment + nullifier scheme, a Lean Incremental Merkle Tree (LeanIMT) for membership, and Noir + Barretenberg to generate a Solidity verifier contract.

## Official challenge link
https://speedrunethereum.com/challenge/zk-voting

## What this folder contains
Only the code I wrote/modified for the challenge (no full template repo dump). This typically includes Solidity + Noir circuit + small frontend TS changes needed to generate proofs and vote.

## High-level architecture
- **Registration:** user submits a commitment that is inserted into a LeanIMT on-chain.
- **Proof generation (client-side):** user generates a ZK proof of membership (commitment in tree) and correctness of nullifier hash.
- **Voting:** user submits the proof + public inputs from a **burner wallet** to avoid linking vote to registration address; the contract checks proof validity and blocks double-voting via nullifier hashes.

## Main components (typical)
Solidity (Hardhat):
- `packages/hardhat/contracts/Voting.sol` (registration + voting + nullifier tracking)
- `packages/hardhat/contracts/Verifier.sol` (generated verifier, replaces placeholder)
- LeanIMT / Poseidon library deployments (wired in deploy script)

Noir circuits:
- `packages/circuits/src/main.nr` (commitment + Merkle membership constraints)

Frontend (Next.js/TS):
- Commitment generation (nullifier/secret + Poseidon hash)
- Proof generation (rebuild tree from events, create witness, generate proof)
- Burner wallet vote submission (Hardhat flow; optionally Sepolia AA flow)

## Implemented features (high level)
- Allowlist gate (template-provided) + on-chain registration into LeanIMT
- Commitment scheme: `commitment = H(nullifier, secret)`
- Nullifier hash tracking to enforce one-person-one-vote without revealing identity
- Noir circuit constraints for:
  - recomputing and matching `nullifier_hash`
  - Merkle root membership check against on-chain root
  - binding the vote to the proof inputs
- Generated Solidity verifier via Barretenberg and wired into `Voting.sol`
- Voting from a burner wallet to reduce linkability between registration and vote

## Tooling / versions (from challenge)
This challenge requires Noir + Barretenberg versions compatible with the provided starter:
- `nargo` (Noir) and `bb` (Barretenberg) must match the versions expected by the template.
- Windows users typically need WSL for Noir tooling.

Circuit workflow (typical)
- cd packages/circuits
- nargo compile
- bb write_vk ... (generate verification key)
- bb write_solidity_verifier ... (generate Verifier.sol)
- Replace the placeholder verifier in the Hardhat contracts folder, then redeploy.

## Future work / improvements (not implemented)
The challenge outlines several “real-world” considerations. These are not implemented (or only partially explored) in this repo:
- Root history buffer (accept proofs for a recent window of roots to avoid stale-proof failures when the tree root changes)
- Dedicated indexer service (avoid rebuilding the Merkle tree in the browser from events; handle reorgs and performance)
- Clear registration/voting phases (separate registration window to grow anonymity set before voting starts)
- Stronger privacy guarantees (this is not full MACI / coercion resistance; users may still be able to prove how they voted if they reveal data)
- Production-grade gas sponsorship / paymaster infra (beyond template/demo setup)
- Security hardening: property tests, fuzzing, formal verification targets, and tighter input validation where applicable

## Notes / disclaimer
Educational implementation for learning ZK membership proofs + private voting mechanics.
Not audited; do not deploy to mainnet or use with real value without a thorough security review.
