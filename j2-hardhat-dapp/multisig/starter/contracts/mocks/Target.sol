// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @dev Contrat cible utilisé par les tests : reçoit des appels du multisig.
contract Target {
    uint256 public value;
    uint256 public received;

    function setValue(uint256 newValue) external payable {
        value = newValue;
        received += msg.value;
    }

    function alwaysReverts() external pure {
        revert("Target: nope");
    }
}
