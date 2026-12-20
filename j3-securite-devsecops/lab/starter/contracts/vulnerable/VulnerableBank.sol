// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @title VulnerableBank — OWASP SC08:2026 Reentrancy
/// @notice VOLONTAIREMENT VULNÉRABLE. Ne jamais déployer.
/// @dev Le solde est remis à zéro APRÈS l'appel externe : un contrat
///      appelant peut ré-entrer dans withdraw() depuis son receive().
contract VulnerableBank {
    mapping(address => uint256) public balances;

    error NothingToWithdraw();
    error TransferFailed();

    event Deposit(address indexed user, uint256 amount);
    event Withdrawal(address indexed user, uint256 amount);

    function deposit() external payable {
        balances[msg.sender] += msg.value;
        emit Deposit(msg.sender, msg.value);
    }

    function withdraw() external {
        uint256 amount = balances[msg.sender];
        if (amount == 0) revert NothingToWithdraw();

        // INTERACTION avant EFFECT : faille
        (bool ok, ) = msg.sender.call{value: amount}("");
        if (!ok) revert TransferFailed();

        balances[msg.sender] = 0;
        emit Withdrawal(msg.sender, amount);
    }
}
