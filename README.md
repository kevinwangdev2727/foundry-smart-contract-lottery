# Foundry Smart Contract Lottery

An on-chain raffle built with Solidity and Foundry, following Patrick Collins'
Cyfrin Updraft course (Section 9). Players enter with ETH, Chainlink
Automation triggers the draw after a set interval, and Chainlink VRF provides
verifiable randomness to pick the winner, who receives the full prize pool.

## How it works

1. `enterRaffle()` — players enter by paying the entrance fee while the
   raffle state is `OPEN`.
2. `checkUpkeep()` / `performUpkeep()` — Chainlink Automation nodes watch
   the conditions (interval passed, state open, players entered, balance
   present) and trigger the draw. `performUpkeep` is callable by anyone;
   safety comes from re-validating the conditions on-chain, not from
   restricting the caller.
3. `fulfillRandomWords()` — the VRF coordinator calls back with a random
   word and proof. The winner is `randomWord % players.length`, the state
   resets, and the prize is sent. This function is `internal`, so only the
   coordinator path can reach it — nobody can pick the winner directly.

## Trust assumptions

- Randomness cannot be produced on-chain: EVM execution is deterministic
  and every input is public or block-producer influenced. VRF replaces
  trust in an operator with a proof verified on-chain, but it adds a
  liveness dependency — if the coordinator never responds, the raffle
  stays in `CALCULATING` state.
- Automation is a convenience, not a trust dependency: anyone can call
  `performUpkeep`, so a keeper outage does not lock the raffle.

## Changes from the course

- The course installs `chainlink-brownie-contracts`, which is now archived
  and marked do-not-use for new projects. This repo uses the canonical
  `smartcontractkit/chainlink-evm` pinned at `contracts-v1.5.0`, with
  OpenZeppelin `v4.9.6` installed for its version-pinned imports.
- Deployment uses Foundry keystore accounts (`--account`) instead of a
  plaintext private key in `.env`.
- Sepolia chain ID corrected to `11155111`.

## Getting started

```bash
make install   # install dependencies
make test      # run unit tests
make coverage  # coverage report
make anvil     # local chain (separate terminal)
make deploy    # deploy to Anvil
make deploy ARGS="--network sepolia"  # deploy to Sepolia