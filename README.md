# FundMe

A decentralized crowdfunding smart contract built with [Foundry](https://book.getfoundry.sh/), using **Chainlink Price Feeds** to enforce a minimum funding amount in USD, denominated and paid in ETH.

Anyone can fund the contract with ETH as long as they send the equivalent of at least **$5 USD**. Only the contract owner can withdraw the collected funds.

---

## ✨ Features

- 💰 **Fund with ETH**, enforced against a live USD minimum via Chainlink price feeds
- 🔐 **Owner-only withdrawals** using a custom error (`FundMe__NotOwner`) and `onlyOwner` modifier
- 🌐 **Network-agnostic deployment** — automatically picks the correct Chainlink price feed for Sepolia, Mainnet, or spins up a local mock on Anvil
- 🧪 **Fully tested** with Foundry's native Solidity test suite
- ⛽ **Gas-optimized** with `immutable` owner and private state + explicit getters
- 🔄 **Receives ETH via `receive()` / `fallback()`** — sending ETH directly to the contract still calls `fund()`

---

## 🏗️ Architecture

```
├── src/
│   ├── FundMe.sol              # Core crowdfunding contract
│   └── PriceConverter.sol      # Library for ETH → USD conversion via Chainlink
├── script/
│   ├── DeployFundMe.s.sol      # Deployment script (network-agnostic)
│   └── HelperConfig.s.sol      # Picks the right price feed per chain / deploys a mock locally
├── test/
│   ├── FundMeTest.t.sol        # Unit tests
│   └── mocks/
│       └── MockV3Aggregator.sol # Local mock of Chainlink's AggregatorV3Interface
└── lib/
    ├── forge-std/
    └── chainlink-brownie-contracts/
```

### How it works

1. **`HelperConfig.s.sol`** checks `block.chainid` at deploy time:
   - Sepolia (`11155111`) → uses the real Chainlink ETH/USD feed
   - Mainnet (`1`) → uses the real Chainlink ETH/USD feed
   - Anything else (e.g. local Anvil, `31337`) → deploys a `MockV3Aggregator` on the fly
2. **`DeployFundMe.s.sol`** reads that config and passes the correct price feed address into `FundMe`'s constructor.
3. **`FundMe.sol`** uses the injected price feed (via `PriceConverter`) to convert `msg.value` into its USD equivalent and enforce the `$5` minimum.

This means the exact same deploy script and test suite work identically whether you're running locally, forking Sepolia, or deploying to Mainnet — no hardcoded addresses.

---

## 🚀 Getting Started

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation) installed (`forge`, `cast`, `anvil`)
- A wallet / private key for testnet deployment (never use a mainnet key with real funds for testing)
- An RPC URL (e.g. from [Alchemy](https://www.alchemy.com/) or [Infura](https://www.infura.io/)) if deploying to a live testnet

### Clone & Install

```bash
git clone https://github.com/<your-username>/FundMe.git
cd FundMe
forge install
```

### Build

```bash
forge build
```

### Test

```bash
forge test
```

Run with verbose traces:

```bash
forge test -vvvv
```

Run a single test:

```bash
forge test --match-test testFundUpdatesFundedDataStructure -vvvv
```

### Gas Report

```bash
forge test --gas-report
```

### Gas Snapshot

```bash
forge snapshot
```

---

## 📡 Deployment

### Local (Anvil)

Start a local node:

```bash
anvil
```

In a separate terminal, deploy:

```bash
forge script script/DeployFundMe.s.sol --rpc-url http://127.0.0.1:8545 --private-key <ANVIL_PRIVATE_KEY> --broadcast
```

### Testnet (Sepolia)

Set your environment variables (in a `.env` file, then `source .env`):

```bash
SEPOLIA_RPC_URL=<your_rpc_url>
PRIVATE_KEY=<your_private_key>
```

Deploy:

```bash
forge script script/DeployFundMe.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast --verify
```

> 🔒 **Security tip:** For anything beyond local testing, prefer Foundry's encrypted keystore over raw private keys:
> ```bash
> cast wallet import defaultKey --interactive
> forge script script/DeployFundMe.s.sol --rpc-url $SEPOLIA_RPC_URL --account defaultKey --broadcast
> ```

---

## 🔧 Interacting with the Contract

**Fund the contract:**

```bash
cast send <CONTRACT_ADDRESS> "fund()" --value 0.1ether --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY
```

**Check your funded amount:**

```bash
cast call <CONTRACT_ADDRESS> "getAddressToAmountFunded(address)" <YOUR_ADDRESS> --rpc-url $SEPOLIA_RPC_URL
```

**Withdraw (owner only):**

```bash
cast send <CONTRACT_ADDRESS> "withdraw()" --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY
```

---

## 📜 Contract Reference

### `FundMe.sol`

| Function                            | Description                                       |
| ----------------------------------- | ------------------------------------------------- |
| `fund()`                            | Accepts ETH; reverts if below `$5` USD equivalent |
| `withdraw()`                        | Owner-only; withdraws full contract balance       |
| `getVersion()`                      | Returns the Chainlink price feed's version        |
| `getOwner()`                        | Returns the contract owner                        |
| `getFunder(uint256 index)`          | Returns a funder's address by index               |
| `getAddressToAmountFunded(address)` | Returns how much a given address has funded       |
| `getPriceFeed()`                    | Returns the active `AggregatorV3Interface`        |

### `PriceConverter.sol`

| Function                                            | Description                                         |
| --------------------------------------------------- | --------------------------------------------------- |
| `getPrice(AggregatorV3Interface)`                   | Fetches the latest ETH/USD price from Chainlink     |
| `getConversionRate(uint256, AggregatorV3Interface)` | Converts a given ETH amount into its USD equivalent |

---

## 🧪 Test Coverage

- ✅ Minimum USD threshold is correctly set
- ✅ Owner is set to the deployer
- ✅ Price feed version resolves correctly
- ✅ Funding below the minimum reverts
- ✅ Funded data structure updates correctly
- ✅ Funders are correctly recorded
- ✅ Only the owner can withdraw
- ✅ Withdrawal correctly zeroes the balance and transfers funds

---

## 🛠️ Built With

- [Foundry](https://book.getfoundry.sh/) — testing & deployment framework
- [Chainlink Price Feeds](https://docs.chain.link/data-feeds) — decentralized price oracle
- [Solidity `^0.8.18`](https://docs.soliditylang.org/)

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).

---

## 🙌 Acknowledgements

Built as part of learning Foundry-based smart contract development, inspired by [Cyfrin Updraft's](https://updraft.cyfrin.io/) Foundry Fundamentals course.