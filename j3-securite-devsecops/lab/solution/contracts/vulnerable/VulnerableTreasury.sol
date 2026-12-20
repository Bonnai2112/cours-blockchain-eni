// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";

/// @title VulnerableTreasury — OWASP SC01:2026 Access Control + SC10:2026 Upgradeability
/// @notice VOLONTAIREMENT VULNÉRABLE. Logique UUPS déployée derrière un ERC1967Proxy.
/// @dev Deux oublis classiques :
///      1. initialize() n'a PAS le modificateur `initializer` → ré-initialisable par n'importe qui ;
///      2. _authorizeUpgrade() est vide → n'importe qui peut changer l'implémentation.
contract VulnerableTreasury is UUPSUpgradeable {
    address public owner;

    error NotOwner();
    error TransferFailed();

    event Withdrawn(address indexed to, uint256 amount);

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    function initialize(address owner_) external {
        owner = owner_;
    }

    receive() external payable {}

    function withdraw(address payable to, uint256 amount) external onlyOwner {
        (bool ok, ) = to.call{value: amount}("");
        if (!ok) revert TransferFailed();
        emit Withdrawn(to, amount);
    }

    function _authorizeUpgrade(address) internal override {}
}
