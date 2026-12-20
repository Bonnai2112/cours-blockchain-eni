// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @title NaiveProxy — OWASP SC10:2026 Proxy & Upgradeability (collision de storage)
/// @notice VOLONTAIREMENT VULNÉRABLE. Démo formateur, ne jamais déployer.
/// @dev Le proxy range `implementation` au slot 0 et `admin` au slot 1. Or, avec
///      delegatecall, le code de la logique écrit dans le storage DU PROXY :
///      la 1re variable de la logique écrase donc `implementation`.
contract NaiveProxy {
    address public implementation; // slot 0
    address public admin; // slot 1

    constructor(address implementation_) {
        implementation = implementation_;
        admin = msg.sender;
    }

    function upgradeTo(address newImplementation) external {
        require(msg.sender == admin, "not admin");
        implementation = newImplementation;
    }

    receive() external payable {}

    fallback() external payable {
        address impl = implementation;
        assembly {
            calldatacopy(0, 0, calldatasize())
            let result := delegatecall(gas(), impl, 0, calldatasize(), 0, 0)
            returndatacopy(0, 0, returndatasize())
            switch result
            case 0 {
                revert(0, returndatasize())
            }
            default {
                return(0, returndatasize())
            }
        }
    }
}

/// @notice Logique « innocente » : son layout ne tient pas compte du proxy.
contract LogicV1 {
    address public lastCaller; // slot 0  ← collision avec NaiveProxy.implementation
    uint256 public counter; // slot 1     ← collision avec NaiveProxy.admin

    function ping() external {
        lastCaller = msg.sender;
        counter += 1;
    }
}
