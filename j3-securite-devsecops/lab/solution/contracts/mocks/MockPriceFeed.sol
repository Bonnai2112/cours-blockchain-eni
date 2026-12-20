// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @notice Interface minimale inspirée d'AggregatorV3Interface (Chainlink).
interface IPriceFeed {
    function decimals() external view returns (uint8);

    function latestRoundData()
        external
        view
        returns (uint80 roundId, int256 answer, uint256 startedAt, uint256 updatedAt, uint80 answeredInRound);
}

/// @notice Flux de prix de test, alimenté par un opérateur (simule un oracle décentralisé hors chaîne).
contract MockPriceFeed is IPriceFeed {
    uint8 public constant override decimals = 8;
    int256 private _answer;
    uint256 private _updatedAt;
    uint80 private _roundId;

    constructor(int256 initialAnswer) {
        setAnswer(initialAnswer);
    }

    function setAnswer(int256 answer) public {
        _answer = answer;
        _updatedAt = block.timestamp;
        _roundId++;
    }

    function latestRoundData() external view override returns (uint80, int256, uint256, uint256, uint80) {
        return (_roundId, _answer, _updatedAt, _updatedAt, _roundId);
    }
}
