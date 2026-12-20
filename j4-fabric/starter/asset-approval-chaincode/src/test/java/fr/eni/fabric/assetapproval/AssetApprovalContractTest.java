package fr.eni.fabric.assetapproval;

import com.google.gson.Gson;
import org.hyperledger.fabric.shim.ChaincodeException;
import org.hyperledger.fabric.shim.ledger.KeyModification;
import org.hyperledger.fabric.shim.ledger.QueryResultsIterator;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;

import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertArrayEquals;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.argThat;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class AssetApprovalContractTest {

    private static final String ORG1 = "Org1MSP";
    private static final String ORG2 = "Org2MSP";
    private static final String ASSET = "asset1";

    private final Gson gson = new Gson();
    private AssetApprovalContract contract;
    private FakeLedger ledger;

    @BeforeEach
    void setUp() {
        contract = new AssetApprovalContract();
        ledger = new FakeLedger().as(ORG1);
    }

    private void createAsset() {
        contract.CreateAsset(ledger.ctx, ASSET, "Lot de 10 serveurs", ORG1, 15_000);
    }

    private static void assertError(final AssetApprovalError expected, final ChaincodeException e) {
        assertArrayEquals(expected.name().getBytes(StandardCharsets.UTF_8), e.getPayload(),
                "code d'erreur attendu : " + expected + ", message : " + e.getMessage());
    }

    @Nested
    @DisplayName("CreateAsset / ReadAsset")
    class Create {

        @Test
        void createsAssetInWorldState() {
            createAsset();

            final Asset asset = gson.fromJson(ledger.get(ASSET), Asset.class);
            assertEquals(new Asset(ASSET, "Lot de 10 serveurs", ORG1, 15_000), asset);
            assertEquals(asset, gson.fromJson(contract.ReadAsset(ledger.ctx, ASSET), Asset.class));
            verify(ledger.stub).setEvent(eq("AssetCreated"), any(byte[].class));
        }

        @Test
        void rejectsDuplicate() {
            createAsset();
            final ChaincodeException e = assertThrows(ChaincodeException.class, this::createAgain);
            assertError(AssetApprovalError.ASSET_ALREADY_EXISTS, e);
        }

        private void createAgain() {
            createAsset();
        }

        @Test
        void rejectsUnknownOrganisation() {
            ledger.as("Org3MSP");
            final ChaincodeException e = assertThrows(ChaincodeException.class, () -> createAsset());
            assertError(AssetApprovalError.ORG_NOT_AUTHORIZED, e);
            assertTrue(ledger.state.isEmpty());
        }

        @Test
        void rejectsNegativeValue() {
            final ChaincodeException e = assertThrows(ChaincodeException.class,
                    () -> contract.CreateAsset(ledger.ctx, ASSET, "x", ORG1, -1));
            assertError(AssetApprovalError.INVALID_ARGUMENT, e);
        }

        @Test
        void readUnknownAssetFails() {
            final ChaincodeException e = assertThrows(ChaincodeException.class,
                    () -> contract.ReadAsset(ledger.ctx, "nope"));
            assertError(AssetApprovalError.ASSET_NOT_FOUND, e);
            assertFalse(contract.AssetExists(ledger.ctx, "nope"));
        }
    }

    @Nested
    @DisplayName("ProposeTransfer / ApproveTransfer / RevokeApproval")
    class Approvals {

        @BeforeEach
        void proposed() {
            createAsset();
            contract.ProposeTransfer(ledger.ctx, ASSET, ORG2);
        }

        @Test
        void proposalStartsWithoutApproval() {
            final TransferRequest request = gson.fromJson(contract.ReadTransfer(ledger.ctx, ASSET),
                    TransferRequest.class);
            assertEquals(ORG2, request.newOwner());
            assertEquals(ORG1, request.proposedBy());
            assertEquals(List.of(), request.approvals());
            assertEquals("tx-0001", request.txId());
        }

        @Test
        void secondProposalIsRejected() {
            final ChaincodeException e = assertThrows(ChaincodeException.class,
                    () -> contract.ProposeTransfer(ledger.ctx, ASSET, "Org3MSP"));
            assertError(AssetApprovalError.TRANSFER_ALREADY_PENDING, e);
        }

        @Test
        void approvalIsRecordedPerOrganisation() {
            contract.ApproveTransfer(ledger.ctx, ASSET);
            ledger.as(ORG2);
            final TransferRequest request = gson.fromJson(contract.ApproveTransfer(ledger.ctx, ASSET),
                    TransferRequest.class);
            assertEquals(List.of(ORG1, ORG2), request.approvals());
            verify(ledger.stub, org.mockito.Mockito.times(2)).setEvent(eq("TransferApproved"), any(byte[].class));
        }

        @Test
        void sameOrganisationCannotApproveTwice() {
            contract.ApproveTransfer(ledger.ctx, ASSET);
            final ChaincodeException e = assertThrows(ChaincodeException.class,
                    () -> contract.ApproveTransfer(ledger.ctx, ASSET));
            assertError(AssetApprovalError.ALREADY_APPROVED, e);
        }

        @Test
        void outsiderCannotApprove() {
            ledger.as("Org3MSP");
            final ChaincodeException e = assertThrows(ChaincodeException.class,
                    () -> contract.ApproveTransfer(ledger.ctx, ASSET));
            assertError(AssetApprovalError.ORG_NOT_AUTHORIZED, e);
        }

        @Test
        void revokeRemovesApproval() {
            contract.ApproveTransfer(ledger.ctx, ASSET);
            final TransferRequest request = gson.fromJson(contract.RevokeApproval(ledger.ctx, ASSET),
                    TransferRequest.class);
            assertEquals(List.of(), request.approvals());
        }

        @Test
        void revokeWithoutApprovalFails() {
            final ChaincodeException e = assertThrows(ChaincodeException.class,
                    () -> contract.RevokeApproval(ledger.ctx, ASSET));
            assertError(AssetApprovalError.NOT_APPROVED, e);
        }

        @Test
        void approveWithoutProposalFails() {
            final ChaincodeException e = assertThrows(ChaincodeException.class,
                    () -> contract.ApproveTransfer(ledger.ctx, "unknown"));
            assertError(AssetApprovalError.TRANSFER_NOT_FOUND, e);
        }
    }

    @Nested
    @DisplayName("ExecuteTransfer : Org1 ET Org2")
    class Execute {

        @BeforeEach
        void proposed() {
            createAsset();
            contract.ProposeTransfer(ledger.ctx, ASSET, ORG2);
        }

        @Test
        void failsWithoutAnyApproval() {
            final ChaincodeException e = assertThrows(ChaincodeException.class,
                    () -> contract.ExecuteTransfer(ledger.ctx, ASSET));
            assertError(AssetApprovalError.NOT_ENOUGH_APPROVALS, e);
        }

        @Test
        void failsWithOrg1Only() {
            contract.ApproveTransfer(ledger.ctx, ASSET);
            final ChaincodeException e = assertThrows(ChaincodeException.class,
                    () -> contract.ExecuteTransfer(ledger.ctx, ASSET));
            assertError(AssetApprovalError.NOT_ENOUGH_APPROVALS, e);
            assertTrue(e.getMessage().contains(ORG2), e.getMessage());
            assertEquals(ORG1, gson.fromJson(ledger.get(ASSET), Asset.class).owner());
        }

        @Test
        void failsWithOrg2Only() {
            ledger.as(ORG2);
            contract.ApproveTransfer(ledger.ctx, ASSET);
            final ChaincodeException e = assertThrows(ChaincodeException.class,
                    () -> contract.ExecuteTransfer(ledger.ctx, ASSET));
            assertError(AssetApprovalError.NOT_ENOUGH_APPROVALS, e);
        }

        @Test
        void succeedsWithBothApprovals() {
            contract.ApproveTransfer(ledger.ctx, ASSET);
            ledger.as(ORG2);
            contract.ApproveTransfer(ledger.ctx, ASSET);

            final Asset asset = gson.fromJson(contract.ExecuteTransfer(ledger.ctx, ASSET), Asset.class);

            assertEquals(ORG2, asset.owner());
            assertEquals(ORG2, gson.fromJson(ledger.get(ASSET), Asset.class).owner());
            assertNull(ledger.get(AssetApprovalContract.transferKey(ASSET)), "la demande doit être supprimée");
            verify(ledger.stub).setEvent(eq("TransferExecuted"),
                    argThat(bytes -> new String(bytes, StandardCharsets.UTF_8).contains("\"to\":\"Org2MSP\"")));
        }

        @Test
        void cannotExecuteTwice() {
            contract.ApproveTransfer(ledger.ctx, ASSET);
            ledger.as(ORG2);
            contract.ApproveTransfer(ledger.ctx, ASSET);
            contract.ExecuteTransfer(ledger.ctx, ASSET);

            final ChaincodeException e = assertThrows(ChaincodeException.class,
                    () -> contract.ExecuteTransfer(ledger.ctx, ASSET));
            assertError(AssetApprovalError.TRANSFER_NOT_FOUND, e);
        }

        @Test
        void revokedApprovalBlocksExecution() {
            contract.ApproveTransfer(ledger.ctx, ASSET);
            ledger.as(ORG2);
            contract.ApproveTransfer(ledger.ctx, ASSET);
            contract.RevokeApproval(ledger.ctx, ASSET);

            final ChaincodeException e = assertThrows(ChaincodeException.class,
                    () -> contract.ExecuteTransfer(ledger.ctx, ASSET));
            assertError(AssetApprovalError.NOT_ENOUGH_APPROVALS, e);
        }
    }

    @Nested
    @DisplayName("Requêtes : GetAllAssets / GetAssetHistory")
    class Queries {

        @Test
        @SuppressWarnings("unchecked")
        void getAllAssetsReadsRange() throws Exception {
            final var kv = mock(org.hyperledger.fabric.shim.ledger.KeyValue.class);
            when(kv.getStringValue()).thenReturn(gson.toJson(new Asset(ASSET, "d", ORG1, 1)));
            final QueryResultsIterator<org.hyperledger.fabric.shim.ledger.KeyValue> it =
                    mock(QueryResultsIterator.class);
            when(it.iterator()).thenReturn(List.of(kv).iterator());
            when(ledger.stub.getStateByRange("", "")).thenReturn(it);

            final Asset[] assets = gson.fromJson(contract.GetAllAssets(ledger.ctx), Asset[].class);

            assertEquals(1, assets.length);
            assertEquals(ASSET, assets[0].assetId());
            verify(it).close();
        }

        @Test
        @SuppressWarnings("unchecked")
        void historyListsEveryModification() throws Exception {
            final KeyModification created = modification("tx1", new Asset(ASSET, "d", ORG1, 1));
            final KeyModification transferred = modification("tx2", new Asset(ASSET, "d", ORG2, 1));
            final QueryResultsIterator<KeyModification> it = mock(QueryResultsIterator.class);
            when(it.iterator()).thenReturn(List.of(transferred, created).iterator());
            when(ledger.stub.getHistoryForKey(ASSET)).thenReturn(it);

            final String history = contract.GetAssetHistory(ledger.ctx, ASSET);

            assertTrue(history.indexOf("tx2") < history.indexOf("tx1"), history);
            assertTrue(history.contains("\"owner\":\"Org2MSP\""), history);
            verify(it).close();
        }

        private KeyModification modification(final String txId, final Asset asset) {
            final KeyModification mod = mock(KeyModification.class);
            when(mod.getTxId()).thenReturn(txId);
            when(mod.getTimestamp()).thenReturn(Instant.parse("2026-12-10T10:00:00Z"));
            when(mod.isDeleted()).thenReturn(false);
            when(mod.getStringValue()).thenReturn(gson.toJson(asset));
            return mod;
        }
    }
}
