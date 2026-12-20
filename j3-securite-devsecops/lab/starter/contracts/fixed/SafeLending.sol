// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
// TODO : utiliser un flux de prix externe (IPriceFeed) au lieu du prix spot de l'AMM
interface ISpotPriceSource {
    function getSpotPrice() external view returns (uint256);
}

/// @title SafeLending — version corrigée de VulnerableLending
/// @dev Prix issu d'un oracle agrégé hors chaîne (type Chainlink) avec contrôles
///      de fraîcheur et de cohérence. Alternatives : TWAP sur longue fenêtre,
///      plusieurs sources + bornes, coupe-circuit.
contract SafeLending {
    using SafeERC20 for IERC20;

    uint256 public constant LTV_BPS = 5_000;
    // TODO : constante de fraîcheur maximale

    IERC20 public immutable collateralToken;
    IERC20 public immutable debtToken;
    // TODO : remplacer la source de prix
    ISpotPriceSource public immutable amm;

    mapping(address => uint256) public collateralOf;
    mapping(address => uint256) public debtOf;

    error ExceedsBorrowLimit(uint256 requested, uint256 available);
    error StalePrice(uint256 updatedAt);
    error InvalidPrice(int256 answer);

    // TODO : adapter le constructeur
    constructor(IERC20 collateral_, IERC20 debt_, ISpotPriceSource amm_) {
        collateralToken = collateral_;
        debtToken = debt_;
        amm = amm_;
    }

    function depositCollateral(uint256 amount) external {
        collateralOf[msg.sender] += amount;
        collateralToken.safeTransferFrom(msg.sender, address(this), amount);
    }

    // TODO : lire latestRoundData(), vérifier answer > 0 et la fraîcheur, normaliser en 18 décimales
    function price() public view returns (uint256) {
        return amm.getSpotPrice();
    }

    function collateralValue(address user) public view returns (uint256) {
        return (collateralOf[user] * price()) / 1e18;
    }

    function maxBorrow(address user) public view returns (uint256) {
        uint256 limit = (collateralValue(user) * LTV_BPS) / 10_000;
        return limit > debtOf[user] ? limit - debtOf[user] : 0;
    }

    function borrow(uint256 amount) external {
        uint256 available = maxBorrow(msg.sender);
        if (amount > available) revert ExceedsBorrowLimit(amount, available);
        debtOf[msg.sender] += amount;
        debtToken.safeTransfer(msg.sender, amount);
    }
}
