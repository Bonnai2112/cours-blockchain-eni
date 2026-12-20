// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @title CommitRevealBounty — version corrigée de HashBounty (schéma commit-reveal)
/// @dev 1) commit(keccak256(abi.encode(msg.sender, answer, salt))) : rien de lisible ;
///      2) reveal(answer, salt) dans un bloc ULTÉRIEUR. Recopier le reveal ne sert à
///         rien : l'engagement est lié à l'adresse de son auteur.
contract CommitRevealBounty {
    bytes32 public immutable answerHash;
    address public winner;

    struct Commitment {
        bytes32 hash;
        uint256 blockNumber;
    }

    mapping(address => Commitment) public commitments;

    error AlreadySolved();
    error NoCommitment();
    error RevealTooEarly();
    error CommitmentMismatch();
    error WrongAnswer();
    error TransferFailed();

    constructor(bytes32 answerHash_) payable {
        answerHash = answerHash_;
    }

    function commit(bytes32 commitment) external {
        if (winner != address(0)) revert AlreadySolved();
        commitments[msg.sender] = Commitment(commitment, block.number);
    }

    function reveal(string calldata answer, bytes32 salt) external {
        if (winner != address(0)) revert AlreadySolved();
        Commitment memory c = commitments[msg.sender];
        if (c.blockNumber == 0) revert NoCommitment();
        if (block.number <= c.blockNumber) revert RevealTooEarly();
        if (keccak256(abi.encode(msg.sender, answer, salt)) != c.hash) revert CommitmentMismatch();
        if (keccak256(bytes(answer)) != answerHash) revert WrongAnswer();
        winner = msg.sender;
        (bool ok, ) = msg.sender.call{value: address(this).balance}("");
        if (!ok) revert TransferFailed();
    }
}
