// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
// TODO : importer Initializable et OwnableUpgradeable (contracts-upgradeable)

/// @title FixedTreasury — version corrigée de VulnerableTreasury
/// @dev - `initializer` : initialisation unique (et atomique via le proxy) ;
///      - `_disableInitializers()` dans le constructeur : l'implémentation nue
///        ne peut pas être initialisée par un attaquant ;
///      - `_authorizeUpgrade` protégé par onlyOwner (moindre privilège).
// TODO : hériter de Initializable, OwnableUpgradeable, UUPSUpgradeable
contract FixedTreasury is UUPSUpgradeable {
    address public owner;

    error NotOwner();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }
    error TransferFailed();

    event Withdrawn(address indexed to, uint256 amount);

    // TODO : constructeur qui désactive les initialiseurs + initialize protégé
    function initialize(address owner_) external {
        owner = owner_;
    }

    receive() external payable {}

    function withdraw(address payable to, uint256 amount) external onlyOwner {
        (bool ok, ) = to.call{value: amount}("");
        if (!ok) revert TransferFailed();
        emit Withdrawn(to, amount);
    }

    // TODO : seule la propriétaire peut autoriser une mise à jour
    function _authorizeUpgrade(address) internal override {}
}
