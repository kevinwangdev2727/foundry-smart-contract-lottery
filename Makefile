-include .env

.PHONY: all test clean deploy help install snapshot format anvil coverage coverage-debug createSubscription addConsumer fundSubscription

help:
	@echo "Usage:"
	@echo "  make deploy [ARGS=...]"
	@echo "    example: make deploy ARGS=\"--network sepolia\""
	@echo ""
	@echo "  make createSubscription [ARGS=...]"
	@echo "  make addConsumer [ARGS=...]"
	@echo "  make fundSubscription [ARGS=...]"

all: clean install build

clean:; forge clean

install:; forge install foundry-rs/forge-std --shallow --no-commit && forge install smartcontractkit/chainlink-evm@contracts-v1.5.0 --shallow --no-commit && forge install OpenZeppelin/openzeppelin-contracts@v4.9.6 --shallow --no-commit && forge install transmissions11/solmate --shallow --no-commit && forge install Cyfrin/foundry-devops --shallow --no-commit

build:; forge build

test:; forge test

coverage:; forge coverage

coverage-debug:
	@forge coverage --report debug > coverage.log
	@echo "Wrote coverage.log"

snapshot:; forge snapshot

format:; forge fmt

anvil:; anvil -m 'test test test test test test test test test test test junk' --steps-tracing --block-time 1

NETWORK_ARGS := --rpc-url http://127.0.0.1:8545 --account defaultKey --broadcast

ifeq ($(findstring --network sepolia,$(ARGS)),--network sepolia)
	NETWORK_ARGS := --rpc-url $(SEPOLIA_RPC_URL) --account sepoliaKey --broadcast --verify --etherscan-api-key $(ETHERSCAN_API_KEY) -vvvv
endif

deploy:
	@forge script script/DeployRaffle.s.sol:DeployRaffle $(NETWORK_ARGS)

createSubscription:
	@forge script script/Interactions.s.sol:CreateSubscription $(NETWORK_ARGS)

addConsumer:
	@forge script script/Interactions.s.sol:AddConsumer $(NETWORK_ARGS)

fundSubscription:
	@forge script script/Interactions.s.sol:FundSubscription $(NETWORK_ARGS)