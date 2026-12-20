// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @title DocumentRegistry - TP4 partie B (J1)
/// @notice Registre d'empreintes (hash) de documents : on n'écrit JAMAIS le document
///         lui-même on-chain (coût + RGPD), seulement son empreinte SHA-256/keccak256.
contract DocumentRegistry {
    struct Record {
        address issuer;     // qui a enregistré
        uint64 timestamp;   // block.timestamp au moment de l'enregistrement
        bool revoked;       // un enregistrement ne s'efface pas : on le révoque
        string label;       // libellé court, non personnel
    }

    address public owner;
    mapping(address => bool) public isIssuer;
    mapping(bytes32 => Record) private records;
    uint256 public totalRecords;

    event IssuerUpdated(address indexed issuer, bool allowed);
    event DocumentRegistered(bytes32 indexed docHash, address indexed issuer, string label);
    event DocumentRevoked(bytes32 indexed docHash, address indexed issuer);

    error NotOwner();
    error NotIssuer(address caller);
    error AlreadyRegistered(bytes32 docHash);
    error UnknownDocument(bytes32 docHash);
    error AlreadyRevoked(bytes32 docHash);
    error EmptyLabel();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    modifier onlyIssuer() {
        if (!isIssuer[msg.sender]) revert NotIssuer(msg.sender);
        _;
    }

    constructor() {
        owner = msg.sender;
        isIssuer[msg.sender] = true;
        emit IssuerUpdated(msg.sender, true);
    }

    function setIssuer(address issuer, bool allowed) external onlyOwner {
        isIssuer[issuer] = allowed;
        emit IssuerUpdated(issuer, allowed);
    }

    /// @param label `calldata` : lecture seule, pas de copie en mémoire -> moins de gas.
    function register(bytes32 docHash, string calldata label) external onlyIssuer {
        if (bytes(label).length == 0) revert EmptyLabel();
        if (records[docHash].issuer != address(0)) revert AlreadyRegistered(docHash);

        records[docHash] = Record({
            issuer: msg.sender,
            timestamp: uint64(block.timestamp),
            revoked: false,
            label: label // copie calldata -> storage
        });
        totalRecords++;
        emit DocumentRegistered(docHash, msg.sender, label);
    }

    function revoke(bytes32 docHash) external onlyIssuer {
        Record storage r = records[docHash]; // référence vers le storage : pas de copie
        if (r.issuer == address(0)) revert UnknownDocument(docHash);
        if (r.revoked) revert AlreadyRevoked(docHash);
        r.revoked = true; // modifie directement l'état
        emit DocumentRevoked(docHash, msg.sender);
    }

    /// @return record copie en mémoire de l'enregistrement (vue, gratuite hors transaction)
    function getRecord(bytes32 docHash) external view returns (Record memory record) {
        record = records[docHash];
        if (record.issuer == address(0)) revert UnknownDocument(docHash);
    }

    /// @notice true si le document est connu ET non révoqué.
    function isValid(bytes32 docHash) external view returns (bool) {
        Record storage r = records[docHash];
        return r.issuer != address(0) && !r.revoked;
    }

    /// @notice Aide pédagogique : calcule l'empreinte keccak256 d'un texte.
    function hashOf(string calldata content) external pure returns (bytes32) {
        return keccak256(bytes(content));
    }
}
