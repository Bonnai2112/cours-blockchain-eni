// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import {MessageHashUtils} from "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

/// @title VulnerableVoucherVault — rejeu de signature (SC01/SC02:2026, logique d'autorisation)
/// @notice VOLONTAIREMENT VULNÉRABLE. Ne jamais déployer.
/// @dev Le signataire autorise hors chaîne « payer `amount` à `to` ». Le message signé
///      ne contient ni nonce, ni chainId, ni adresse du contrat : la même signature
///      peut être rejouée indéfiniment, et sur un autre déploiement.
contract VulnerableVoucherVault {
    address public immutable signer;

    error InvalidSignature();
    error TransferFailed();

    event Claimed(address indexed to, uint256 amount);

    constructor(address signer_) payable {
        signer = signer_;
    }

    receive() external payable {}

    function claim(address payable to, uint256 amount, bytes calldata signature) external {
        bytes32 digest = MessageHashUtils.toEthSignedMessageHash(keccak256(abi.encodePacked(to, amount)));
        if (ECDSA.recover(digest, signature) != signer) revert InvalidSignature();
        (bool ok, ) = to.call{value: amount}("");
        if (!ok) revert TransferFailed();
        emit Claimed(to, amount);
    }
}
