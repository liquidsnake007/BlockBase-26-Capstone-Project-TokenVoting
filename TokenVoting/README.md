# Token Voting

Token Voting is a simple blockchain voting app where each vote is weighted by ERC-20 tokens instead of a single person having one vote. The candidate with the most committed tokens wins.

This project is meant to demonstrate a basic token-based governance flow. A voter must approve the contract to spend tokens on their behalf, then call the voting function to commit those tokens to one candidate.

## What This Project Does

The contract owner deploys the voting contract with the address of an ERC-20 token. After deployment, the owner can add candidates with a name and description while voting is open. Voters choose one candidate and lock in a token amount as their vote weight.

When voting ends, the owner closes the election and the contract records the winning candidate based on the highest total token weight.

## How To Use It

1. Deploy or use an existing ERC-20 token.
2. Deploy `TokenVoting.sol` and pass the token address into the constructor.
3. Add the candidates you want to appear in the vote.
4. Before voting, a user must call `approve()` on the token contract to allow the voting contract to spend the chosen amount.
5. The user then calls `vote(candidateId, amount)` to cast their weighted vote.
6. The owner calls `closeVoting()` when the election should end.

## Important Notes

The contract is reusable. Anyone can deploy their own ERC-20 token, deploy a fresh instance of the voting contract with that token address, and use the same pattern for a different election.

Each wallet can vote only once, and the vote weight is equal to the number of tokens committed.

## Files In This Repo

- `TokenVoting.sol`: the Solidity voting contract
- `voting-dapp.html`: a simple frontend for interacting with the contract
- `ERC20.sol`: a sample ERC-20 token used for testing and demos
