// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @title DocumentRegistry - starter du TP4 partie B
/// @notice Registre d'empreintes de documents. Complétez les TODO.
contract DocumentRegistry {
    struct Record {
        address issuer;
        uint64 timestamp;
        bool revoked;
        string label;
    }

    address public owner;
    mapping(address => bool) public isIssuer;
    mapping(bytes32 => Record) private records;
    uint256 public totalRecords;

    event DocumentRegistered(bytes32 indexed docHash, address indexed issuer, string label);
    // TODO : événements IssuerUpdated et DocumentRevoked

    error NotOwner();
    error NotIssuer(address caller);
    // TODO : AlreadyRegistered(bytes32), UnknownDocument(bytes32), AlreadyRevoked(bytes32), EmptyLabel()

    // TODO : modifiers onlyOwner et onlyIssuer

    constructor() {
        owner = msg.sender;
        isIssuer[msg.sender] = true;
    }

    // TODO : setIssuer(address issuer, bool allowed) réservé au propriétaire

    function register(bytes32 docHash, string calldata label) external {
        // TODO : réservé aux émetteurs, label non vide, pas de doublon,
        //        stocker le Record, incrémenter totalRecords, émettre l'événement
    }

    // TODO : revoke(bytes32 docHash) (utiliser une référence `storage`)

    // TODO : getRecord(bytes32) view returns (Record memory)

    // TODO : isValid(bytes32) view returns (bool)

    function hashOf(string calldata content) external pure returns (bytes32) {
        return keccak256(bytes(content));
    }
}
