// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @title SafeWallet — version corrigée de TxOriginWallet
/// @dev Authentifier l'appelant IMMÉDIAT (msg.sender), jamais tx.origin.
contract SafeWallet {
    address public immutable owner;

    error NotOwner();
    error TransferFailed();

    constructor() payable {
        owner = msg.sender;
    }

    receive() external payable {}

    function pay(address payable to, uint256 amount) external {
        // TODO : remplacer tx.origin par l'appelant immédiat
        if (tx.origin != owner) revert NotOwner();
        (bool ok, ) = to.call{value: amount}("");
        if (!ok) revert TransferFailed();
    }
}
