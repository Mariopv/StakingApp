# StakingApp

A simple staking protocol written in Solidity and tested with Foundry.

Users deposit a fixed amount of an ERC20 token and, once the staking period has passed, can claim a reward paid in ETH.

## Contracts

### `StakingToken.sol`
ERC20 token used for staking, built on OpenZeppelin's `ERC20`. Anyone can call `mint(amount)` to get tokens, which makes testing easy.

### `StakingApp.sol`
The staking contract, owned by an admin (OpenZeppelin `Ownable`).

| Function | Who | Description |
|---|---|---|
| `depositTokens(amount)` | User | Deposits exactly `stakingFixedAmount` tokens (requires a prior `approve`). One deposit per user. |
| `withdrawTokens()` | User | Withdraws the user's staked balance. |
| `claimRewards()` | User | Sends `reward` ETH to the user if at least `stakingPeriod` seconds have passed since their deposit or last claim. |
| `changeStakingPeriod(newPeriod)` | Owner | Updates the staking period. |
| `receive()` | Owner | Funds the contract with ETH to pay rewards. |

Constructor parameters: staking token address, owner, staking period, fixed staking amount and reward.

## Tech stack

- Solidity `0.8.37`
- [Foundry](https://book.getfoundry.sh/) (forge, forge-std `v1.17.0`)
- [OpenZeppelin Contracts](https://github.com/OpenZeppelin/openzeppelin-contracts) `v5.7.0`

## Getting started

```bash
git clone --recurse-submodules https://github.com/Mariopv/StakingApp.git
cd StakingApp
forge build
forge test
```

If you cloned without `--recurse-submodules`, run `git submodule update --init --recursive`.

## Tests

```bash
forge test -vvv     # run tests with traces
forge coverage      # coverage report
```

The suite covers deployment, ownership checks on `changeStakingPeriod`, ETH funding via `receive()` and token minting.
