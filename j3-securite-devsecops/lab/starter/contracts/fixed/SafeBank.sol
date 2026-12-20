// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

// TODO : importer ReentrancyGuard d'OpenZeppelin

/// @title SafeBank — version corrigée de VulnerableBank
/// @dev Deux défenses complémentaires : Checks-Effects-Interactions
///      ET verrou nonReentrant (défense en profondeur).
// TODO : hériter de ReentrancyGuard
contract SafeBank {
    mapping(address => uint256) public balances;

    error NothingToWithdraw();
    error TransferFailed();

    event Deposit(address indexed user, uint256 amount);
    event Withdrawal(address indexed user, uint256 amount);

    function deposit() external payable {
        balances[msg.sender] += msg.value;
        emit Deposit(msg.sender, msg.value);
    }

    // TODO : appliquer CEI (mettre le solde à zéro AVANT l'appel) + nonReentrant
    function withdraw() external {
        uint256 amount = balances[msg.sender];
        if (amount == 0) revert NothingToWithdraw();

        (bool ok, ) = msg.sender.call{value: amount}("");
        if (!ok) revert TransferFailed();

        balances[msg.sender] = 0;
        emit Withdrawal(msg.sender, amount);
    }
}
