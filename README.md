# BaseCard MVP

This project implements the smart contracts for the BaseCard MVP, a system where users can mint an NFT representing their profile card and earn tokens for certain actions.

This project is built using the [Foundry](https://book.getfoundry.sh/) framework.

## Core Features

- **Mint-to-Earn**: Users receive `CARD` tokens when they mint their `BaseCard` NFT for the first time.
- **Link-to-Earn**: Users receive `CARD` tokens when their social profiles (e.g., X/Twitter) are linked to their `BaseCard` NFT by the contract owner.
- **ERC721 `BaseCard` NFT**: A non-fungible token representing the user's identity card.
- **ERC20 `CARD` Token**: A fungible token used for rewards within the ecosystem.

## Contracts

- `src/BaseCard.sol`: The main ERC721 contract for the NFT profile cards.
- `src/CardToken.sol`: The ERC20 reward token contract.

## Development

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation)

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

### Usage

This project provides several `make` commands to simplify common tasks like deployment and contract interaction.

First, ensure you have a `.env` file in the root directory with the following environment variables:

```
NETWORK=<your_rpc_url_for_network_e.g._base_sepolia>
PRIVATE_KEY=<your_deployer_private_key>
BASE_CARD_ADDRESS=<deployed_basecard_contract_address>
CARD_TOKEN_ADDRESS=<deployed_cardtoken_contract_address>
```

#### 1. Deploy Contracts

Deploys the `CardToken` and `BaseCard` contracts to the specified network. The deployed contract addresses will be printed to the console.

```shell
$ make deploy NETWORK=<network_name>
# Example: make deploy NETWORK=base_sepolia
```

#### 2. Mint a BaseCard NFT

Mints a new `BaseCard` NFT for the caller. The caller receives `MINT_2_EARN_AMOUNT` of CARD tokens.

```shell
$ make mint-nft BASE_CARD_ADDRESS=<address> NICKNAME=<nickname> BIO=<bio> IMAGE_URI=<image_uri> BASENAME=<basename>
# Example: make mint-nft BASE_CARD_ADDRESS=0x... NICKNAME="John Doe" BIO="Web3 Enthusiast" IMAGE_URI="ipfs://..." BASENAME="johndoe"
```

#### 3. Get Token URI

Retrieves the `tokenURI` for a given `tokenId`.

```shell
$ make token-uri BASE_CARD_ADDRESS=<address> TOKEN_ID=<id>
# Example: make token-uri BASE_CARD_ADDRESS=0x... TOKEN_ID=1
```

#### 4. Link a Social Account

Adds or updates an allowed social link for a specific NFT. The NFT owner receives `LINK_2_EARN_AMOUNT` of CARD tokens.

```shell
$ make link-social BASE_CARD_ADDRESS=<address> TOKEN_ID=<id> KEY=<social_key> VALUE=<social_value>
# Example: make link-social BASE_CARD_ADDRESS=0x... TOKEN_ID=1 KEY="x" VALUE="@yourhandle"
```

#### 5. Update Basename

Updates the `basename` for a specific NFT.

```shell
$ make update-basename BASE_CARD_ADDRESS=<address> TOKEN_ID=<id> BASENAME=<new_basename>
# Example: make update-basename BASE_CARD_ADDRESS=0x... TOKEN_ID=1 BASENAME="newname"
```

#### 6. Update Bio

Updates the `bio` for a specific NFT.

```shell
$ make update-bio BASE_CARD_ADDRESS=<address> TOKEN_ID=<id> BIO=<new_bio>
# Example: make update-bio BASE_CARD_ADDRESS=0x... TOKEN_ID=1 BIO="Updated bio text"
```
