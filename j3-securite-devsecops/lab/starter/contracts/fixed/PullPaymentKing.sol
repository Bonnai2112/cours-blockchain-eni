// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @title PullPaymentKing — version corrigée de KingOfTheHill (pull over push)
/// @dev L'ancien roi est crédité ; il retire lui-même ses fonds. Un destinataire
///      hostile ne peut plus bloquer les autres.
contract PullPaymentKing {
    address public king;
    uint256 public bid;
    mapping(address => uint256) public pendingWithdrawals;

    error BidTooLow();
    error NothingToWithdraw();
    error TransferFailed();

    function claimThrone() external payable {
        if (msg.value <= bid) revert BidTooLow();
        if (king != address(0)) pendingWithdrawals[king] += bid;
        king = msg.sender;
        bid = msg.value;
    }

    function withdraw() external {
        uint256 amount = pendingWithdrawals[msg.sender];
        if (amount == 0) revert NothingToWithdraw();
        pendingWithdrawals[msg.sender] = 0;
        (bool ok, ) = msg.sender.call{value: amount}("");
        if (!ok) revert TransferFailed();
    }
}
