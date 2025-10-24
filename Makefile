# =================================================================
# ======================= DEPLOYMENT COMMANDS =====================
# =================================================================

# .env 파일로부터 환경 변수를 불러옵니다.
# .env 파일에 BASE_SEPOLIA_RPC_URL, BASESCAN_API_KEY, PRIVATE_KEY를 반드시 설정해야 합니다.
include .env
export

.PHONY: deploy mint-nft mint-nft-for token-uri link-social update-basename update-bio

# =============================================================
#          Deploy Contract
# =============================================================

# Deploy contracts to a specified network.
# Usage: make deploy NETWORK=<network_name>
# Example: make deploy NETWORK=base_sepolia
deploy:
	@echo "🚀 Deploying contracts to $(NETWORK)..."
	@forge script script/DeployBaseCard.s.sol --rpc-url $(NETWORK) --broadcast --sender $(ETH_FROM)
	@echo "✅ Deployment successful!"

# =============================================================
#          Read Functions (cast call - 가스비 불필요)
# =============================================================

## @notice [조회] 특정 토큰 ID의 메타데이터 URI를 가져옵니다.
# Usage: make token-uri <id> or make token-uri TOKEN_ID=<id>
token-uri:
	@if [ -z "$(filter-out $@,$(MAKECMDGOALS))" ] && [ -z "$(TOKEN_ID)" ]; then \
		echo "❌ Error: TOKEN_ID is required. Usage: make token-uri <id> or make token-uri TOKEN_ID=<id>"; \
		exit 1; \
	fi
	@TOKEN_ID=$${TOKEN_ID:-$(filter-out $@,$(MAKECMDGOALS))}; \
	echo "🔍 Getting tokenURI for Token ID $$TOKEN_ID on $(NETWORK)..."; \
	cast call $(BASE_CARD_ADDRESS) "tokenURI(uint256)(string)" $$TOKEN_ID --rpc-url "$(NETWORK)"; \
	echo "✅ Token URI retrieved!"

## @notice [조회] 특정 토큰 ID의 소셜 링크 값을 가져옵니다.
# Usage: make get-social TOKEN_ID=<id> KEY=<social_key>
get-social:
	@echo "🔍 Getting social value for key $(KEY) on Token ID $(TOKEN_ID)..."
	@cast call $(BASE_CARD_ADDRESS) "getSocial(uint256,string)(string)" $(TOKEN_ID) "$(KEY)" \
		--rpc-url "$(NETWORK)"

## @notice [조회] 특정 소셜 키가 허용되었는지 확인합니다.
# Usage: make is-allowed-social-key KEY=<social_key>
is-allowed-social-key:
	@echo "🔍 Checking if social key '$(KEY)' is allowed..."
	@cast call $(BASE_CARD_ADDRESS) "isAllowedSocialKey(string)(bool)" "$(KEY)" \
		--rpc-url "$(NETWORK)"

## @notice [조회] 특정 주소가 이미 민팅했는지 확인합니다.
# Usage: make check-has-minted ADDRESS=<user_address>
check-has-minted:
	@echo "🔍 Checking mint status for $(ADDRESS)..."
	@cast call $(BASE_CARD_ADDRESS) "hasMinted(address)(bool)" $(ADDRESS) \
		--rpc-url "$(NETWORK)"

## @notice [조회] CARD 토큰의 Decimals를 가져옵니다.
# Usage: make get-token-decimals
get-token-decimals:
	@echo "🔍 Getting CARD token decimals..."
	@cast call $(BASE_CARD_ADDRESS) "tokenDecimals()(uint8)" --rpc-url "$(NETWORK)"

# =============================================================
#         Write Functions (cast send - PRIVATE_KEY 필요)
# =============================================================

## @notice [쓰기] 새로운 BaseCard NFT를 민팅합니다. (구조체 인자 사용)
# Usage: make mint-nft NICKNAME=<name> BIO=<b> IMAGE_URI=<i> BASENAME=<bn>

# Test Data
NICKNAME="Jeongseup"
ROLE="Developer"
BIO='I am Jeongseup, a blockchain developer passionate about decentralized technologies.'
IMAGE_URI="ipfs://bafybeihsyxzgalb6y4jsqvo4675htm6itxhkbypw6nipukw56biquiuiuu"
BASENAME="jeongseup.base.eth"
SOCIAL_KEYS=["x","farcaster"]
SOCIAL_VALUES=["jeongseup","cosmoseup.farcaster.eth"]
mint-nft:
	@echo "⛏️ Minting NFT with social links on $(NETWORK)..."
	@cast send $(BASE_CARD_ADDRESS) \
	"mintBaseCard((string,string,string,string,string),string[],string[])" \
	"(\"$(IMAGE_URI)\", \"$(NICKNAME)\", \"$(ROLE)\", \"$(BIO)\", \"$(BASENAME)\")" \
	"$(SOCIAL_KEYS)" \
	"$(SOCIAL_VALUES)" \
	--rpc-url "$(NETWORK)" --private-key $(PRIVATE_KEY) -vvvv
	@echo "✅ NFT Minted!"	
	
