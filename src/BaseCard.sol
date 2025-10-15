// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title BaseCard
 * @author @jeongseup
 * @notice [EN] This contract manages the minting of 'BaseCard' NFTs.
 *         Users can mint one card to receive CARD tokens (Mint-to-Earn)
 *         and can link their social media accounts to earn more tokens (Link-to-Earn).
 * @notice [KR] 'BaseCard' NFT 민팅을 관리하는 컨트랙트입니다.
 *         유저는 카드를 민팅하여 CARD 토큰을 받을 수 있으며(Mint-to-Earn),
 *         소셜 미디어 계정을 연결하여 추가 토큰을 획득할 수 있습니다(Link-to-Earn).
 */
contract BaseCard is ERC721, Ownable {
    // =============================================================
    //                           상태 변수
    // =============================================================

    uint256 private _nextTokenId = 1;

    /// @notice [EN] The address of the CARD token contract used for rewards.
    /// @notice [KR] 보상에 사용되는 CARD 토큰 컨트랙트 주소입니다.
    IERC20 public immutable cardToken;

    /// @notice [EN] A mapping to track if a user has already minted a BaseCard. Each address can only mint once.
    /// @notice [KR] 유저가 이미 BaseCard를 민팅했는지 추적하는 매핑입니다. 각 주소는 한 번만 민팅할 수 있습니다.
    mapping(address => bool) public hasMinted;

    /// @notice [EN] Represents a user's social media link.
    /// @notice [KR] 유저의 소셜 미디어 링크 정보를 나타냅니다.
    struct SocialLink {
        string socialType; // e.g., "X", "Instagram"
        string socialId; // e.g., "@username"
    }

    /// @notice [EN] A mapping from a user's address to their social link information.
    /// @notice [KR] 유저 주소와 소셜 링크 정보를 매핑합니다.
    mapping(address => SocialLink) public socialLinks;

    // =============================================================
    //                            상수
    // =============================================================

    /// @notice [EN] The number of decimals for the CARD token, used for amount calculations.
    /// @notice [KR] CARD 토큰의 소수점 자릿수. 토큰 양 계산에 사용됩니다.
    uint8 public constant CARD_DECIMALS = 18;

    /// @notice [EN] The amount of CARD tokens a user earns upon minting a BaseCard (10 CARD).
    /// @notice [KR] 유저가 BaseCard를 민팅할 때 얻는 CARD 토큰의 양입니다 (10 CARD).
    uint256 public constant MINT_2_EARN_AMOUNT = 10 * (10 ** CARD_DECIMALS);

    /// @notice [EN] The amount of CARD tokens a user earns for linking their social account (5 CARD).
    /// @notice [KR] 유저가 소셜 계정을 연결할 때 얻는 CARD 토큰의 양입니다 (5 CARD).
    uint256 public constant LINK_2_EARN_AMOUNT = 5 * (10 ** CARD_DECIMALS);

    // =============================================================
    //                             이벤트
    // =============================================================

    /// @notice [EN] Emitted when a user's social account is successfully linked.
    /// @notice [KR] 유저의 소셜 계정이 성공적으로 연결되었을 때 발생하는 이벤트입니다.
    /// @param user The address of the user.
    /// @param socialType The type of the social media (e.g., "X").
    /// @param socialId The user's ID on that social media.
    event SocialLinked(
        address indexed user,
        string socialType,
        string socialId
    );

    // =============================================================
    //                             에러
    // =============================================================

    /// @notice [EN] Thrown when a user who has already minted a card tries to mint again.
    /// @notice [KR] 이미 카드를 민팅한 유저가 다시 민팅을 시도할 때 발생하는 에러입니다.
    error AlreadyMinted();

    /// @notice [EN] Thrown when an action is attempted for a user who does not own a BaseCard NFT.
    /// @notice [KR] BaseCard NFT를 소유하지 않은 유저에 대해 작업을 시도할 때 발생하는 에러입니다.
    error NotNFTOwner();

    /// @notice [EN] Thrown when attempting to deploy the contract with a zero address for the token.
    /// @notice [KR] 토큰 주소로 0번 주소를 사용하여 컨트랙트 배포를 시도할 때 발생하는 에러입니다.
    error InvalidCardTokenAddress();

    // =============================================================
    //                           생성자
    // =============================================================

    /// @notice [EN] Initializes the contract, setting the CARD token address.
    /// @notice [KR] 컨트랙트를 초기화하고 CARD 토큰 주소를 설정합니다.
    /// @param _cardTokenAddress The address of the ERC20 CARD token.
    constructor(
        address _cardTokenAddress
    ) ERC721("BaseCard", "BC") Ownable(msg.sender) {
        if (_cardTokenAddress == address(0)) {
            revert InvalidCardTokenAddress();
        }
        cardToken = IERC20(_cardTokenAddress);
    }

    // =============================================================
    //                          핵심 로직
    // =============================================================

    /// @notice [EN] Mints a new BaseCard NFT for the caller. The caller receives a `MINT_2_EARN_AMOUNT` of CARD tokens. Reverts if the user has already minted a card.
    /// @notice [KR] 호출자를 위해 새로운 BaseCard NFT를 민팅합니다. 호출자는 `MINT_2_EARN_AMOUNT` 만큼의 CARD 토큰을 받습니다. 유저가 이미 민팅했다면 실행이 취소됩니다.
    function mintBaseCard() external {
        if (hasMinted[msg.sender]) {
            revert AlreadyMinted();
        }
        hasMinted[msg.sender] = true;

        uint256 tokenId = _nextTokenId++;
        _safeMint(msg.sender, tokenId);

        // Mint-to-Earn: Reward the user with CARD tokens.
        cardToken.transfer(msg.sender, MINT_2_EARN_AMOUNT);
    }

    /// @notice [EN] Links a social media account to a user's address. Can only be called by the owner. The user receives a `LINK_2_EARN_AMOUNT` of CARD tokens.
    /// @notice [KR] 유저 주소에 소셜 미디어 계정을 연결합니다. 컨트랙트 소유자만 호출할 수 있습니다. 유저는 `LINK_2_EARN_AMOUNT` 만큼의 CARD 토큰을 받습니다.
    /// @param _user The address of the user to link.
    /// @param _socialType The type of social media (e.g., "X").
    /// @param _socialId The user's ID on that platform.
    function linkSocial(
        address _user,
        string memory _socialType,
        string memory _socialId
    ) external onlyOwner {
        if (balanceOf(_user) == 0) {
            revert NotNFTOwner();
        }

        socialLinks[_user] = SocialLink(_socialType, _socialId);

        // Link-to-Earn: Reward the user with CARD tokens.
        cardToken.transfer(_user, LINK_2_EARN_AMOUNT);

        emit SocialLinked(_user, _socialType, _socialId);
    }

    // =============================================================
    //                           조회 함수
    // =============================================================

    /// @notice [EN] Retrieves the social link information for a given user.
    /// @notice [KR] 특정 유저의 소셜 링크 정보를 조회합니다.
    /// @param _user The address of the user.
    /// @return socialType The type of social media.
    /// @return socialId The user's ID on that platform.
    function getSocialLink(
        address _user
    ) external view returns (string memory socialType, string memory socialId) {
        SocialLink memory link = socialLinks[_user];
        return (link.socialType, link.socialId);
    }

    /// @notice [EN] Returns the decimals of the associated CARD token. This is useful for off-chain calculations.
    /// @notice [KR] 연동된 CARD 토큰의 소수점 자릿수를 반환합니다. 오프체인 계산에 유용합니다.
    /// @dev [EN] Since `decimals()` is optional in the ERC20 standard, this function uses a low-level staticcall to safely query it. It returns a default of 18 if the call fails or the token contract doesn't have this function.
    /// @dev [KR] ERC20 표준에서 `decimals()`는 선택사항이므로, 이 함수는 low-level staticcall을 사용하여 안전하게 조회합니다. 호출에 실패하거나 토큰 컨트랙트에 해당 함수가 없으면 기본값 18을 반환합니다.
    /// @return The number of decimals for the token.
    function tokenDecimals() external view returns (uint8) {
        (bool success, bytes memory data) = address(cardToken).staticcall(
            abi.encodeWithSignature("decimals()")
        );
        if (success && data.length == 32) {
            return abi.decode(data, (uint8));
        }
        return CARD_DECIMALS; // Fallback to the constant value
    }
}
