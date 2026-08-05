# Uniswap V3 Fork Test

Foundry-based fork tests for studying Uniswap V3 mechanics — minting concentrated liquidity positions against live mainnet state.

## What this does

- Forks Ethereum mainnet using Foundry's cheatcodes
- Reads live pool state (`slot0`) from the USDC/WETH 0.05% pool
- Mints a concentrated liquidity position via `NonfungiblePositionManager`
- Verifies the position was created successfully

## Setup

1. Clone the repo
2. Install [Foundry](https://book.getfoundry.sh/getting-started/installation)
3. Create a `.env` file with your RPC URL:
MAINNET_RPC_URL=https://your-rpc-provider-url
## Usage

### Test
```shell
forge test --match-contract V3MintTest -vvv
```

### Build
```shell
forge build
```

### Format
```shell
forge fmt
```

## Structure

- `test/V3MintTest.t.sol` — main fork test, mints a USDC/WETH position
- `foundry.toml` — Foundry config

## Notes

Studied alongside Uniswap's own repos:
- https://github.com/Uniswap/v3-core
- https://github.com/Uniswap/v3-periphery