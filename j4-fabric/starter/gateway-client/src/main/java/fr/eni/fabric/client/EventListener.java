package fr.eni.fabric.client;

import io.grpc.Status;
import org.hyperledger.fabric.client.ChaincodeEvent;
import org.hyperledger.fabric.client.CloseableIterator;
import org.hyperledger.fabric.client.GatewayRuntimeException;
import org.hyperledger.fabric.client.Network;

import java.nio.charset.StandardCharsets;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * Écoute des événements chaincode émis par ctx.getStub().setEvent(...).
 * Les événements ne sont délivrés qu'une fois la transaction validée et committée dans un bloc.
 */
public final class EventListener implements AutoCloseable {

    private final ExecutorService executor = Executors.newSingleThreadExecutor();
    private final CloseableIterator<ChaincodeEvent> events;

    public EventListener(final Network network, final String chaincodeName) {
        // TODO TP14 étape 5 : this.events = network.getChaincodeEvents(chaincodeName);
        //  puis lancer readEvents() sur l'executor.
        this.events = null;
        throw new UnsupportedOperationException("TODO TP14 : getChaincodeEvents");
    }

    private void readEvents() {
        try {
            events.forEachRemaining(event -> System.out.printf(
                    "%n  <-- événement %s (bloc %d, tx %s) : %s%n",
                    event.getEventName(), event.getBlockNumber(), shortTx(event.getTransactionId()),
                    new String(event.getPayload(), StandardCharsets.UTF_8)));
        } catch (GatewayRuntimeException e) {
            // CANCELLED = fermeture normale de l'itérateur
            if (e.getStatus().getCode() != Status.Code.CANCELLED) {
                throw e;
            }
        }
    }

    private static String shortTx(final String txId) {
        return txId.length() > 12 ? txId.substring(0, 12) + "…" : txId;
    }

    @Override
    public void close() {
        events.close();
        executor.shutdownNow();
    }
}
