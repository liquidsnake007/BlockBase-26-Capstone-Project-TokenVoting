# Token Voting

Option A is a governance-style voting dApp where participants cast weighted votes by committing ERC-20 tokens. The candidate with the highest accumulated token weight wins.

This is a simplified version of token-weighted governance, the mechanism used by protocols like Uniswap, Compound, Aave, and MakerDAO for on-chain decisions.

## How It Works

The owner deploys the voting contract and passes the address of an existing ERC-20 token. The owner adds candidates. To vote, a participant first calls `approve` on the token contract to authorise the voting contract to spend some of their tokens, then calls `vote()` — which pulls the approved tokens into the voting contract and records the weight. When the owner closes voting, the winner is the candidate with the highest accumulated token weight.

## Prerequisite

This option requires a deployed ERC-20 contract from Day 6. Pass that contract's address to the voting contract constructor. If you cannot find it, check your Remix history, or deploy a fresh token from your Day 5 code first.

## Contract

`TokenVoting.sol` accepts an ERC-20 token address at deployment, lets the owner add candidates while voting is open, and lets token holders vote by committing tokens to one candidate. Each address may vote only once. The owner can close voting and the winner is the candidate with the highest accumulated token weight.

## Notes

Anyone can change the token address in the contract deployment and redeploy their own version to use this voting architecture with a different ERC-20 token.
