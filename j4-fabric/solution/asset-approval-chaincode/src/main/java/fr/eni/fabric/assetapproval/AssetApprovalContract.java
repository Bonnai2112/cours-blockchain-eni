package fr.eni.fabric.assetapproval;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import org.hyperledger.fabric.contract.Context;
import org.hyperledger.fabric.contract.ContractInterface;
import org.hyperledger.fabric.contract.annotation.Contact;
import org.hyperledger.fabric.contract.annotation.Contract;
import org.hyperledger.fabric.contract.annotation.Default;
import org.hyperledger.fabric.contract.annotation.Info;
import org.hyperledger.fabric.contract.annotation.License;
import org.hyperledger.fabric.contract.annotation.Transaction;
import org.hyperledger.fabric.shim.ChaincodeException;
import org.hyperledger.fabric.shim.ChaincodeStub;
import org.hyperledger.fabric.shim.ledger.CompositeKey;
import org.hyperledger.fabric.shim.ledger.KeyModification;
import org.hyperledger.fabric.shim.ledger.KeyValue;
import org.hyperledger.fabric.shim.ledger.QueryResultsIterator;

import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Transfert d'actif soumis à l'approbation de deux organisations.
 * Traduction Fabric du MultiSigWallet (J2) : « owners » = organisations, « threshold » = Org1 ET Org2.
 */
@Contract(
        name = "asset-approval",
        info = @Info(
                title = "Asset approval",
                description = "Transfert d'actif soumis à l'approbation de Org1 et Org2",
                version = "1.0.0",
                license = @License(name = "Apache-2.0"),
                contact = @Contact(name = "ENI - formation blockchain")))
@Default
public final class AssetApprovalContract implements ContractInterface {

    /** Organisations membres du « multisig ». */
    static final Set<String> MEMBER_ORGS = Set.of("Org1MSP", "Org2MSP");
    /** Organisations dont l'approbation est obligatoire pour exécuter un transfert. */
    static final List<String> REQUIRED_APPROVALS = List.of("Org1MSP", "Org2MSP");

    static final String TRANSFER_PREFIX = "transfer";

    private final Gson gson = new GsonBuilder().disableHtmlEscaping().create();

    // ------------------------------------------------------------------ écritures

    @Transaction(intent = Transaction.TYPE.SUBMIT)
    public String CreateAsset(final Context ctx, final String assetId, final String description,
                              final String owner, final long appraisedValue) {
        final String mspId = requireMemberOrg(ctx);
        requireNotBlank(assetId, "assetId");
        requireNotBlank(owner, "owner");
        if (appraisedValue < 0) {
            throw error(AssetApprovalError.INVALID_ARGUMENT, "appraisedValue doit être >= 0");
        }
        if (assetExists(ctx, assetId)) {
            throw error(AssetApprovalError.ASSET_ALREADY_EXISTS, "L'actif " + assetId + " existe déjà");
        }

        final Asset asset = new Asset(assetId, description, owner, appraisedValue);
        final String json = gson.toJson(asset);
        ctx.getStub().putStringState(assetId, json);
        emit(ctx, "AssetCreated", ordered("assetId", assetId, "owner", owner, "by", mspId));
        return json;
    }

    @Transaction(intent = Transaction.TYPE.SUBMIT)
    public String ProposeTransfer(final Context ctx, final String assetId, final String newOwner) {
        final String mspId = requireMemberOrg(ctx);
        requireNotBlank(newOwner, "newOwner");
        final Asset asset = getAsset(ctx, assetId);
        if (asset.owner().equals(newOwner)) {
            throw error(AssetApprovalError.INVALID_ARGUMENT, newOwner + " possède déjà l'actif " + assetId);
        }
        if (findTransfer(ctx, assetId) != null) {
            throw error(AssetApprovalError.TRANSFER_ALREADY_PENDING,
                    "Un transfert est déjà en attente pour " + assetId);
        }

        final TransferRequest request = new TransferRequest(assetId, newOwner, mspId, List.of(),
                ctx.getStub().getTxId());
        final String json = gson.toJson(request);
        ctx.getStub().putStringState(transferKey(assetId), json);
        emit(ctx, "TransferProposed", ordered("assetId", assetId, "newOwner", newOwner, "by", mspId));
        return json;
    }

