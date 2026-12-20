// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
// TODO : importer EIP712 (domaine = nom, version, chainId, adresse du contrat)
import {MessageHashUtils} from "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

/// @title SafeVoucherVault — version corrigée de VulnerableVoucherVault
/// @dev Signature typée EIP-712 : le domaine lie la signature à CE contrat sur
///      CETTE chaîne ; le nonce à usage unique et la date limite empêchent le rejeu.
// TODO : hériter d'EIP712("VoucherVault", "1")
contract SafeVoucherVault {

    address public immutable signer;
    // TODO : mémoriser les nonces consommés

    error InvalidSignature();
    error TransferFailed();
    error NonceAlreadyUsed(uint256 nonce);
    error Expired(uint256 deadline);

    event Claimed(address indexed to, uint256 amount, uint256 nonce);

    // TODO : constructeur EIP712
    constructor(address signer_) payable {
        signer = signer_;
    }

    receive() external payable {}

    // TODO : vérifier deadline + nonce, hacher selon EIP-712, marquer le nonce AVANT le transfert
    function claim(
        address payable to,
        uint256 amount,
        uint256 nonce,
        uint256 deadline,
        bytes calldata signature
    ) external {
        nonce; deadline; // TODO : à utiliser
        bytes32 digest = MessageHashUtils.toEthSignedMessageHash(keccak256(abi.encodePacked(to, amount)));
        if (ECDSA.recover(digest, signature) != signer) revert InvalidSignature();
        (bool ok, ) = to.call{value: amount}("");
        if (!ok) revert TransferFailed();
        emit Claimed(to, amount, nonce);
    }
}
