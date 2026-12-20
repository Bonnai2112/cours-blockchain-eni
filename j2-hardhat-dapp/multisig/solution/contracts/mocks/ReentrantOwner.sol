// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {MultiSigWallet} from "../MultiSigWallet.sol";

/// @dev Propriétaire malveillant : quand il reçoit de l'ETH, il tente de
///      ré-exécuter une transaction du multisig (réentrance).
contract ReentrantOwner {
    MultiSigWallet public wallet;
    uint256 public targetTxId;
    bool public reentered;

    function setWallet(MultiSigWallet _wallet) external {
        wallet = _wallet;
    }

    function submit(address to, uint256 value) external returns (uint256) {
        return wallet.submitTransaction(to, value, "");
    }

    function confirm(uint256 txId) external {
        wallet.confirmTransaction(txId);
    }

    function execute(uint256 txId) external {
        targetTxId = txId;
        wallet.executeTransaction(txId);
    }

    receive() external payable {
        if (!reentered) {
            reentered = true;
            // Doit échouer : nonReentrant + executed déjà à true (CEI).
            wallet.executeTransaction(targetTxId);
        }
    }
}
