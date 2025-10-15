// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract BaseCard is ERC721, Ownable {
    // --- 상태 변수 ---
    uint256 private _nextTokenId = 1;
    IERC20 public immutable cardToken;
    mapping(address => bool) public hasMinted;

    struct SocialLink {
        string socialType;
        string socialId;
    }
    mapping(address => SocialLink) public socialLinks;

    uint8 public constant CARD_DECIMALS = 18;
    uint256 public constant MINT_2_EARN_AMOUNT = 10 * (10 ** CARD_DECIMALS); // 10 CARD
    uint256 public constant LINK_2_EARN_AMOUNT = 5 * (10 ** CARD_DECIMALS); // 5 CARD

    // --- 에러 ---
    error AlreadyMinted();
    error NotNFTOwner();

    // --- 생성자 ---
    constructor(
        address _cardTokenAddress
    ) ERC721("BaseCard", "BC") Ownable(msg.sender) {
        cardToken = IERC20(_cardTokenAddress);
    }

    // --- 핵심 함수 ---
    function mintBaseCard() external {
        if (hasMinted[msg.sender]) {
            revert AlreadyMinted();
        }
        hasMinted[msg.sender] = true;

        uint256 tokenId = _nextTokenId++;

        _safeMint(msg.sender, tokenId);

        cardToken.transfer(msg.sender, MINT_2_EARN_AMOUNT);
    }

    function linkSocial(
        address _user,
        string memory _socialType,
        string memory _socialId
    ) external onlyOwner {
        if (balanceOf(_user) == 0) {
            revert NotNFTOwner();
        }

        socialLinks[_user] = SocialLink(_socialType, _socialId);
        cardToken.transfer(_user, LINK_2_EARN_AMOUNT);
    }

    function getSocialLink(
        address _user
    ) external view returns (string memory, string memory) {
        SocialLink memory link = socialLinks[_user];
        return (link.socialType, link.socialId);
    }

    // ERC721의 decimals 함수는 표준이 아니므로, CardToken의 decimals를 가져오는 뷰 함수를 만듭니다.
    // 이는 오프체인에서 토큰 양을 계산할 때 유용합니다.
    function tokenDecimals() external view returns (uint8) {
        // IERC20에는 decimals()가 선택사항이므로, 실제 ERC20 컨트랙트에서 호출해야 합니다.
        // 이 예제에서는 CardToken이 표준 ERC20을 따르므로 가능합니다.
        // 좀 더 안전하게 하려면 try-catch를 사용할 수 있습니다.
        (bool success, bytes memory data) = address(cardToken).staticcall(
            abi.encodeWithSignature("decimals()")
        );
        if (success && data.length == 32) {
            return abi.decode(data, (uint8));
        }
        return 18; // 기본값
    }
}
