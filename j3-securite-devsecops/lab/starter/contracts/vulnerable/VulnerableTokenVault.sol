// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/// @title VulnerableTokenVault — OWASP SC06:2026 Unchecked External Calls
/// @notice VOLONTAIREMENT VULNÉRABLE. Ne jamais déployer.
/// @dev La valeur de retour de transferFrom/transfer est ignorée : avec un jeton
///      qui renvoie `false` au lieu de revert, un dépôt « raté » est quand même crédité.
contract VulnerableTokenVault {
    IERC20 public immutable token;
    mapping(address => uint256) public deposits;

    event Deposited(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount);

    constructor(IERC20 token_) {
        token = token_;
    }

    function deposit(uint256 amount) external {
        token.transferFrom(msg.sender, address(this), amount); // retour ignoré
        deposits[msg.sender] += amount;
        emit Deposited(msg.sender, amount);
    }

    function withdraw(uint256 amount) external {
        deposits[msg.sender] -= amount;
        token.transfer(msg.sender, amount); // retour ignoré
        emit Withdrawn(msg.sender, amount);
    }
}
