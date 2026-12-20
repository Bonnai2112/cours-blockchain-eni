package fr.eni.fabric.client;

import org.hyperledger.fabric.client.CommitException;
import org.hyperledger.fabric.client.CommitStatusException;
import org.hyperledger.fabric.client.Contract;
import org.hyperledger.fabric.client.EndorseException;
import org.hyperledger.fabric.client.GatewayException;
import org.hyperledger.fabric.client.SubmitException;

import java.nio.charset.StandardCharsets;

/**
 * Façade typée au-dessus du contrat « asset-approval ».
 * submit = endorsement par les peers + ordering + commit ; evaluate = simple lecture sur un peer.
 */
public final class AssetApprovalClient {

    private final Contract contract;

    public AssetApprovalClient(final Contract contract) {
        this.contract = contract;
    }

    public String createAsset(final String id, final String description, final String owner, final long value)
            throws EndorseException, SubmitException, CommitStatusException, CommitException {
        return submit("CreateAsset", id, description, owner, Long.toString(value));
    }

    public String proposeTransfer(final String id, final String newOwner)
            throws EndorseException, SubmitException, CommitStatusException, CommitException {
        return submit("ProposeTransfer", id, newOwner);
    }

    public String approveTransfer(final String id)
            throws EndorseException, SubmitException, CommitStatusException, CommitException {
        return submit("ApproveTransfer", id);
    }

    public String revokeApproval(final String id)
            throws EndorseException, SubmitException, CommitStatusException, CommitException {
        return submit("RevokeApproval", id);
    }

    public String executeTransfer(final String id)
            throws EndorseException, SubmitException, CommitStatusException, CommitException {
        return submit("ExecuteTransfer", id);
    }

    public String readAsset(final String id) throws GatewayException {
        return evaluate("ReadAsset", id);
    }

    public String readTransfer(final String id) throws GatewayException {
        return evaluate("ReadTransfer", id);
    }

    public String getAllAssets() throws GatewayException {
        return evaluate("GetAllAssets");
    }

    public String getAssetHistory(final String id) throws GatewayException {
        return evaluate("GetAssetHistory", id);
    }

    private String submit(final String name, final String... args)
            throws EndorseException, SubmitException, CommitStatusException, CommitException {
        return new String(contract.submitTransaction(name, args), StandardCharsets.UTF_8);
    }

    private String evaluate(final String name, final String... args) throws GatewayException {
        return new String(contract.evaluateTransaction(name, args), StandardCharsets.UTF_8);
    }
}