## @notice [쓰기/테스트] Owner가 특정 주소를 대신해서 BaseCard NFT를 민팅합니다.
# Usage: make mint-nft-for RECIPIENT=<address> NICKNAME=<name> ROLE=<role> BIO=<b> IMAGE_URI=<i> BASENAME=<bn>
RECIPIENT="0x1234567890123456789012345678901234567890"
NICKNAME="Jeongseup"
ROLE="Developer"
BIO='I am Jeongseup, a blockchain developer passionate about decentralized technologies.'
IMAGE_URI="ipfs://bafybeihsyxzgalb6y4jsqvo4675htm6itxhkbypw6nipukw56biquiuiuu"
BASENAME="jeongseup.base.eth"
SOCIAL_KEYS=["x","farcaster"]
SOCIAL_VALUES=["jeongseup","cosmoseup.farcaster.eth"]
mint-nft-for:
	@echo "⛏️ Minting NFT for $(RECIPIENT) on $(NETWORK)..."
	@cast send $(BASE_CARD_ADDRESS) \
	"mintBaseCardFor(address,(string,string,string,string,string),string[],string[])" \
	"$(RECIPIENT)" \
	"(\"$(IMAGE_URI)\", \"$(NICKNAME)\", \"$(ROLE)\", \"$(BIO)\", \"$(BASENAME)\")" \
	"$(SOCIAL_KEYS)" \
	"$(SOCIAL_VALUES)" \
	--rpc-url "$(NETWORK)" -vvvv
	@echo "✅ NFT Minted for $(RECIPIENT)!"	

## @notice [쓰기] NFT에 소셜 링크를 연결합니다.
# Usage: make link-social TOKEN_ID=<id> KEY=<social_key> VALUE=<social_value>
link-social:
	@echo "🔗 Linking social account for Token ID $(TOKEN_ID) on $(NETWORK)..."
	@cast send $(BASE_CARD_ADDRESS) "linkSocial(uint256,string,string)" $(TOKEN_ID) "$(KEY)" "$(VALUE)" \
	--rpc-url "$(NETWORK)" --private-key $(PRIVATE_KEY)
	@echo "✅ Social account linked!"

## @notice [쓰기] NFT의 닉네임을 업데이트합니다.
# Usage: make update-nickname TOKEN_ID=<id> NICKNAME=<new_nickname>
update-nickname:
	@echo "✏️ Updating nickname for Token ID $(TOKEN_ID) on $(NETWORK)..."
	@cast send $(BASE_CARD_ADDRESS) "updateNickname(uint256,string)" $(TOKEN_ID) "$(NICKNAME)" \
	--rpc-url "$(NETWORK)" --private-key $(PRIVATE_KEY)
	@echo "✅ Nickname updated!"

## @notice [쓰기] NFT의 Bio(자기소개)를 업데이트합니다.
# Usage: make update-bio TOKEN_ID=<id> BIO=<new_bio>
update-bio:
	@echo "✏️ Updating bio for Token ID $(TOKEN_ID) on $(NETWORK)..."
	@cast send $(BASE_CARD_ADDRESS) "updateBio(uint256,string)" $(TOKEN_ID) "$(BIO)" \
	--rpc-url "$(NETWORK)" --private-key $(PRIVATE_KEY)
	@echo "✅ Bio updated!"

## @notice [쓰기] NFT의 이미지 URI를 업데이트합니다.
# Usage: make update-image-uri TOKEN_ID=<id> IMAGE_URI=<new_image_uri>
update-image-uri:
	@echo "✏️ Updating image URI for Token ID $(TOKEN_ID) on $(NETWORK)..."
	@cast send $(BASE_CARD_ADDRESS) "updateImageURI(uint256,string)" $(TOKEN_ID) "$(IMAGE_URI)" \
	--rpc-url "$(NETWORK)" --private-key $(PRIVATE_KEY)
	@echo "✅ Image URI updated!"

## @notice [쓰기] NFT의 Basename을 업데이트합니다.
# Usage: make update-basename TOKEN_ID=<id> BASENAME=<new_basename>
update-basename:
	@echo "✏️ Updating basename for Token ID $(TOKEN_ID) on $(NETWORK)..."
	@cast send $(BASE_CARD_ADDRESS) "updateBasename(uint256,string)" $(TOKEN_ID) "$(BASENAME)" \
	--rpc-url "$(NETWORK)" --private-key $(PRIVATE_KEY)
	@echo "✅ Basename updated!"


# =============================================================
#          Owner Functions (cast send - PRIVATE_KEY 필요)
# =============================================================

## @notice [관리자] 소셜 링크 허용 목록을 관리합니다.
# Usage: make set-allowed-social-key KEY=<key> IS_ALLOWED=<true_or_false>
set-allowed-social-key:
	@echo "🔑 Setting allowed social key: $(KEY) to $(IS_ALLOWED)..."
	@cast send $(BASE_CARD_ADDRESS) "setAllowedSocialKey(string,bool)" "$(KEY)" $(IS_ALLOWED) \
	--rpc-url "$(NETWORK)" --private-key $(PRIVATE_KEY)
	@echo "✅ Key status updated!"

# wallet list
wallet-list:
	@cast wallet list

# import deployer wallet
#cast wallet import deployer --mnemonic .mn

# =============================================================
#          Positional Arguments Handler
# =============================================================

# This target handles positional arguments for commands that support them
# It prevents make from trying to execute the argument as a target
%:
	@:
