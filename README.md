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

## Deployment

- Sepolia Raffle: `0xc37C9D7ec71cA1E0De5C77483BF7EBC8F4a2f46f`
  (verified on Sourcify; Etherscan verification pending retry)
- VRF subscription: `53674581064069807215628390904973177274827065515322529680937645152649026674505`
- Manual round verified on Sepolia: enter → checkUpkeep → performUpkeep →
  VRF fulfill → winner paid, state back to OPEN.

## Changes from the course

- The course installs `chainlink-brownie-contracts`, which is now archived
  and marked do-not-use for new projects. This repo uses the canonical
  `smartcontractkit/chainlink-evm` pinned at `contracts-v1.5.0`, with
  OpenZeppelin `v4.9.6` installed for its version-pinned imports.
- Deployment uses Foundry keystore accounts (`--account`) instead of a
  plaintext private key in `.env`.
- Sepolia chain ID corrected to `11155111`.
- Chainlink Automation is deprecated in favor of CRE, so the upkeep
  registration step from the course no longer applies. `performUpkeep`
  is anyone-callable by design; the draw was triggered manually for
  verification, and automation is being migrated to a CRE workflow.
- The course funds the VRF subscription with 3 LINK, but the current
  Sepolia gas lane requires a minimum balance (Max Cost) of ~74.5 LINK
  for a 500,000 callback gas limit at 500 Gwei max gas price. The
  request stayed pending until the subscription was topped up; only
  the actual cost is deducted after fulfillment.

## Getting started

```bash
make install   # install dependencies
make test      # run unit tests
make coverage  # coverage report
make anvil     # local chain (separate terminal)
make deploy    # deploy to Anvil
make deploy ARGS="--network sepolia"  # deploy to Sepolia