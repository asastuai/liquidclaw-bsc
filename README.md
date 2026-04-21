<div align="center">

# LiquidClaw Contracts

### Solidity contracts for the LiquidClaw Finance AMM DEX

**[→ Live frontend at liquidclawfinance.com](https://liquidclawfinance.com)**

[![BSC Mainnet](https://img.shields.io/badge/BSC-deployed-F0B90B.svg)](https://liquidclawfinance.com)
[![Base L2](https://img.shields.io/badge/Base-deployed-0052FF.svg)](https://liquidclawfinance.com)
[![Foundry](https://img.shields.io/badge/tests-Foundry-363636.svg)](https://book.getfoundry.sh/)
[![License](https://img.shields.io/badge/license-Apache%202.0%20+%20GPL--3.0-blue.svg)](LICENSE)
[![Frontend](https://img.shields.io/badge/frontend-liquidclaw--amm---blueviolet.svg)](https://github.com/asastuai/liquidclaw-amm-)

ve(3,3) AMM contracts — rewrite and redesign of the Solidly architecture. Deployed on BSC mainnet and Base L2.

</div>

---

## What this repo contains

The **on-chain contracts** for [LiquidClaw Finance](https://liquidclawfinance.com). 13 contracts deployed and verified across BSC mainnet and Base L2, implementing the ve(3,3) liquidity + governance flywheel: swap, lock, vote, earn.

The frontend that serves `liquidclawfinance.com` lives at [asastuai/liquidclaw-amm-](https://github.com/asastuai/liquidclaw-amm-).

**Lineage.** This is a rewrite / redesign of the Solidly architecture, built on top of the Aerodrome reference implementation. Original source under GPL-3.0 and Apache 2.0 — see [LICENSE](LICENSE), [LICENSE.GPL3](LICENSE.GPL3), [LICENSE.MIT](LICENSE.MIT), and [NOTICE](NOTICE) for attribution details.

---

## Contract architecture

### AMM

| Contract | Purpose |
|----------|---------|
| `Pool.sol` | Constant-product AMM pool (Uniswap V2 compatible interface) |
| `Router.sol` | Multi-hop swaps, deposit, withdrawal |
| `PoolFees.sol` | Fee accounting separated from reserves |
| `ProtocolLibrary.sol` | Price-impact and routing helpers |
| `FactoryRegistry.sol` | Registry of approved factories (pools, gauges, rewards) |

### Tokenomics (ve(3,3))

| Contract | Purpose |
|----------|---------|
| `Aero.sol` | Protocol ERC-20 token (LiquidClaw ecosystem token) |
| `VotingEscrow.sol` | (ve)NFT — lock tokens to receive voting power + boosted rewards |
| `Minter.sol` | Emissions distribution to gauges + rebases |
| `RewardsDistributor.sol` | Rebase distribution to (ve) lockers |
| `VeArtProxy.sol` | (ve)NFT art with upgradability |
| `AirdropDistributor.sol` | Permanent-locked (ve)NFT distribution |

### Protocol mechanics

| Contract | Purpose |
|----------|---------|
| `Voter.sol` | Per-epoch vote aggregation, gauge + reward creation, emission distribution |
| `Gauge.sol` | Per-pool reward streams proportional to vote share |
| `rewards/Reward.sol` | Base reward contract (stake-to-earn primitive) |
| `rewards/VotingReward.sol` | Vote-weighted rewards (fees + bribes) |
| `rewards/FeesVotingReward.sol` | Distributes LP fees to voters of the gauge |
| `rewards/BribeVotingReward.sol` | Distributes external bribes to voters |
| `rewards/ManagedReward.sol` | Staking for delegated "managed" (ve)NFTs |
| `rewards/LockedManagedReward.sol` | Compounded rewards for managed NFTs |
| `rewards/FreeManagedReward.sol` | Passed-through rewards for managed NFT depositors |

### Governance

| Contract | Purpose |
|----------|---------|
| `ProtocolGovernor.sol` | OpenZeppelin Governor — token whitelist, emission updates, managed veNFT creation |
| `EpochGovernor.sol` | Lightweight per-epoch governance for emission adjustments |

See [SPECIFICATION.md](SPECIFICATION.md) for the full protocol specification and [VOTINGESCROW.md](VOTINGESCROW.md) for ve-lock mechanics.

---

## Development

Foundry-based toolchain.

```bash
# Install
forge install

# Build
forge build

# Run the test suite
forge test

# Formatting
yarn format            # prettier
yarn lint              # solhint
```

### Base mainnet fork tests

Inherit `BaseTest` in `BaseTest.sol` and set `deploymentType = Deployment.FORK`. Requires `BASE_RPC_URL` in `.env`. Optional: `BLOCK_NUMBER` to pin fork state for faster, deterministic runs.

---

## Deployment

Live on BSC mainnet and Base L2. Deployed contract addresses are surfaced directly through the frontend at [liquidclawfinance.com](https://liquidclawfinance.com) — verified on BscScan and BaseScan at the time of interaction. See `script/` for deployment scripts and `PERMISSIONS.md` for access control rules.

---

## Related repositories

- [**liquidclaw-amm-**](https://github.com/asastuai/liquidclaw-amm-) — Production frontend (Next.js, wagmi/viem)
- [**asastuai**](https://github.com/asastuai/asastuai) — Developer profile and full portfolio

---

## License

Apache 2.0 + GPL-3.0 for inherited Solidly / Aerodrome components. See [LICENSE](LICENSE), [LICENSE.GPL3](LICENSE.GPL3), [LICENSE.MIT](LICENSE.MIT), and [NOTICE](NOTICE).

---

Built by [Juan Cruz Maisu](https://github.com/asastuai) · Buenos Aires, Argentina
