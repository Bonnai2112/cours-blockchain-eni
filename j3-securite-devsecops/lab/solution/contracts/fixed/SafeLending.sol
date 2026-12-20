// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {IPriceFeed} from "../mocks/MockPriceFeed.sol";

/// @title SafeLending — version corrigée de VulnerableLending
/// @dev Prix issu d'un oracle agrégé hors chaîne (type Chainlink) avec contrôles
///      de fraîcheur et de cohérence. Alternatives : TWAP sur longue fenêtre,
///      plusieurs sources + bornes, coupe-circuit.
contract SafeLending {
    using SafeERC20 for IERC20;

    uint256 public constant LTV_BPS = 5_000;
    uint256 public constant MAX_PRICE_AGE = 1 hours;

    IERC20 public immutable collateralToken;
    IERC20 public immutable debtToken;
    IPriceFeed public immutable priceFeed;

    mapping(address => uint256) public collateralOf;
    mapping(address => uint256) public debtOf;

    error ExceedsBorrowLimit(uint256 requested, uint256 available);
    error StalePrice(uint256 updatedAt);
    error InvalidPrice(int256 answer);

    constructor(IERC20 collateral_, IERC20 debt_, IPriceFeed priceFeed_) {
        collateralToken = collateral_;
        debtToken = debt_;
        priceFeed = priceFeed_;
    }

    function depositCollateral(uint256 amount) external {
        collateralOf[msg.sender] += amount;
        collateralToken.safeTransferFrom(msg.sender, address(this), amount);
    }

    /// @return price prix de TKN en USD, 18 décimales
    function price() public view returns (uint256) {
        (, int256 answer, , uint256 updatedAt, ) = priceFeed.latestRoundData();
        if (answer <= 0) revert InvalidPrice(answer);
        if (block.timestamp - updatedAt > MAX_PRICE_AGE) revert StalePrice(updatedAt);
        return uint256(answer) * 10 ** (18 - priceFeed.decimals());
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
