// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

interface IWallet {
    function pay(address payable to, uint256 amount) external;
}

/// @title PhishingAirdrop — un faux « airdrop » qui vide un TxOriginWallet
/// @dev La victime (owner du wallet) est incitée à appeler claimAirdrop().
contract PhishingAirdrop {
    IWallet public immutable wallet;
    address payable public immutable attacker;

    constructor(address wallet_) {
        wallet = IWallet(wallet_);
        attacker = payable(msg.sender);
    }

    function claimAirdrop() external {
        // TODO : depuis ce contrat, demander au wallet de tout transférer à `attacker`
    }
}