    @Transaction(intent = Transaction.TYPE.SUBMIT)
    public String ApproveTransfer(final Context ctx, final String assetId) {
        final String mspId = requireMemberOrg(ctx);
        final TransferRequest request = getTransfer(ctx, assetId);
        if (request.isApprovedBy(mspId)) {
            throw error(AssetApprovalError.ALREADY_APPROVED, mspId + " a déjà approuvé le transfert de " + assetId);
        }

        final TransferRequest updated = request.withApproval(mspId);
        final String json = gson.toJson(updated);
        ctx.getStub().putStringState(transferKey(assetId), json);
        emit(ctx, "TransferApproved", ordered("assetId", assetId, "by", mspId,
                "approvals", String.join(",", updated.approvals())));
        return json;
    }

    @Transaction(intent = Transaction.TYPE.SUBMIT)
    public String RevokeApproval(final Context ctx, final String assetId) {
        final String mspId = requireMemberOrg(ctx);
        final TransferRequest request = getTransfer(ctx, assetId);
        if (!request.isApprovedBy(mspId)) {
            throw error(AssetApprovalError.NOT_APPROVED, mspId + " n'a pas approuvé le transfert de " + assetId);
        }

        final TransferRequest updated = request.withoutApproval(mspId);
        final String json = gson.toJson(updated);
        ctx.getStub().putStringState(transferKey(assetId), json);
        emit(ctx, "ApprovalRevoked", ordered("assetId", assetId, "by", mspId));
        return json;
    }

    @Transaction(intent = Transaction.TYPE.SUBMIT)
    public String ExecuteTransfer(final Context ctx, final String assetId) {
        final String mspId = requireMemberOrg(ctx);
        final Asset asset = getAsset(ctx, assetId);
        final TransferRequest request = getTransfer(ctx, assetId);

        final List<String> missing = REQUIRED_APPROVALS.stream()
                .filter(org -> !request.isApprovedBy(org))
                .toList();
        if (!missing.isEmpty()) {
            throw error(AssetApprovalError.NOT_ENOUGH_APPROVALS,
                    "Approbations manquantes pour " + assetId + " : " + missing
                            + " (" + request.approvals().size() + "/" + REQUIRED_APPROVALS.size() + ")");
        }

        // Pas de réentrance possible en Fabric, mais on garde le réflexe « effets puis événement »
        final Asset transferred = asset.withOwner(request.newOwner());
        final String json = gson.toJson(transferred);
        ctx.getStub().putStringState(assetId, json);
        ctx.getStub().delState(transferKey(assetId));
        emit(ctx, "TransferExecuted", ordered("assetId", assetId, "from", asset.owner(),
                "to", request.newOwner(), "by", mspId));
        return json;
    }

    // ------------------------------------------------------------------ lectures

    @Transaction(intent = Transaction.TYPE.EVALUATE)
    public String ReadAsset(final Context ctx, final String assetId) {
        return gson.toJson(getAsset(ctx, assetId));
    }

    @Transaction(intent = Transaction.TYPE.EVALUATE)
    public boolean AssetExists(final Context ctx, final String assetId) {
        return assetExists(ctx, assetId);
    }

    @Transaction(intent = Transaction.TYPE.EVALUATE)
    public String ReadTransfer(final Context ctx, final String assetId) {
        return gson.toJson(getTransfer(ctx, assetId));
    }

    @Transaction(intent = Transaction.TYPE.EVALUATE)
    public String GetAllAssets(final Context ctx) {
        final List<Asset> assets = new ArrayList<>();
        // Une requête par plage ("", "") ne renvoie PAS les clés composites (demandes de transfert)
        try (QueryResultsIterator<KeyValue> results = ctx.getStub().getStateByRange("", "")) {
            for (final KeyValue kv : results) {
                assets.add(gson.fromJson(kv.getStringValue(), Asset.class));
            }
        } catch (Exception e) {
            throw new ChaincodeException("Erreur de lecture du world state", e);
        }
        return gson.toJson(assets);
    }

