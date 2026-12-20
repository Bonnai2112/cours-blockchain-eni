// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
// TODO : importer SafeERC20

/// @title SafeTokenVault — version corrigée de VulnerableTokenVault
/// @dev SafeERC20 revert si l'appel échoue OU renvoie false (et gère les
///      jetons qui ne renvoient rien). Pour un `call` bas niveau : tester `ok`.
contract SafeTokenVault {
    // TODO : activer SafeERC20 pour IERC20

    IERC20 public immutable token;
    mapping(address => uint256) public deposits;

    event Deposited(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount);

    constructor(IERC20 token_) {
        token = token_;
    }

    function deposit(uint256 amount) external {
        // TODO : utiliser safeTransferFrom
        token.transferFrom(msg.sender, address(this), amount);
        deposits[msg.sender] += amount;
        emit Deposited(msg.sender, amount);
    }

    function withdraw(uint256 amount) external {
        deposits[msg.sender] -= amount;
        emit Withdrawn(msg.sender, amount);
        // TODO : utiliser safeTransfer
        token.transfer(msg.sender, amount);
    }
}
