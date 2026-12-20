// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
// TODO : importer Math (mulDiv avec sens d'arrondi explicite)

/// @title SafeShareVault — version corrigée de VulnerableShareVault
/// @dev Règle : l'arrondi favorise TOUJOURS le protocole.
///      - ce que l'utilisateur REÇOIT (parts au dépôt) : vers le bas ;
///      - ce que l'utilisateur PAIE (parts brûlées au retrait) : vers le haut.
///      En production : préférer l'ERC4626 d'OpenZeppelin (offset de décimales
///      contre l'attaque par « inflation » du premier dépôt).
contract SafeShareVault {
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
        // TODO : mulDiv arrondi vers le bas
        return totalShares == 0 ? shares : (shares * totalAssets()) / totalShares;
    }

    function deposit(uint256 assets) external returns (uint256 shares) {
        // TODO : parts reçues arrondies vers le bas
        shares = totalShares == 0 ? assets : (assets * totalShares) / totalAssets();
        if (shares == 0) revert ZeroShares();
        sharesOf[msg.sender] += shares;
        totalShares += shares;
        asset.safeTransferFrom(msg.sender, address(this), assets);
    }

    function withdraw(uint256 assets) external returns (uint256 shares) {
        // TODO : parts brûlées arrondies vers le HAUT
        shares = (assets * totalShares) / totalAssets();
        sharesOf[msg.sender] -= shares;
        totalShares -= shares;
        asset.safeTransfer(msg.sender, assets);
    }
}
