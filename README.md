# BaseCard MVP

This project implements the smart contracts for the BaseCard MVP, a system where users can mint an NFT representing their profile card and earn tokens for certain actions.

This project is built using the [Foundry](https://book.getfoundry.sh/) framework.

## Core Features

-   **Mint-to-Earn**: Users receive `CARD` tokens when they mint their `BaseCard` NFT for the first time.
-   **Link-to-Earn**: Users receive `CARD` tokens when their social profiles (e.g., X/Twitter) are linked to their `BaseCard` NFT by the contract owner.
-   **ERC721 `BaseCard` NFT**: A non-fungible token representing the user's identity card.
-   **ERC20 `CARD` Token**: A fungible token used for rewards within the ecosystem.

## Contracts

-   `src/BaseCard.sol`: The main ERC721 contract for the NFT profile cards.
-   `src/CardToken.sol`: The ERC20 reward token contract.

## Development

### Prerequisites

-   [Foundry](https://book.getfoundry.sh/getting-started/installation)

### Build

Compile the smart contracts:

```shell
$ forge build
```

### Test

Run the test suite:

```shell
$ forge test
```

To see test coverage:

```shell
$ forge coverage
```

### Format

Format the code:

```shell
$ forge fmt
```

### Deploy

To deploy the contracts, you can use the deployment script. This script will deploy `CardToken` and `BaseCard` and fund the `BaseCard` contract with reward tokens.

First, set your environment variables in a `.env` file (and ensure it's in your `.gitignore`):

```
RPC_URL=<your_base_sepolia_rpc_url>
PRIVATE_KEY=<your_deployer_private_key>
```

Then run the deployment script:

```shell
$ forge script script/BaseCard.s.sol:DeployBaseCard --rpc-url $RPC_URL --private-key $PRIVATE_KEY --broadcast --verify
```
*Note: The `--verify` flag will attempt to verify the contracts on Basescan if you have `ETHERSCAN_API_KEY` set.*

### Interacting with Contracts (using Cast)

Once deployed, you can interact with the contracts using `cast`.

**Example: Mint a BaseCard NFT**

This calls the `mintBaseCard` function from your own account.

```shell
$ cast send <BASECARD_CONTRACT_ADDRESS> "mintBaseCard()" --private-key <YOUR_PRIVATE_KEY>
```

**Example: Link a social account (Owner only)**

This calls the `linkSocial` function. This can only be done by the owner of the `BaseCard` contract.

```shell
$ cast send <BASECARD_CONTRACT_ADDRESS> "linkSocial(address,string,string)" <USER_ADDRESS> "X" "your_twitter_handle" --private-key <OWNER_PRIVATE_KEY>
```