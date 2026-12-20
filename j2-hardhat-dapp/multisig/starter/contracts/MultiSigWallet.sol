// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/// @title MultiSigWallet – portefeuille multi-signatures (fil rouge du cours)
/// @notice Un ensemble de propriétaires (owners) soumet des transactions ;
///         une transaction n'est exécutée qu'après `threshold` confirmations.
contract MultiSigWallet is ReentrancyGuard {
    // ---------------------------------------------------------------------
    // Événements
    // ---------------------------------------------------------------------
    event Deposit(address indexed sender, uint256 amount, uint256 balance);
    event SubmitTransaction(
        address indexed owner,
        uint256 indexed txId,
        address indexed to,
        uint256 value,
        bytes data
    );
    event ConfirmTransaction(address indexed owner, uint256 indexed txId);
    event RevokeConfirmation(address indexed owner, uint256 indexed txId);
    event ExecuteTransaction(address indexed owner, uint256 indexed txId);

    // ---------------------------------------------------------------------
    // Erreurs personnalisées (moins coûteuses que les chaînes de require)
    // ---------------------------------------------------------------------
    error NotOwner();
    error TxDoesNotExist(uint256 txId);
    error TxAlreadyExecuted(uint256 txId);
    error TxAlreadyConfirmed(uint256 txId);
    error TxNotConfirmed(uint256 txId);
    error NotEnoughConfirmations(uint256 have, uint256 need);
    error InvalidThreshold();
    error InvalidOwner();
    error DuplicateOwner(address owner);
    error TxFailed(uint256 txId);

    // ---------------------------------------------------------------------
    // Stockage
    // ---------------------------------------------------------------------
    struct Transaction {
        address to;
        uint256 value;
        bytes data;
        bool executed;
        uint256 numConfirmations;
    }

    address[] public owners;
    mapping(address => bool) public isOwner;
    uint256 public threshold;

    Transaction[] public transactions;
    // txId => owner => a confirmé ?
    mapping(uint256 => mapping(address => bool)) public isConfirmed;

    // ---------------------------------------------------------------------
    // Modificateurs
    // ---------------------------------------------------------------------
    modifier onlyOwner() {
        if (!isOwner[msg.sender]) revert NotOwner();
        _;
    }

    // TODO 1 : modifier txExists(uint256 txId)   -> revert TxDoesNotExist(txId)
    // TODO 2 : modifier notExecuted(uint256 txId) -> revert TxAlreadyExecuted(txId)

    // ---------------------------------------------------------------------
    // Constructeur
    // ---------------------------------------------------------------------
    constructor(address[] memory _owners, uint256 _threshold) {
        // TODO 3 :
        //  - revert InvalidOwner() si la liste est vide
        //  - revert InvalidThreshold() si _threshold == 0 ou > _owners.length
        //  - pour chaque owner : refuser address(0) (InvalidOwner) et les
        //    doublons (DuplicateOwner(owner)), puis remplir isOwner et owners
        //  - enregistrer threshold
    }

    // ---------------------------------------------------------------------
    // Réception d'ETH
    // ---------------------------------------------------------------------
    receive() external payable {
        // TODO 4 : émettre Deposit(msg.sender, msg.value, address(this).balance)
    }

    // ---------------------------------------------------------------------
    // Cycle de vie d'une transaction
    // ---------------------------------------------------------------------
    function submitTransaction(address to, uint256 value, bytes calldata data)
        external
        onlyOwner
        returns (uint256 txId)
    {
        // TODO 5 : txId = transactions.length ; push de la Transaction ;
        //          emit SubmitTransaction(...)
    }

    function confirmTransaction(uint256 txId) external onlyOwner {
        // TODO 6 : (txExists, notExecuted) ; refuser une double confirmation
        //          (TxAlreadyConfirmed) ; isConfirmed = true ; numConfirmations++ ;
        //          emit ConfirmTransaction
    }

    function revokeConfirmation(uint256 txId) external onlyOwner {
        // TODO 7 : symétrique de confirmTransaction (TxNotConfirmed si pas confirmé)
    }

    /// @dev À protéger avec `nonReentrant` et à écrire selon Checks-Effects-Interactions.
    function executeTransaction(uint256 txId) external onlyOwner {
        // TODO 8 :
        //  Checks       : txExists, notExecuted, numConfirmations >= threshold
        //                 sinon NotEnoughConfirmations(have, need)
        //  Effects      : executed = true ; emit ExecuteTransaction
        //  Interactions : (bool ok, ) = to.call{value: value}(data) ;
        //                 if (!ok) revert TxFailed(txId)
    }

    // ---------------------------------------------------------------------
    // Vues
    // ---------------------------------------------------------------------
    function getOwners() external view returns (address[] memory) {
        return owners;
    }

    function getTransactionCount() external view returns (uint256) {
        return transactions.length;
    }

    function getTransaction(uint256 txId)
        external
        view
        returns (
            address to,
            uint256 value,
            bytes memory data,
            bool executed,
            uint256 numConfirmations
        )
    {
        // TODO 9 : vérifier l'existence puis renvoyer les 5 champs
    }
}
