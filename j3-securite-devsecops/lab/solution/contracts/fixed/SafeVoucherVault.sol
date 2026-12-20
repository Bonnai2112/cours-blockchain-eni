// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import {EIP712} from "@openzeppelin/contracts/utils/cryptography/EIP712.sol";

/// @title SafeVoucherVault — version corrigée de VulnerableVoucherVault
/// @dev Signature typée EIP-712 : le domaine lie la signature à CE contrat sur
///      CETTE chaîne ; le nonce à usage unique et la date limite empêchent le rejeu.
contract SafeVoucherVault is EIP712 {
    bytes32 public constant VOUCHER_TYPEHASH =
        keccak256("Voucher(address to,uint256 amount,uint256 nonce,uint256 deadline)");

    address public immutable signer;
    mapping(uint256 => bool) public usedNonces;

    error InvalidSignature();
    error TransferFailed();
    error NonceAlreadyUsed(uint256 nonce);
    error Expired(uint256 deadline);

    event Claimed(address indexed to, uint256 amount, uint256 nonce);

    constructor(address signer_) payable EIP712("VoucherVault", "1") {
        signer = signer_;
    }

    receive() external payable {}

    function claim(
        address payable to,
        uint256 amount,
        uint256 nonce,
        uint256 deadline,
        bytes calldata signature
    ) external {
        if (block.timestamp > deadline) revert Expired(deadline);
        if (usedNonces[nonce]) revert NonceAlreadyUsed(nonce);

        bytes32 structHash = keccak256(abi.encode(VOUCHER_TYPEHASH, to, amount, nonce, deadline));
        if (ECDSA.recover(_hashTypedDataV4(structHash), signature) != signer) revert InvalidSignature();

        usedNonces[nonce] = true; // effet avant interaction
        emit Claimed(to, amount, nonce);

        // Faux positif trié : `to` est authentifié par la signature EIP-712 du signataire.
        // slither-disable-next-line arbitrary-send-eth
        (bool ok, ) = to.call{value: amount}("");
        if (!ok) revert TransferFailed();
    }
}
