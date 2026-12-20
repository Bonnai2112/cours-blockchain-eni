// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

interface ISpotPriceSource {
    function getSpotPrice() external view returns (uint256);
}

/// @title VulnerableLending — OWASP SC03:2026 Price Oracle Manipulation
/// @notice VOLONTAIREMENT VULNÉRABLE. Ne jamais déployer.
/// @dev Le collatéral (TKN) est valorisé au PRIX SPOT d'un pool AMM :
///      un gros swap juste avant `borrow` gonfle ce prix dans la même transaction.
contract VulnerableLending {
    using SafeERC20 for IERC20;

    uint256 public constant LTV_BPS = 5_000; // on prête 50 % de la valeur du collatéral

    IERC20 public immutable collateralToken; // TKN
    IERC20 public immutable debtToken; // USD
    ISpotPriceSource public immutable amm;

    mapping(address => uint256) public collateralOf;
    mapping(address => uint256) public debtOf;

    error ExceedsBorrowLimit(uint256 requested, uint256 available);

    constructor(IERC20 collateral_, IERC20 debt_, ISpotPriceSource amm_) {
        collateralToken = collateral_;
        debtToken = debt_;
        amm = amm_;
    }

    function depositCollateral(uint256 amount) external {
        collateralOf[msg.sender] += amount;
        collateralToken.safeTransferFrom(msg.sender, address(this), amount);
    }

    function collateralValue(address user) public view returns (uint256) {
        return (collateralOf[user] * amm.getSpotPrice()) / 1e18; // prix spot : faille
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
