package fr.eni.fabric.assetapproval;

import org.hyperledger.fabric.contract.ClientIdentity;
import org.hyperledger.fabric.contract.Context;
import org.hyperledger.fabric.shim.ChaincodeStub;

import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.Map;

import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.doAnswer;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.mock;

/**
 * World state en mémoire branché sur des mocks Mockito de Context / ChaincodeStub / ClientIdentity.
 * Permet de tester la logique métier du chaincode sans réseau Fabric.
 */
final class FakeLedger {

    final Map<String, byte[]> state = new HashMap<>();
    final ChaincodeStub stub = mock(ChaincodeStub.class);
    final Context ctx = mock(Context.class);
    final ClientIdentity identity = mock(ClientIdentity.class);

    FakeLedger() {
        lenient().when(ctx.getStub()).thenReturn(stub);
        lenient().when(ctx.getClientIdentity()).thenReturn(identity);
        lenient().when(stub.getTxId()).thenReturn("tx-0001");

        // Un peer renvoie un tableau vide (et non null) pour une clé absente
        lenient().when(stub.getState(anyString()))
                .thenAnswer(inv -> state.getOrDefault(inv.<String>getArgument(0), new byte[0]));
        lenient().when(stub.getStringState(anyString()))
                .thenAnswer(inv -> new String(state.getOrDefault(inv.<String>getArgument(0), new byte[0]),
                        StandardCharsets.UTF_8));
        lenient().doAnswer(inv -> state.put(inv.getArgument(0), inv.getArgument(1)))
                .when(stub).putState(anyString(), org.mockito.ArgumentMatchers.any(byte[].class));
        lenient().doAnswer(inv -> state.put(inv.getArgument(0),
                        inv.<String>getArgument(1).getBytes(StandardCharsets.UTF_8)))
                .when(stub).putStringState(anyString(), anyString());
        doAnswer(inv -> state.remove(inv.<String>getArgument(0))).when(stub).delState(anyString());
    }

    /** Change l'organisation du client qui « signe » les prochaines transactions. */
    FakeLedger as(final String mspId) {
        lenient().when(identity.getMSPID()).thenReturn(mspId);
        return this;
    }

    String get(final String key) {
        final byte[] value = state.get(key);
        return value == null ? null : new String(value, StandardCharsets.UTF_8);
    }
}
