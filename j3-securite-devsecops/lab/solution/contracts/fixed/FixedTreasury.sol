// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

/// @title FixedTreasury — version corrigée de VulnerableTreasury
/// @dev - `initializer` : initialisation unique (et atomique via le proxy) ;
///      - `_disableInitializers()` dans le constructeur : l'implémentation nue
///        ne peut pas être initialisée par un attaquant ;
///      - `_authorizeUpgrade` protégé par onlyOwner (moindre privilège).
contract FixedTreasury is Initializable, OwnableUpgradeable, UUPSUpgradeable {
    error TransferFailed();

    event Withdrawn(address indexed to, uint256 amount);

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    function initialize(address owner_) external initializer {
        __Ownable_init(owner_);
    }

    receive() external payable {}

    function withdraw(address payable to, uint256 amount) external onlyOwner {
        (bool ok, ) = to.call{value: amount}("");
        if (!ok) revert TransferFailed();
        emit Withdrawn(to, amount);
    }

    function _authorizeUpgrade(address) internal override onlyOwner {}
}
