# mintBaseCardFor 테스트 케이스 요약

## ✅ 추가된 테스트 케이스

### 1. `test_MintBaseCardFor_WithTemplateData()`

**목적:** template.json 데이터로 mintBaseCardFor가 정상 작동하는지 테스트

**테스트 데이터:**

```solidity
address recipient = 0x1234567890123456789012345678901234567890;
imageURI = "ipfs://bafybeiglryob2jaboep47m6ge2m6e26r6sfqqxy2uyhl2bnq2obzhbk7z4";
nickname = "JellyJelly";
role = "Designer";
bio = "I'm JellyJelly, a designer who loves to create beautiful things.";
basename = "jellyjelly.base.eth";

Social Links:
- x: "https://x.com/luckyjerry"
- farcaster: "https://farcaster.xyz/luckyjerry"
- github: "https://github.com/luckyjerry"
- website: "https://luckyjerry.com"
```

**검증 항목:**

1. ✅ NFT가 recipient에게 민팅됨
2. ✅ `hasMinted[recipient]` = true
3. ✅ 보상 지급: 10 CARD (민팅) + 20 CARD (소셜 링크 4개 × 5)
4. ✅ tokenURI가 생성됨
5. ✅ 모든 소셜 링크가 올바르게 저장됨

---

### 2. `test_RevertWhen_NonOwnerCallsMintBaseCardFor()`

**목적:** Non-owner가 호출 시 실패하는지 확인

**검증:**

- ❌ `Ownable.OwnableUnauthorizedAccount` 에러 발생 확인

---

### 3. `test_RevertWhen_RecipientAlreadyMinted()`

**목적:** 이미 민팅한 주소에 대해 다시 민팅 시도 시 실패

**시나리오:**

1. Owner가 recipient를 위해 NFT 민팅 (성공)
2. 같은 recipient에 대해 다시 민팅 시도
3. ❌ `AlreadyMinted` 에러 발생 확인

---

### 4. `test_MintBaseCardFor_WithoutSocialLinks()`

**목적:** 소셜 링크 없이 민팅 가능한지 확인

**검증:**

1. ✅ NFT 민팅 성공
2. ✅ 보상은 10 CARD만 지급 (소셜 링크 보상 없음)

---

### 5. `test_MintBaseCardFor_RecipientOwnsNFT()`

**목적:** NFT 소유자가 recipient인지 확인

**검증:**

1. ✅ Owner가 민팅했지만 NFT는 recipient이 소유
2. ✅ Recipient이 소유자이므로 updateNickname 등 owner 함수 호출 가능

---

### 6. `test_RevertWhen_MismatchedSocialArrays()`

**목적:** Social keys와 values 배열 길이 불일치 시 실패

**검증:**

- ❌ "Mismatched social keys and values" 에러 발생 확인

---

## 🎯 테스트 커버리지

### 성공 케이스

- ✅ 정상 민팅 (template.json 데이터 포함)
- ✅ 소셜 링크 없는 민팅
- ✅ Recipient 소유권 확인

### 실패 케이스

- ❌ Non-owner 호출
- ❌ 중복 민팅
- ❌ 배열 길이 불일치

### 보상 검증

- ✅ 민팅 보상 (10 CARD)
- ✅ 소셜 링크 보상 (각 5 CARD)
- ✅ 보상이 recipient에게 지급됨

### 데이터 저장 검증

- ✅ CardData (nickname, role, bio, basename, imageURI)
- ✅ Social links (x, farcaster, github, website)
- ✅ hasMinted 상태 업데이트

---

## 🔧 수동 테스트 방법

Foundry 테스트에 문제가 있는 경우, 다음과 같이 수동으로 테스트할 수 있습니다:

### 1. 컴파일 확인

```bash
forge build
```

### 2. 테스트넷에 배포 후 테스트

