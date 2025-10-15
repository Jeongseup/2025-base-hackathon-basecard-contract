# =================================================================
# ======================= DEPLOYMENT COMMANDS =====================
# =================================================================

# .env 파일로부터 환경 변수를 불러옵니다.
# .env 파일에 BASE_SEPOLIA_RPC_URL, BASESCAN_API_KEY, PRIVATE_KEY를 반드시 설정해야 합니다.
include .env
export

.PHONY: deploy-base-sepolia

# Base Sepolia에 배포합니다.
# 사용법: make deploy-base-local
deploy-base-local:
	@echo "🚀 Deploying contracts to Base Local..."
	@forge script script/BaseCard.s.sol:DeployBaseCard
	@echo "✅ Deployment successful!"

# Base Sepolia에 배포합니다.
# 사용법: make deploy-base-sepolia
deploy-base-sepolia:
	@echo "🚀 Deploying contracts to Base Sepolia..."
	@forge script script/BaseCard.s.sol:DeployBaseCard --rpc-url base_sepolia --broadcast --sender 0x0ca3b2fc223a6c83e230e68238a1c80aca22e59f
	@echo "✅ Deployment successful!"

# Base Mainnet에 배포합니다.
# 사용법: make deploy-base-mainnet
deploy-base-mainnet:
	@echo "🚀 Deploying contracts to Base Sepolia..."
	@forge script script/BaseCard.s.sol:DeployBaseCard --rpc-url base_mainnet --broadcast
	@echo "✅ Deployment successful!"	

# wallet list
#cast wallet list

# import deployer wallet 
#cast wallet import deployer --mnemonic .mn