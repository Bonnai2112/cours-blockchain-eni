// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @title Counter - TP4 partie A (J1)
/// @notice Compteur avec propriétaire, événements et erreurs personnalisées.
contract Counter {
    // --- Variables d'état (stockées dans le storage du contrat) ---
    uint256 public count;
    address public owner;

    // --- Événements ---
    event CountChanged(address indexed by, uint256 oldValue, uint256 newValue);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    // --- Erreurs personnalisées (moins coûteuses que require + string) ---
    error NotOwner();
    error Underflow();
    error InvalidOwner();

    // --- Modifier ---
    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _; // le corps de la fonction s'exécute ici
    }

    constructor(uint256 initialCount) {
        owner = msg.sender;
        count = initialCount;
        emit OwnershipTransferred(address(0), msg.sender);
    }

    function increment() external {
        uint256 old = count;
        count = old + 1;
        emit CountChanged(msg.sender, old, count);
    }

    function decrement() external {
        uint256 old = count;
        // Sans ce test, Solidity >= 0.8 reverterait quand même (panic 0x11),
        // mais une erreur explicite est plus lisible pour le client.
        if (old == 0) revert Underflow();
        count = old - 1;
        emit CountChanged(msg.sender, old, count);
    }

    function incrementBy(uint256 step) external {
        uint256 old = count;
        count = old + step; // overflow -> revert automatique (checked arithmetic)
        emit CountChanged(msg.sender, old, count);
    }

    /// @notice Seul le propriétaire peut remettre à zéro.
    function reset() external onlyOwner {
        uint256 old = count;
        count = 0;
        emit CountChanged(msg.sender, old, 0);
    }

    function transferOwnership(address newOwner) external onlyOwner {
        if (newOwner == address(0)) revert InvalidOwner();
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    /// @notice Fonction pure : ne lit ni n'écrit l'état (aucun coût si appelée hors transaction).
    function preview(uint256 value, uint256 step) external pure returns (uint256) {
        return value + step;
    }
}
