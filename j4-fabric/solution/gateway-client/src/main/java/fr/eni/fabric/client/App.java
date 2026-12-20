package fr.eni.fabric.client;

import io.grpc.ManagedChannel;
import org.hyperledger.fabric.client.EndorseException;
import org.hyperledger.fabric.client.Gateway;
import org.hyperledger.fabric.client.GatewayException;

import java.time.Instant;
import java.util.Arrays;
import java.util.concurrent.TimeUnit;

/**
 * Client Fabric Gateway du chaincode asset-approval.
 * <pre>
 *   ./gradlew run                                  # scénario complet Org1 + Org2
 *   ./gradlew run --args="org2 approve asset42"    # une commande avec l'identité d'une org
 * </pre>
 */
public final class App {

    static final String CHANNEL = System.getenv().getOrDefault("CHANNEL_NAME", "mychannel");
    static final String CHAINCODE = System.getenv().getOrDefault("CHAINCODE_NAME", "asset-approval");

    public static void main(final String[] args) throws Exception {
        final var organizations = OrgProfile.testNetworkHome().resolve("organizations");
        if (!java.nio.file.Files.isDirectory(organizations)) {
            System.err.println("Matériel cryptographique introuvable : " + organizations
                    + "\nLancez le réseau (scripts/network-up.sh) ou définissez FABRIC_SAMPLES / TEST_NETWORK_HOME.");
            System.exit(1);
        }
        if (args.length == 0 || "scenario".equals(args[0])) {
            runScenario();
        } else {
            runCommand(OrgProfile.byName(args[0]), Arrays.copyOfRange(args, 1, args.length));
        }
    }

    /** Scénario « multisig » : Org1 crée et propose, chaque org approuve, Org2 exécute. */
    static void runScenario() throws Exception {
        final OrgProfile org1 = OrgProfile.org1();
        final OrgProfile org2 = OrgProfile.org2();
        final ManagedChannel channel1 = Connections.newGrpcConnection(org1);
        final ManagedChannel channel2 = Connections.newGrpcConnection(org2);

        try (Gateway gw1 = Connections.connect(org1, channel1);
             Gateway gw2 = Connections.connect(org2, channel2);
             EventListener ignored = new EventListener(gw1.getNetwork(CHANNEL), CHAINCODE)) {

            final var asOrg1 = new AssetApprovalClient(gw1.getNetwork(CHANNEL).getContract(CHAINCODE));
            final var asOrg2 = new AssetApprovalClient(gw2.getNetwork(CHANNEL).getContract(CHAINCODE));
            final String id = "asset" + Instant.now().toEpochMilli();

            step("Org1 crée " + id, () -> asOrg1.createAsset(id, "Lot de 10 serveurs", "Org1MSP", 15_000));
            step("Org1 propose le transfert vers Org2MSP", () -> asOrg1.proposeTransfer(id, "Org2MSP"));
            step("Org1 approuve", () -> asOrg1.approveTransfer(id));
            step("Org1 tente d'exécuter (doit échouer : il manque Org2)", () -> asOrg1.executeTransfer(id));
            step("Org2 lit la demande (evaluate)", () -> asOrg2.readTransfer(id));
            step("Org2 approuve", () -> asOrg2.approveTransfer(id));
            step("Org2 exécute le transfert", () -> asOrg2.executeTransfer(id));
            step("Lecture de l'actif", () -> asOrg1.readAsset(id));
            step("Historique de l'actif (GetHistoryForKey)", () -> asOrg1.getAssetHistory(id));

            // Laisse le temps aux derniers événements d'arriver avant la fermeture
            TimeUnit.SECONDS.sleep(2);
        } finally {
            channel1.shutdownNow().awaitTermination(5, TimeUnit.SECONDS);
            channel2.shutdownNow().awaitTermination(5, TimeUnit.SECONDS);
        }
    }

    static void runCommand(final OrgProfile org, final String[] cmd) throws Exception {
        if (cmd.length == 0) {
            usage();
            return;
        }
        final ManagedChannel channel = Connections.newGrpcConnection(org);
        try (Gateway gateway = Connections.connect(org, channel)) {
            final var network = gateway.getNetwork(CHANNEL);
            final var client = new AssetApprovalClient(network.getContract(CHAINCODE));
            final String label = org.mspId() + " " + String.join(" ", cmd);
            switch (cmd[0]) {
                case "create" -> step(label, () -> client.createAsset(cmd[1], cmd[2], cmd[3], Long.parseLong(cmd[4])));
                case "propose" -> step(label, () -> client.proposeTransfer(cmd[1], cmd[2]));
                case "approve" -> step(label, () -> client.approveTransfer(cmd[1]));
                case "revoke" -> step(label, () -> client.revokeApproval(cmd[1]));
                case "execute" -> step(label, () -> client.executeTransfer(cmd[1]));
                case "read" -> step(label, () -> client.readAsset(cmd[1]));
                case "transfer" -> step(label, () -> client.readTransfer(cmd[1]));
                case "list" -> step(label, client::getAllAssets);
                case "history" -> step(label, () -> client.getAssetHistory(cmd[1]));
                case "listen" -> {
                    System.out.println("Écoute des événements de " + CHAINCODE + " (Ctrl+C pour quitter)…");
                    try (EventListener ignored = new EventListener(network, CHAINCODE)) {
                        Thread.currentThread().join();
                    }
                }
                default -> usage();
            }
        } finally {
            channel.shutdownNow().awaitTermination(5, TimeUnit.SECONDS);
        }
    }

    @FunctionalInterface
    interface FabricCall {
        String call() throws Exception;
    }

    /** Exécute une étape et affiche le résultat, ou l'erreur renvoyée par les peers. */
    static void step(final String label, final FabricCall call) {
        System.out.printf("%n--> %s%n", label);
        try {
            System.out.println("    " + call.call());
        } catch (EndorseException e) {
            // Erreur pendant l'endorsement : le chaincode a levé une ChaincodeException
            System.out.println("    *** refusé à l'endorsement : " + e.getMessage());
            e.getDetails().forEach(d -> System.out.printf("        %s (%s) : %s%n",
                    d.getAddress(), d.getMspId(), d.getMessage()));
        } catch (GatewayException e) {
            System.out.println("    *** erreur Gateway " + e.getStatus().getCode() + " : " + e.getMessage());
        } catch (Exception e) {
            System.out.println("    *** " + e);
        }
    }

    private static void usage() {
        System.out.println("""
                Usage : ./gradlew run --args="<org1|org2> <commande> [arguments]"
                  create <id> <description> <owner> <valeur>
                  propose <id> <newOwner>      approve <id>      revoke <id>      execute <id>
                  read <id>      transfer <id>      list      history <id>      listen
                Sans argument : scénario complet Org1 + Org2.""");
    }
}
