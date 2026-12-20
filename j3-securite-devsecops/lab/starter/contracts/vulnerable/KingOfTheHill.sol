// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @title KingOfTheHill — déni de service par remboursement « push » (SC02/SC06:2026)
/// @notice VOLONTAIREMENT VULNÉRABLE. Bonus « pour aller plus loin ».
/// @dev Le remboursement de l'ancien roi est obligatoire pour devenir roi : un roi
///      dont le receive() revert bloque définitivement le jeu.
contract KingOfTheHill {
    address public king;
    uint256 public bid;

    error BidTooLow();
    error RefundFailed();

    function claimThrone() external payable {
        if (msg.value <= bid) revert BidTooLow();
        address previousKing = king;
        uint256 previousBid = bid;
        king = msg.sender;
        bid = msg.value;
        if (previousKing != address(0)) {
            (bool ok, ) = previousKing.call{value: previousBid}("");
            if (!ok) revert RefundFailed();
        }
    }
}
