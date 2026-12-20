// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @title TxOriginWallet — OWASP SC01:2026 Access Control (authentification par tx.origin)
/// @notice VOLONTAIREMENT VULNÉRABLE. Ne jamais déployer.
/// @dev tx.origin = l'EOA qui a signé la transaction, même si l'appel passe par
///      un contrat intermédiaire malveillant → hameçonnage (phishing).
contract TxOriginWallet {
    address public owner;

    error NotOwner();
    error TransferFailed();

    constructor() payable {
        owner = msg.sender;
    }

    receive() external payable {}

    function pay(address payable to, uint256 amount) external {
        if (tx.origin != owner) revert NotOwner();
        (bool ok, ) = to.call{value: amount}("");
        if (!ok) revert TransferFailed();
    }
}
