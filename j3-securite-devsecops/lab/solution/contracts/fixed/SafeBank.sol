// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/// @title SafeBank — version corrigée de VulnerableBank
/// @dev Deux défenses complémentaires : Checks-Effects-Interactions
///      ET verrou nonReentrant (défense en profondeur).
contract SafeBank is ReentrancyGuard {
    mapping(address => uint256) public balances;

    error NothingToWithdraw();
    error TransferFailed();

    event Deposit(address indexed user, uint256 amount);
    event Withdrawal(address indexed user, uint256 amount);

    function deposit() external payable {
        balances[msg.sender] += msg.value;
        emit Deposit(msg.sender, msg.value);
    }

    function withdraw() external nonReentrant {
        uint256 amount = balances[msg.sender]; // CHECKS
        if (amount == 0) revert NothingToWithdraw();

        balances[msg.sender] = 0; // EFFECTS
        emit Withdrawal(msg.sender, amount);

        (bool ok, ) = msg.sender.call{value: amount}(""); // INTERACTIONS
        if (!ok) revert TransferFailed();
    }
}
