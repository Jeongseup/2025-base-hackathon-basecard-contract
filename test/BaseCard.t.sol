// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {BaseCard} from "../src/BaseCard.sol";
import {CardToken} from "../src/CardToken.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract BaseCardTest is Test {
    BaseCard public baseCard;
    CardToken public cardToken;
    address public owner;
    address public user = makeAddr("user");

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

    /// @notice TDD Level: Green
    /// @notice [EN] Tests that a user who has already minted a `BaseCard` cannot mint another one. Expects an `AlreadyMinted` error.
    /// @notice [KR] 이미 `BaseCard`를 민팅한 유저는 다시 민팅할 수 없는지 테스트합니다. `AlreadyMinted` 에러 발생을 기대합니다.
    function test_RevertWhen_AlreadyMinted() public {
        vm.prank(user);
        baseCard.mintBaseCard();

        vm.expectRevert(BaseCard.AlreadyMinted.selector);
        vm.prank(user);
        baseCard.mintBaseCard();
    }

    /// @notice TDD Level: Green
    /// @notice [EN] Tests the successful minting of a `BaseCard`. It verifies that the user becomes the owner of the new NFT (tokenId 1) and receives the `MINT_2_EARN_AMOUNT` of `CARD` tokens.
    /// @notice [KR] `BaseCard`의 성공적인 민팅을 테스트합니다. 유저가 새로운 NFT(tokenId 1)의 소유자가 되고 `MINT_2_EARN_AMOUNT` 만큼의 `CARD` 토큰을 받았는지 확인합니다.
    function test_Mint_BaseCard_Success() public {
        assertEq(baseCard.balanceOf(user), 0);
        assertEq(cardToken.balanceOf(user), 0);

        vm.prank(user);
        baseCard.mintBaseCard();

        assertEq(baseCard.ownerOf(1), user);
        assertEq(cardToken.balanceOf(user), MINT_2_EARN_AMOUNT);
    }

    /// @notice TDD Level: Green
    /// @notice [EN] Tests that the `linkSocial` function can only be called by the contract owner. Expects an `OwnableUnauthorizedAccount` error when a non-owner account tries to call it.
    /// @notice [KR] `linkSocial` 함수가 컨트랙트 소유자만 호출할 수 있는지 테스트합니다. 소유자가 아닌 계정이 호출했을 때 `OwnableUnauthorizedAccount` 에러 발생을 기대합니다.
    function test_RevertWhen_LinkSocial_From_NonOwner() public {
        vm.prank(user); // 'user'는 소유자가 아님
        vm.expectRevert(
            abi.encodeWithSelector(
                Ownable.OwnableUnauthorizedAccount.selector,
                user
            )
        );
        baseCard.linkSocial(user, "X", "some_user_id");
    }

    /// @notice TDD Level: Green
    /// @notice [EN] Tests that a social link cannot be added for a user who does not own a `BaseCard` NFT. Expects a `NotNFTOwner` error.
    /// @notice [KR] `BaseCard` NFT를 소유하지 않은 유저에게 소셜 링크를 추가할 수 없는지 테스트합니다. `NotNFTOwner` 에러 발생을 기대합니다.
    function test_RevertWhen_LinkSocial_To_NonNFTHolder() public {
        // user는 아직 NFT가 없습니다.
        // 소유자가 연결을 시도하더라도 실패해야 합니다.
        vm.prank(owner);
        vm.expectRevert(BaseCard.NotNFTOwner.selector);
        baseCard.linkSocial(user, "X", "test_twitter_handle");
    }

    /// @notice TDD Level: Green
    /// @notice [EN] Tests the successful linking of a social account. It verifies that the user's `CARD` token balance increases by `LINK_2_EARN_AMOUNT` and that the social link information is correctly stored.
    /// @notice [KR] 소셜 계정 연동 성공을 테스트합니다. 유저의 `CARD` 토큰 잔액이 `LINK_2_EARN_AMOUNT` 만큼 증가하고, 소셜 링크 정보가 올바르게 저장되었는지 확인합니다.
    function test_LinkSocial_Success() public {
        vm.prank(user);
        baseCard.mintBaseCard();

        uint256 initialBalance = cardToken.balanceOf(user);

        vm.prank(owner); // 소유자가 실행
        baseCard.linkSocial(user, "X", "test_twitter_handle");

        assertEq(
            cardToken.balanceOf(user),
            initialBalance + LINK_2_EARN_AMOUNT
        );

        (string memory socialType, string memory socialId) = baseCard
            .getSocialLink(user);
        assertEq(socialType, "X");
        assertEq(socialId, "test_twitter_handle");
    }

    /// @notice TDD Level: Green
    /// @notice [EN] Tests that the `SocialLinked` event is emitted correctly when a social account is linked.
    /// @notice [KR] 소셜 계정 연동 시 `SocialLinked` 이벤트가 올바르게 발생하는지 테스트합니다.
    function test_Event_SocialLinked() public {
        vm.prank(user);
        baseCard.mintBaseCard();

        string memory socialType = "X";
        string memory socialId = "test_twitter_handle";

        vm.expectEmit(true, false, false, true);
        emit BaseCard.SocialLinked(user, socialType, socialId);

        vm.prank(owner);
        baseCard.linkSocial(user, socialType, socialId);
    }

    /// @notice TDD Level: Red
    /// @notice [EN] Tests that the contract deployment reverts if the card token address is address(0).
    /// @notice [KR] 카드 토큰 주소가 0번 주소일 경우 컨트랙트 배포가 실패하는지 테스트합니다.
    function test_RevertWhen_DeployWithZeroAddress() public {
        vm.expectRevert(BaseCard.InvalidCardTokenAddress.selector);
        new BaseCard(address(0));
    }
}
