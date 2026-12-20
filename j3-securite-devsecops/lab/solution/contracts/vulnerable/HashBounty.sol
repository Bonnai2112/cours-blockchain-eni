// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @title HashBounty — front-running / MEV (SC02:2026 Business Logic)
/// @notice VOLONTAIREMENT VULNÉRABLE. Démo formateur.
/// @dev La réponse circule EN CLAIR dans la mempool : n'importe qui peut la
///      recopier avec des frais plus élevés et être inclus avant la victime.
contract HashBounty {
    bytes32 public immutable answerHash;
    address public winner;

    error AlreadySolved();
    error WrongAnswer();
    error TransferFailed();

    constructor(bytes32 answerHash_) payable {
        answerHash = answerHash_;
    }

    function solve(string calldata answer) external {
        if (winner != address(0)) revert AlreadySolved();
        if (keccak256(bytes(answer)) != answerHash) revert WrongAnswer();
        winner = msg.sender;
        (bool ok, ) = msg.sender.call{value: address(this).balance}("");
        if (!ok) revert TransferFailed();
    }
}
