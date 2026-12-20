package fr.eni.fabric.assetapproval;

import java.util.List;
import java.util.TreeSet;

/**
 * Demande de transfert en attente : l'équivalent Fabric d'une « Transaction » du MultiSigWallet.
 *
 * @param assetId    actif concerné
 * @param newOwner   futur propriétaire
 * @param proposedBy MSP ID de l'organisation qui a proposé le transfert
 * @param approvals  MSP ID des organisations ayant approuvé (triés : sérialisation déterministe)
 * @param txId       identifiant de la transaction de proposition
 */
public record TransferRequest(String assetId, String newOwner, String proposedBy,
                              List<String> approvals, String txId) {

    public TransferRequest {
        // Copie triée et immuable : même JSON sur tous les peers endosseurs
        approvals = List.copyOf(new TreeSet<>(approvals));
    }

    public boolean isApprovedBy(final String mspId) {
        return approvals.contains(mspId);
    }

    public TransferRequest withApproval(final String mspId) {
        final TreeSet<String> next = new TreeSet<>(approvals);
        next.add(mspId);
        return new TransferRequest(assetId, newOwner, proposedBy, List.copyOf(next), txId);
    }

    public TransferRequest withoutApproval(final String mspId) {
        final TreeSet<String> next = new TreeSet<>(approvals);
        next.remove(mspId);
        return new TransferRequest(assetId, newOwner, proposedBy, List.copyOf(next), txId);
    }
}
