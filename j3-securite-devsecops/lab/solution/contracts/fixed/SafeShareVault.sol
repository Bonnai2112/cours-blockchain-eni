// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {Math} from "@openzeppelin/contracts/utils/math/Math.sol";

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
        return totalShares == 0 ? shares : Math.mulDiv(shares, totalAssets(), totalShares, Math.Rounding.Floor);
    }

    function deposit(uint256 assets) external returns (uint256 shares) {
        shares = totalShares == 0 ? assets : Math.mulDiv(assets, totalShares, totalAssets(), Math.Rounding.Floor);
        if (shares == 0) revert ZeroShares();
        sharesOf[msg.sender] += shares;
        totalShares += shares;
        asset.safeTransferFrom(msg.sender, address(this), assets);
    }

    function withdraw(uint256 assets) external returns (uint256 shares) {
        shares = Math.mulDiv(assets, totalShares, totalAssets(), Math.Rounding.Ceil);
        sharesOf[msg.sender] -= shares;
        totalShares -= shares;
        asset.safeTransfer(msg.sender, assets);
    }
}
