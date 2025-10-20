// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {BaseCard} from "../src/BaseCard.sol";
import {CardToken} from "../src/CardToken.sol";
import {Strings} from "@openzeppelin/contracts/utils/Strings.sol";
import {Base64} from "@openzeppelin/contracts/utils/Base64.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";

contract BaseCardTest is Test {
    using Strings for uint256;

    BaseCard public baseCard;
    CardToken public cardToken;
    address public owner;
    address public user = makeAddr("user");
    address public anotherUser = makeAddr("anotherUser");

    uint256 public MINT_2_EARN_AMOUNT;
    uint256 public LINK_2_EARN_AMOUNT;

    function setUp() public {
        owner = address(this);
        cardToken = new CardToken(owner);
        baseCard = new BaseCard(address(cardToken));

        MINT_2_EARN_AMOUNT = baseCard.MINT_2_EARN_AMOUNT();
        LINK_2_EARN_AMOUNT = baseCard.LINK_2_EARN_AMOUNT();

        uint8 decimals = baseCard.CARD_DECIMALS();
        cardToken.transfer(address(baseCard), 1_000_000 * (10 ** decimals));
    }

    function _createDummyCardData()
        internal
        pure
        returns (BaseCard.CardData memory)
    {
        return
            BaseCard.CardData({
                nickname: "jeongseup",
                bio: "I am a Jeongseup",
                imageURI: "https://example.com/image.png",
                basename: "jeongseup.base.eth"
            });
    }

    // =============================================================
    //                         관리자 기능 테스트
    // =============================================================

    /// @notice [NEW] Tests that the owner can set an allowed social key.
    function test_Admin_SetAllowedSocialKey_Success() public {
        string memory newKey = "new_social_key";
        assertFalse(baseCard.isAllowedSocialKey(newKey));

        vm.prank(owner);
        baseCard.setAllowedSocialKey(newKey, true);

        assertTrue(baseCard.isAllowedSocialKey(newKey));
    }

    /// @notice [NEW] Tests that a non-owner cannot set an allowed social key.
    function test_RevertWhen_SetAllowedSocialKey_From_NonOwner() public {
        vm.prank(user);

        // ✅ 수정된 코드: OwnableUnauthorizedAccount 커스텀 에러와
        // 호출자 주소(user)를 함께 확인합니다.
        vm.expectRevert(
            abi.encodeWithSelector(
                Ownable.OwnableUnauthorizedAccount.selector,
                user
            )
        );
        baseCard.setAllowedSocialKey("new_key", true);
    }

    // =============================================================
    //                           민팅 테스트
    // =============================================================

    /// @notice [EN] Tests that `tokenURI` reverts for a non-existent token with the correct error data.
    /// @notice [KR] 존재하지 않는 토큰에 대해 `tokenURI` 호출 시 정확한 에러 데이터와 함께 실패하는지 테스트합니다.
    function test_tokenURI_RevertWhen_InvalidTokenId() public {
        uint256 invalidTokenId = 1;

        // ✅ 해결 방법: abi.encodeWithSelector를 사용하여
        // 에러 시그니처(selector)와 예상되는 인자(invalidTokenId)를 함께 전달합니다.
        vm.expectRevert(
            abi.encodeWithSelector(
                BaseCard.InvalidTokenId.selector,
                invalidTokenId
            )
        );

        baseCard.tokenURI(invalidTokenId);
    }

    /// @notice [EN] Tests that a user who has already minted a `BaseCard` cannot mint another one.
    /// @notice [KR] 이미 `BaseCard`를 민팅한 유저는 다시 민팅할 수 없는지 테스트합니다.
    function test_RevertWhen_AlreadyMinted() public {
        vm.prank(user);
        baseCard.mintBaseCard(_createDummyCardData());

        vm.expectRevert(BaseCard.AlreadyMinted.selector);
        vm.prank(user);
        baseCard.mintBaseCard(_createDummyCardData());
    }

    /// @notice [EN] Tests the successful minting of a `BaseCard`.
    /// @notice [KR] `BaseCard`의 성공적인 민팅을 테스트합니다.
    function test_Mint_BaseCard_Success_And_ProfileDataVerification() public {
        assertEq(baseCard.balanceOf(user), 0);
        assertEq(cardToken.balanceOf(user), 0);

        BaseCard.CardData memory initialCardData = _createDummyCardData();

        vm.prank(user);
        baseCard.mintBaseCard(initialCardData);

        uint256 tokenId = 1;
        assertEq(baseCard.ownerOf(tokenId), user);
        assertEq(cardToken.balanceOf(user), MINT_2_EARN_AMOUNT);
    }

    /// @notice [EN] Tests that `linkSocial` reverts if called by a non-owner of the NFT.
    /// @notice [KR] NFT 소유자가 아닌 다른 사람이 `linkSocial` 호출 시 실패하는지 테스트합니다.
    function test_RevertWhen_LinkSocial_From_NonNFTOwner() public {
        vm.prank(user);
        baseCard.mintBaseCard(_createDummyCardData());

        vm.prank(owner); // 'owner' is not the owner of token 1
        vm.expectRevert(BaseCard.NotNFTOwner.selector);
        baseCard.linkSocial(1, "x", "test_x_handle");
    }

    /// @notice [EN] Tests that `linkSocial` reverts if the social key is not allowed.
    /// @notice [KR] 허용되지 않은 소셜 키로 `linkSocial` 호출 시 실패하는지 테스트합니다.
    function test_RevertWhen_LinkSocial_With_NotAllowedSocialKey() public {
        vm.prank(user);
        baseCard.mintBaseCard(_createDummyCardData());

        vm.prank(user);
        vm.expectRevert(BaseCard.NotAllowedSocialKey.selector);
        baseCard.linkSocial(1, "not_allowed_key", "some_value");
    }

    /// @notice [EN] Tests the successful linking of a social account.
    /// @notice [KR] 소셜 계정 연동 성공을 테스트합니다.
    function test_LinkSocial_Success() public {
        vm.prank(user);
        baseCard.mintBaseCard(_createDummyCardData());

        uint256 initialBalance = cardToken.balanceOf(user);

        vm.prank(user);
        baseCard.linkSocial(1, "x", "test_x_handle");

        assertEq(
            cardToken.balanceOf(user),
            initialBalance + LINK_2_EARN_AMOUNT
        );

        string memory socialValue = baseCard.getSocial(1, "x");
        assertEq(socialValue, "test_x_handle");
    }

    /// @notice [EN] Tests that the `SocialLinked` event is emitted correctly.
    /// @notice [KR] 소셜 계정 연동 시 `SocialLinked` 이벤트가 올바르게 발생하는지 테스트합니다.
    function test_Event_SocialLinked() public {
        vm.prank(user);
        baseCard.mintBaseCard(_createDummyCardData());

        string memory key = "x";
        string memory value = "test_x_handle";

        vm.expectEmit(true, true, false, true);
        emit BaseCard.SocialLinked(1, key, value);

        vm.prank(user);
        baseCard.linkSocial(1, key, value);
    }

    /// @notice [EN] Tests the successful retrieval of `tokenURI`.
    /// @notice [KR] `tokenURI`를 성공적으로 조회하는지 테스트합니다.
    function test_tokenURI_Success() public {
        vm.prank(user);
        BaseCard.CardData memory cardData = _createDummyCardData();
        baseCard.mintBaseCard(cardData);

        uint256 tokenId = 1;
        string memory expectedJson = string(
            abi.encodePacked(
                '{"name": "',
                cardData.nickname,
                " #",
                tokenId.toString(),
                '",',
                '"description": "',
                cardData.bio,
                '",',
                '"image": "',
                cardData.imageURI,
                '",',
                '"attributes": [',
                '{"trait_type": "Basename", "value": "',
                cardData.basename,
                '"}'
                "]}"
            )
        );

        string memory expectedTokenURI = string(
            abi.encodePacked(
                "data:application/json;base64,",
                Base64.encode(bytes(expectedJson))
            )
        );

        console.log(baseCard.tokenURI(tokenId));
        assertEq(baseCard.tokenURI(tokenId), expectedTokenURI);
    }

    /// @notice [EN] Tests that the contract deployment reverts if the card token address is address(0).
    /// @notice [KR] 카드 토큰 주소가 0번 주소일 경우 컨트랙트 배포가 실패하는지 테스트합니다.
    function test_RevertWhen_DeployWithZeroAddress() public {
        vm.expectRevert(BaseCard.InvalidCardTokenAddress.selector);
        new BaseCard(address(0));
    }
}
