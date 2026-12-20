# TP14 – Client Java Fabric Gateway : Org1 et Org2 en action

**Durée** : 45 min
**Modalité** : binôme
**Code** : `starter/gateway-client` (à compléter) – corrigé dans `solution/gateway-client`

## Objectifs

- Se connecter à un peer *gateway* en gRPC/TLS avec une **identité X.509** (certificat + clé privée) d’Org1 puis d’Org2.
- Distinguer `submitTransaction` (endorsement + ordering + commit) et `evaluateTransaction` (lecture sur un peer).
- Récupérer proprement une erreur métier du chaincode (`EndorseException` et ses détails par peer).
- Écouter les **événements chaincode** (`Network.getChaincodeEvents`).

## Prérequis

- Réseau démarré et `asset-approval` déployé (TP13 ; à défaut `./scripts/deploy-cc.sh` déploie la solution).
- `FABRIC_SAMPLES` pointe vers `~/fabric-samples` (valeur par défaut).

## Ce qui est fourni

| Fichier | Rôle | État |
|---|---|---|
| `OrgProfile.java` | endpoints (`localhost:7051` / `localhost:9051`), chemins `User1@orgN` du test-network | complet |
| `Connections.java` | canal gRPC TLS, `Gateway.newInstance()…connect()` | **TODO** `newIdentity`, `newSigner` |
| `AssetApprovalClient.java` | façade typée : `createAsset`, `approveTransfer`… | complet |
| `EventListener.java` | thread d’écoute des événements | **TODO** constructeur |
| `App.java` | mode commande (`org2 approve a1`) et mode scénario | **TODO** scénario |

Dépendances (`build.gradle`) – conformes au README officiel de fabric-gateway :

```groovy
implementation 'org.hyperledger.fabric:fabric-gateway:1.13.0'
implementation platform('com.google.protobuf:protobuf-bom:4.36.2')
implementation platform('io.grpc:grpc-bom:1.84.0')
compileOnly 'io.grpc:grpc-api'
runtimeOnly 'io.grpc:grpc-netty-shaded'
```

## Étapes

### 1. Compiler (5 min)

```bash
cd starter/gateway-client
./gradlew build
```

Observez `OrgProfile` : pourquoi faut-il `overrideAuthority("peer0.org1.example.com")` alors qu’on se connecte à `localhost` ?

### 2. Identité et signataire (10 min)

Dans `Connections` :

- `newIdentity` : lire le certificat (premier fichier de `org.certDir()`) avec `Identities.readX509Certificate(reader)`
  et renvoyer `new X509Identity(org.mspId(), certificate)` ;
- `newSigner` : lire la clé privée (`org.keyDir()`) avec `Identities.readPrivateKey(reader)` et renvoyer
  `Signers.newPrivateKeySigner(privateKey)`.

Test :

```bash
./gradlew run --args="org1 list"
./gradlew run --args="org1 create a10 Imprimantes Org1MSP 800"
./gradlew run --args="org2 read a10"
```

> Le client ne contacte **qu’un seul** peer (celui de son org). C’est le service Gateway de ce peer qui
> collecte les endorsements nécessaires (ici Org1 **et** Org2) puis transmet à l’orderer.

### 3. Erreurs métier (5 min)

```bash
./gradlew run --args="org1 propose a10 Org2MSP"
./gradlew run --args="org1 execute a10"
```

Lisez la sortie de `App.step` : `EndorseException.getDetails()` donne, pour chaque peer, son adresse, son MSP ID et
le message du chaincode (`[NOT_ENOUGH_APPROVALS] …`). Rien n’a été écrit dans le registre : pourquoi ?

### 4. Scénario complet (15 min)

Complétez `runScenario()` : Org1 propose et approuve, Org1 tente d’exécuter (échec attendu), Org2 lit la demande
(`evaluate`), approuve et exécute, puis lecture de l’actif et de son historique.

```bash
./gradlew run
```

### 5. Événements chaincode (10 min)

Complétez le constructeur d’`EventListener` (`network.getChaincodeEvents(chaincodeName)` puis
`executor.execute(this::readEvents)`) et branchez-le dans le `try` de `runScenario()`.

Dans un second terminal :

```bash
./gradlew run --args="org2 listen"
```

Relancez le scénario : chaque `submit` produit un événement **après le commit du bloc**.

## Critères de réussite

- [ ] `./gradlew run` déroule le scénario ; l’exécution par Org1 seule échoue avec `NOT_ENOUGH_APPROVALS`.
- [ ] L’actif final appartient à `Org2MSP` et son historique contient au moins 2 versions.
- [ ] Les événements `TransferProposed`, `TransferApproved` (×2), `TransferExecuted` s’affichent avec leur numéro de bloc.
- [ ] Vous savez expliquer pourquoi `evaluate` ne crée aucun bloc.

## Pour aller plus loin

- Rejouer les événements depuis un bloc donné : `network.newChaincodeEventsRequest(name).startBlock(n).build().getEvents()`.
- Soumission asynchrone : `contract.newProposal("ApproveTransfer").addArguments(id).build().endorse().submitAsync()`,
  puis `commit.getStatus()` (numéro de bloc, code de validation).
- Créer un nouvel utilisateur `auditor` avec `fabric-ca-client register/enroll` sur la CA d’Org1 et vérifier qu’il
  peut lire mais aussi… approuver (pourquoi ? comment l’en empêcher avec un attribut `role=approver` et
  `ClientIdentity.assertAttributeValue`) ?
