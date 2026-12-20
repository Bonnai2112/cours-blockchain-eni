// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @title Counter - starter du TP4 partie A
/// @notice Complétez les TODO dans l'ordre. Compilez après chaque étape.
contract Counter {
    uint256 public count;
    // TODO 5 : variable d'état `owner` (address, public)

    // TODO 3 : événement CountChanged(address indexed by, uint256 oldValue, uint256 newValue)

    // TODO 4 : erreur personnalisée Underflow()
    // TODO 5 : erreur personnalisée NotOwner()

    // TODO 5 : modifier onlyOwner

    constructor(uint256 initialCount) {
        count = initialCount;
        // TODO 5 : enregistrer le déployeur comme propriétaire
    }

    function increment() external {
        // TODO 1 : ajouter 1 à count
        // TODO 3 : émettre CountChanged
    }

    function decrement() external {
        // TODO 4 : revert Underflow() si count vaut 0, sinon retirer 1
    }

    // TODO 2 : incrementBy(uint256 step)

    // TODO 5 : reset() réservé au propriétaire

    // TODO 6 : transferOwnership(address newOwner) réservé au propriétaire,
    //          refuser address(0)
}
