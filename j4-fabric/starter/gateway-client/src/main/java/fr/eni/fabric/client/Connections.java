package fr.eni.fabric.client;

import io.grpc.Grpc;
import io.grpc.ManagedChannel;
import io.grpc.TlsChannelCredentials;
import org.hyperledger.fabric.client.Gateway;
import org.hyperledger.fabric.client.Hash;
import org.hyperledger.fabric.client.identity.Identities;
import org.hyperledger.fabric.client.identity.Identity;
import org.hyperledger.fabric.client.identity.Signer;
import org.hyperledger.fabric.client.identity.Signers;
import org.hyperledger.fabric.client.identity.X509Identity; // utile pour le TODO

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.InvalidKeyException;
import java.security.cert.CertificateException;
import java.util.concurrent.TimeUnit;

/** Fabrique de connexions gRPC + Gateway pour une organisation. */
public final class Connections {

    private Connections() {
    }

    /** Canal gRPC TLS vers le peer « gateway » de l'organisation (à partager entre Gateways). */
    public static ManagedChannel newGrpcConnection(final OrgProfile org) throws IOException {
        final var credentials = TlsChannelCredentials.newBuilder()
                .trustManager(org.tlsCert().toFile())
                .build();
        return Grpc.newChannelBuilder(org.peerEndpoint(), credentials)
                // Le certificat TLS du peer est émis pour peer0.orgN.example.com, pas pour localhost
                .overrideAuthority(org.peerHostAlias())
                .build();
    }

    /** Identité X.509 : certificat du client + MSP ID de son organisation. */
    public static Identity newIdentity(final OrgProfile org) throws IOException, CertificateException {
        // TODO TP14 étape 2 : lire le premier fichier de org.certDir() avec Identities.readX509Certificate
        //  et construire un X509Identity avec le MSP ID de l'organisation.
        throw new UnsupportedOperationException("TODO TP14 : newIdentity");
    }

    /** Signataire : la clé privée reste côté client, elle signe propositions et transactions. */
    public static Signer newSigner(final OrgProfile org) throws IOException, InvalidKeyException {
        // TODO TP14 étape 2 : lire la clé privée (org.keyDir()) avec Identities.readPrivateKey
        //  puis Signers.newPrivateKeySigner(...)
        throw new UnsupportedOperationException("TODO TP14 : newSigner");
    }

    public static Gateway connect(final OrgProfile org, final ManagedChannel channel)
            throws IOException, CertificateException, InvalidKeyException {
        return Gateway.newInstance()
                .identity(newIdentity(org))
                .signer(newSigner(org))
                .hash(Hash.SHA256)
                .connection(channel)
                .evaluateOptions(options -> options.withDeadlineAfter(5, TimeUnit.SECONDS))
                .endorseOptions(options -> options.withDeadlineAfter(15, TimeUnit.SECONDS))
                .submitOptions(options -> options.withDeadlineAfter(5, TimeUnit.SECONDS))
                .commitStatusOptions(options -> options.withDeadlineAfter(1, TimeUnit.MINUTES))
                .connect();
    }

    /** cryptogen nomme le certificat User1@org1.example.com-cert.pem, fabric-ca « cert.pem » : on prend le premier fichier. */
    private static Path firstFile(final Path dir) throws IOException {
        try (var files = Files.list(dir)) {
            return files.findFirst().orElseThrow(() -> new IOException("Aucun fichier dans " + dir));
        }
    }
}
