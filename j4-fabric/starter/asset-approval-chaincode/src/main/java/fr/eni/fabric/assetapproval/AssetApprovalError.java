package fr.eni.fabric.assetapproval;

/**
 * Codes d'erreur renvoyés dans le payload des ChaincodeException
 * (équivalent des custom errors Solidity du MultiSigWallet).
 */
public enum AssetApprovalError {
    INVALID_ARGUMENT,       // ~ InvalidOwner / InvalidThreshold
    ORG_NOT_AUTHORIZED,     // ~ NotOwner()
    ASSET_NOT_FOUND,        // ~ TxDoesNotExist (côté actif)
    ASSET_ALREADY_EXISTS,
    TRANSFER_NOT_FOUND,     // ~ TxDoesNotExist(txId)
    TRANSFER_ALREADY_PENDING,
    ALREADY_APPROVED,       // ~ TxAlreadyConfirmed(txId)
    NOT_APPROVED,           // ~ TxNotConfirmed(txId)
    NOT_ENOUGH_APPROVALS    // ~ NotEnoughConfirmations(have, need)
}
