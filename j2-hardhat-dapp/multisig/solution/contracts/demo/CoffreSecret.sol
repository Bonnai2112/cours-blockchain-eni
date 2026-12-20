// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @title CoffreSecret — démo « private ≠ secret » (anti-exemple, ne pas reproduire)
/// @dev `private` interdit seulement la lecture par d'autres CONTRATS et l'absence de getter.
///      La valeur reste dans le stockage, lisible par tous avec eth_getStorageAt
///      (viem : publicClient.getStorageAt ; Foundry : cast storage <adresse> <slot>).
contract CoffreSecret {
    address public owner; // slot 0
    uint256 public tentatives; // slot 1
    string private secret; // slot 2 : chaîne courte (< 32 octets) => texte + longueur*2 dans le même slot

    error FonctionPrivee();

    constructor(string memory secret_) {
        owner = msg.sender;
        secret = secret_;
    }

    function secretHint() external pure returns (string memory) {
        revert FonctionPrivee();
    }

    function ouvrir(string calldata reponse) external returns (bool) {
        tentatives++;
        return keccak256(bytes(reponse)) == keccak256(bytes(secret));
    }
}
