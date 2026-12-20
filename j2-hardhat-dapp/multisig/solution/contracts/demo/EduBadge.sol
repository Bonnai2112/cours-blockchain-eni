// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @notice Démo J2 : badge ERC-721 émis uniquement par le propriétaire
///         (Ownable, OZ v5 : le propriétaire initial est passé au constructeur).
contract EduBadge is ERC721, Ownable {
    uint256 private _nextTokenId;
    string private _baseTokenURI;

    constructor(address initialOwner, string memory baseURI)
        ERC721("EduBadge", "EDUB")
        Ownable(initialOwner)
    {
        _baseTokenURI = baseURI; // ex. "ipfs://<CID>/"
    }

    function award(address student) external onlyOwner returns (uint256 tokenId) {
        tokenId = _nextTokenId++;
        _safeMint(student, tokenId);
    }

    function _baseURI() internal view override returns (string memory) {
        return _baseTokenURI;
    }
}
