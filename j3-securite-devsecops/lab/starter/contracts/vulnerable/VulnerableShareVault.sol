// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

/// @title VulnerableShareVault — OWASP SC07:2026 Arithmetic Errors (Rounding & Precision)
/// @notice VOLONTAIREMENT VULNÉRABLE. Ne jamais déployer.
/// @dev Coffre à parts (style ERC-4626 simplifié). Dans withdraw(), le nombre de
///      parts à BRÛLER est arrondi vers le bas : l'arrondi favorise l'utilisateur.
///      Quand 1 part vaut plus d'une unité d'actif, on retire des actifs en brûlant 0 part.
contract VulnerableShareVault {
    using SafeERC20 for IERC20;

    IERC20 public immutable asset;
    uint256 public totalShares;
    mapping(address => uint256) public sharesOf;

    error ZeroShares();

    constructor(IERC20 asset_) {
        asset = asset_;
    }

    function totalAssets() public view returns (uint256) {
        return asset.balanceOf(address(this));
    }

    function convertToAssets(uint256 shares) public view returns (uint256) {
        return totalShares == 0 ? shares : (shares * totalAssets()) / totalShares;
    }

    function deposit(uint256 assets) external returns (uint256 shares) {
        shares = totalShares == 0 ? assets : (assets * totalShares) / totalAssets(); // bas : OK
        if (shares == 0) revert ZeroShares();
        sharesOf[msg.sender] += shares;
        totalShares += shares;
        asset.safeTransferFrom(msg.sender, address(this), assets);
    }

    function withdraw(uint256 assets) external returns (uint256 shares) {
        shares = (assets * totalShares) / totalAssets(); // bas : FAILLE, devrait être vers le haut
        sharesOf[msg.sender] -= shares;
        totalShares -= shares;
        asset.safeTransfer(msg.sender, assets);
    }
}