    @Transaction(intent = Transaction.TYPE.EVALUATE)
    public String GetAssetHistory(final Context ctx, final String assetId) {
        requireNotBlank(assetId, "assetId");
        final List<Map<String, Object>> history = new ArrayList<>();
        try (QueryResultsIterator<KeyModification> results = ctx.getStub().getHistoryForKey(assetId)) {
            for (final KeyModification mod : results) {
                final Map<String, Object> entry = new LinkedHashMap<>();
                entry.put("txId", mod.getTxId());
                entry.put("timestamp", String.valueOf(mod.getTimestamp()));
                entry.put("isDelete", mod.isDeleted());
                entry.put("value", mod.isDeleted() ? null : gson.fromJson(mod.getStringValue(), Asset.class));
                history.add(entry);
            }
        } catch (Exception e) {
            throw new ChaincodeException("Erreur de lecture de l'historique", e);
        }
        return gson.toJson(history);
    }

    // ------------------------------------------------------------------ utilitaires

    /** Contrôle d'accès : le MSP ID vient du certificat X.509 du client qui a signé la proposition. */
    private String requireMemberOrg(final Context ctx) {
        final String mspId = ctx.getClientIdentity().getMSPID();
        if (!MEMBER_ORGS.contains(mspId)) {
            throw error(AssetApprovalError.ORG_NOT_AUTHORIZED, "Organisation non autorisée : " + mspId);
        }
        return mspId;
    }

    private boolean assetExists(final Context ctx, final String assetId) {
        final String json = ctx.getStub().getStringState(assetId);
        return json != null && !json.isEmpty();
    }

    private Asset getAsset(final Context ctx, final String assetId) {
        requireNotBlank(assetId, "assetId");
        final String json = ctx.getStub().getStringState(assetId);
        if (json == null || json.isEmpty()) {
            throw error(AssetApprovalError.ASSET_NOT_FOUND, "L'actif " + assetId + " n'existe pas");
        }
        return gson.fromJson(json, Asset.class);
    }

    private TransferRequest findTransfer(final Context ctx, final String assetId) {
        final String json = ctx.getStub().getStringState(transferKey(assetId));
        return json == null || json.isEmpty() ? null : gson.fromJson(json, TransferRequest.class);
    }

    private TransferRequest getTransfer(final Context ctx, final String assetId) {
        requireNotBlank(assetId, "assetId");
        final TransferRequest request = findTransfer(ctx, assetId);
        if (request == null) {
            throw error(AssetApprovalError.TRANSFER_NOT_FOUND, "Aucun transfert en attente pour " + assetId);
        }
        return request;
    }

    /** Clé composite : invisible pour getStateByRange, donc séparée des actifs. */
    static String transferKey(final String assetId) {
        return new CompositeKey(TRANSFER_PREFIX, assetId).toString();
    }

    /**
     * Map à ordre d'itération stable. NE PAS utiliser Map.of() ici : son ordre d'itération dépend
     * d'un sel aléatoire propre à chaque JVM, donc le JSON produit pourrait différer d'un peer
     * endosseur à l'autre et la transaction serait invalidée (read-write set / événement différents).
     */
    private static Map<String, String> ordered(final String... keyValues) {
        final Map<String, String> map = new LinkedHashMap<>();
        for (int i = 0; i < keyValues.length; i += 2) {
            map.put(keyValues[i], keyValues[i + 1]);
        }
        return map;
    }

    private void emit(final Context ctx, final String name, final Map<String, String> payload) {
        // Un seul événement chaincode par transaction : le dernier setEvent l'emporte
        final ChaincodeStub stub = ctx.getStub();
        stub.setEvent(name, gson.toJson(payload).getBytes(StandardCharsets.UTF_8));
    }

    private static void requireNotBlank(final String value, final String name) {
        if (value == null || value.isBlank()) {
            throw error(AssetApprovalError.INVALID_ARGUMENT, name + " est obligatoire");
        }
    }

    private static ChaincodeException error(final AssetApprovalError code, final String message) {
        // Le code est aussi préfixé dans le message : seul le message remonte jusqu'au client Gateway
        return new ChaincodeException("[" + code.name() + "] " + message, code.name());
    }
}
