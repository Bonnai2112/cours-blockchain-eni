// SPDX-License-Identifier: MIT
// Copie de j2-hardhat-dapp/multisig/solution/contracts/MultiSigWallet.sol (fil rouge J2).
// Cible des invariants de test/MultiSigWallet.invariants.t.sol — ne pas modifier ici, modifier en J2.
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

    modifier txExists(uint256 txId) {
        if (txId >= transactions.length) revert TxDoesNotExist(txId);
        _;
    }

    modifier notExecuted(uint256 txId) {
        if (transactions[txId].executed) revert TxAlreadyExecuted(txId);
        _;
    }

    // ---------------------------------------------------------------------
    // Constructeur
    // ---------------------------------------------------------------------
    constructor(address[] memory _owners, uint256 _threshold) {
        if (_owners.length == 0) revert InvalidOwner();
        if (_threshold == 0 || _threshold > _owners.length) revert InvalidThreshold();

        for (uint256 i = 0; i < _owners.length; i++) {
            address owner = _owners[i];
            if (owner == address(0)) revert InvalidOwner();
            if (isOwner[owner]) revert DuplicateOwner(owner);

            isOwner[owner] = true;
            owners.push(owner);
        }

        threshold = _threshold;
    }

    // ---------------------------------------------------------------------
    // Réception d'ETH
    // ---------------------------------------------------------------------
    receive() external payable {
        emit Deposit(msg.sender, msg.value, address(this).balance);
    }

    // ---------------------------------------------------------------------
    // Cycle de vie d'une transaction
    // ---------------------------------------------------------------------
    function submitTransaction(address to, uint256 value, bytes calldata data)
        external
        onlyOwner
        returns (uint256 txId)
    {
        txId = transactions.length;
        transactions.push(
            Transaction({to: to, value: value, data: data, executed: false, numConfirmations: 0})
        );
        emit SubmitTransaction(msg.sender, txId, to, value, data);
    }

    function confirmTransaction(uint256 txId)
        external
        onlyOwner
        txExists(txId)
        notExecuted(txId)
    {
        if (isConfirmed[txId][msg.sender]) revert TxAlreadyConfirmed(txId);

        isConfirmed[txId][msg.sender] = true;
        transactions[txId].numConfirmations += 1;

        emit ConfirmTransaction(msg.sender, txId);
    }

    function revokeConfirmation(uint256 txId)
        external
        onlyOwner
        txExists(txId)
        notExecuted(txId)
    {
        if (!isConfirmed[txId][msg.sender]) revert TxNotConfirmed(txId);

        isConfirmed[txId][msg.sender] = false;
        transactions[txId].numConfirmations -= 1;

        emit RevokeConfirmation(msg.sender, txId);
    }

    /// @dev Checks-Effects-Interactions + nonReentrant : l'état `executed`
    ///      est écrit AVANT l'appel externe.
    function executeTransaction(uint256 txId)
        external
        onlyOwner
        txExists(txId)
        notExecuted(txId)
        nonReentrant
    {
        Transaction storage txn = transactions[txId];

        // Checks
        if (txn.numConfirmations < threshold) {
            revert NotEnoughConfirmations(txn.numConfirmations, threshold);
        }

        // Effects
        txn.executed = true;
        emit ExecuteTransaction(msg.sender, txId);

        // Interactions
        (bool success, ) = txn.to.call{value: txn.value}(txn.data);
        if (!success) revert TxFailed(txId);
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
        txExists(txId)
        returns (
            address to,
            uint256 value,
            bytes memory data,
            bool executed,
            uint256 numConfirmations
        )
    {
        Transaction storage txn = transactions[txId];
        return (txn.to, txn.value, txn.data, txn.executed, txn.numConfirmations);
    }
}