```bash
# 배포
make deploy NETWORK=base_sepolia

# Template 데이터로 민팅
make mint-nft-for \
  RECIPIENT="0x1234567890123456789012345678901234567890" \
  NICKNAME="JellyJelly" \
  ROLE="Designer" \
  BIO="I'm JellyJelly, a designer who loves to create beautiful things." \
  IMAGE_URI="ipfs://bafybeiglryob2jaboep47m6ge2m6e26r6sfqqxy2uyhl2bnq2obzhbk7z4" \
  BASENAME="jellyjelly.base.eth" \
  SOCIAL_KEYS='["x","farcaster","github","website"]' \
  SOCIAL_VALUES='["https://x.com/luckyjerry","https://farcaster.xyz/luckyjerry","https://github.com/luckyjerry","https://luckyjerry.com"]'

# 결과 확인
make token-uri 1
cast call $BASE_CARD_ADDRESS "ownerOf(uint256)(address)" 1 --rpc-url $NETWORK
cast call $BASE_CARD_ADDRESS "hasMinted(address)(bool)" "0x1234567890123456789012345678901234567890" --rpc-url $NETWORK
```

### 3. Template.json으로 일괄 테스트

```bash
./mint_from_template.sh
./all_nfts.sh
```

---

## 📊 예상 결과

### Token ID 1 (JellyJelly)

```json
{
  "name": "BaseCard: #1",
  "image": "ipfs://bafybeiglryob2jaboep47m6ge2m6e26r6sfqqxy2uyhl2bnq2obzhbk7z4",
  "nickname": "JellyJelly",
  "role": "Designer",
  "bio": "I'm JellyJelly, a designer who loves to create beautiful things.",
  "basename": "jellyjelly.base.eth"
}
```

### Social Links

- `getSocial(1, "x")` → "https://x.com/luckyjerry"
- `getSocial(1, "farcaster")` → "https://farcaster.xyz/luckyjerry"
- `getSocial(1, "github")` → "https://github.com/luckyjerry"
- `getSocial(1, "website")` → "https://luckyjerry.com"

### 보상

- Recipient 잔액: 30 CARD (10 + 5×4)

---

## 🎨 코드 예시

### Template.json 데이터를 Solidity 테스트로 변환

```solidity
// Template.json
{
  "image": "ipfs://bafybeiglryob2jaboep47m6ge2m6e26r6sfqqxy2uyhl2bnq2obzhbk7z4",
  "nickname": "JellyJelly",
  "role": "Designer",
  "bio": "I'm JellyJelly, a designer who loves to create beautiful things.",
  "basename": "jellyjelly.base.eth",
  "address": "0x1234567890123456789012345678901234567890",
  "social": {
    "x": "https://x.com/luckyjerry",
    "farcaster": "https://farcaster.xyz/luckyjerry",
    "github": "https://github.com/luckyjerry",
    "website": "https://luckyjerry.com"
  }
}

// Solidity Test Code
BaseCard.CardData memory cardData = BaseCard.CardData({
    imageURI: "ipfs://bafybeiglryob2jaboep47m6ge2m6e26r6sfqqxy2uyhl2bnq2obzhbk7z4",
    nickname: "JellyJelly",
    role: "Designer",
    bio: "I'm JellyJelly, a designer who loves to create beautiful things.",
    basename: "jellyjelly.base.eth"
});

string[] memory socialKeys = new string[](4);
socialKeys[0] = "x";
socialKeys[1] = "farcaster";
socialKeys[2] = "github";
socialKeys[3] = "website";

string[] memory socialValues = new string[](4);
socialValues[0] = "https://x.com/luckyjerry";
socialValues[1] = "https://farcaster.xyz/luckyjerry";
socialValues[2] = "https://github.com/luckyjerry";
socialValues[3] = "https://luckyjerry.com";

baseCard.mintBaseCardFor(recipient, cardData, socialKeys, socialValues);
```

---

## ✨ 결론

6개의 종합적인 테스트 케이스가 추가되어 `mintBaseCardFor` 함수의:

- ✅ 정상 작동
- ✅ 권한 체크
- ✅ 에러 핸들링
- ✅ 데이터 저장
- ✅ 보상 지급

등 모든 측면이 검증됩니다!
