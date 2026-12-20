package fr.eni.fabric.client;

import java.nio.file.Path;
import java.nio.file.Paths;

/**
 * Paramètres de connexion d'une organisation du test-network de fabric-samples.
 * Les chemins pointent vers le matériel cryptographique généré par ./network.sh up (cryptogen ou -ca).
 */
public record OrgProfile(String name, String mspId, String peerEndpoint, String peerHostAlias,
                         Path certDir, Path keyDir, Path tlsCert) {

    /** Racine du test-network : $TEST_NETWORK_HOME, sinon $FABRIC_SAMPLES/test-network, sinon ~/fabric-samples/test-network. */
    public static Path testNetworkHome() {
        final String explicit = System.getenv("TEST_NETWORK_HOME");
        if (explicit != null && !explicit.isBlank()) {
            return Paths.get(explicit);
        }
        final String samples = System.getenv().getOrDefault("FABRIC_SAMPLES",
                Paths.get(System.getProperty("user.home"), "fabric-samples").toString());
        return Paths.get(samples, "test-network");
    }

    public static OrgProfile org1() {
        return of("org1", "Org1MSP", "localhost:7051");
    }

    public static OrgProfile org2() {
        return of("org2", "Org2MSP", "localhost:9051");
    }

    public static OrgProfile byName(final String name) {
        return switch (name.toLowerCase()) {
            case "org1" -> org1();
            case "org2" -> org2();
            default -> throw new IllegalArgumentException("Organisation inconnue : " + name + " (org1 | org2)");
        };
    }

    private static OrgProfile of(final String name, final String mspId, final String endpoint) {
        final String domain = name + ".example.com";
        final Path org = testNetworkHome().resolve(Paths.get("organizations", "peerOrganizations", domain));
        final Path user = org.resolve(Paths.get("users", "User1@" + domain, "msp"));
        return new OrgProfile(name, mspId, endpoint, "peer0." + domain,
                user.resolve("signcerts"), user.resolve("keystore"),
                org.resolve(Paths.get("peers", "peer0." + domain, "tls", "ca.crt")));
    }
}
