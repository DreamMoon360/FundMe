-include .env

.PHONY: all test clean deploy fund withdraw help install snapshot format anvil

help:
	@echo "Usage:"
	@echo "  make build            - Compile contracts"
	@echo "  make test             - Run tests"
	@echo "  make test-v           - Run tests with verbose traces"
	@echo "  make snapshot         - Generate gas snapshot"
	@echo "  make format           - Format Solidity code"
	@echo "  make anvil            - Start a local Anvil node"
	@echo "  make deploy-anvil     - Deploy to local Anvil"
	@echo "  make deploy-sepolia   - Deploy to Sepolia testnet"
	@echo "  make fund             - Call fund() on deployed contract (Sepolia)"
	@echo "  make withdraw         - Call withdraw() on deployed contract (Sepolia)"
	@echo "  make clean            - Remove build artifacts"
	@echo "  make install          - Install project dependencies"

all: clean install build

clean:
	forge clean

install:
	forge install foundry-rs/forge-std 
	forge install smartcontractkit/chainlink-brownie-contracts@1.3.0
	forge install Cyfrin/foundry-devops

build:
	forge build

test:
	forge test

test-v:
	forge test -vvvv

snapshot:
	forge snapshot

format:
	forge fmt

anvil:
	anvil --steps-tracing --block-time 1

# Local Anvil default account #0 private key (safe to hardcode — Anvil's keys are public/well-known)
DEFAULT_ANVIL_KEY := 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

deploy-anvil:
	forge script script/DeployFundMe.s.sol:DeployFundMe --rpc-url http://127.0.0.1:8545 --private-key $(DEFAULT_ANVIL_KEY) --broadcast

deploy-sepolia:
	forge script script/DeployFundMe.s.sol:DeployFundMe --rpc-url $(SEPOLIA_RPC_URL) --private-key $(PRIVATE_KEY) --broadcast --verify --etherscan-api-key $(ETHERSCAN_API_KEY)

fund:
	forge script script/Interactions.s.sol:FundFundMe --rpc-url $(SEPOLIA_RPC_URL) --private-key $(PRIVATE_KEY) --broadcast

withdraw:
	forge script script/Interactions.s.sol:WithdrawFundMe --rpc-url $(SEPOLIA_RPC_URL) --private-key $(PRIVATE_KEY) --broadcast