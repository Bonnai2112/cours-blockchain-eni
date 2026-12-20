# TP13 – Chaincode Java `asset-approval` : un « multisig » entre organisations

**Durée** : 1 h 30
**Modalité** : binôme (un poste code, un poste réseau, on alterne)
**Code** : `starter/asset-approval-chaincode` (à compléter) – corrigé dans `solution/asset-approval-chaincode`

## Contexte

En J2 vous avez écrit un `MultiSigWallet` Solidity : une transaction proposée n’est exécutée qu’après
`threshold` confirmations d’`owners`. On traduit ce besoin dans Fabric :

| MultiSigWallet (Ethereum) | asset-approval (Fabric) |
|---|---|
| `owners` (adresses) | organisations membres `Org1MSP`, `Org2MSP` |
| `threshold` | approbation de **Org1 ET Org2** |
| `submitTransaction(to, value, data)` | `ProposeTransfer(assetId, newOwner)` |
| `confirmTransaction(txId)` | `ApproveTransfer(assetId)` – une approbation **par organisation** (MSP ID du client) |
| `revokeConfirmation(txId)` | `RevokeApproval(assetId)` |
| `executeTransaction(txId)` | `ExecuteTransfer(assetId)` |
| `modifier onlyOwner` / `NotOwner()` | `ClientIdentity.getMSPID()` / `ORG_NOT_AUTHORIZED` |
| custom errors (`NotEnoughConfirmations`…) | `ChaincodeException` + code d’erreur (`NOT_ENOUGH_APPROVALS`…) |
| events `SubmitTransaction`, `ConfirmTransaction`… | `ctx.getStub().setEvent("TransferProposed", …)` |

## Objectifs

- Écrire un contrat avec `fabric-contract-api-java` (`@Contract`, `@Default`, `@Transaction`, `Context`).
- Contrôler l’accès avec l’identité X.509 du client (`ClientIdentity`).
- Gérer erreurs (`ChaincodeException`), événements, clés composites et historique (`getHistoryForKey`).
- Respecter le **déterminisme** exigé par l’endorsement sur plusieurs peers.
- Tester sans réseau (JUnit 5 + Mockito), puis déployer avec la politique `AND('Org1MSP.peer','Org2MSP.peer')`.

## Prérequis

- TP12 terminé (réseau démarré, `scripts/peer-env.sh` compris).
- Java 21 ; IDE avec support Gradle (IntelliJ IDEA ou VS Code + Extension Pack for Java).

## Ce qui est fourni

```
starter/asset-approval-chaincode/
├── build.gradle / settings.gradle / gradlew   shim 2.5.11, Gson, JUnit 5, Mockito
└── src/main/java/fr/eni/fabric/assetapproval/
    ├── Asset.java                 record : assetId, description, owner, appraisedValue
    ├── TransferRequest.java       record : demande en attente + approbations (triées)
    ├── AssetApprovalError.java    codes d'erreur
    └── AssetApprovalContract.java CreateAsset, ReadAsset, GetAllAssets déjà écrits ; le reste en TODO
└── src/test/java/…                21 tests JUnit 5 (FakeLedger = world state en mémoire mocké)
```

## Étapes

### 1. Lire le code fourni et lancer les tests (10 min)

```bash
cd starter/asset-approval-chaincode
./gradlew test
```

19 tests sur 21 échouent : c’est normal. Lisez `CreateAsset` et `FakeLedger` : comment le test simule-t-il
« le client appartient à Org1 » ?

### 2. Contrôle d’accès par organisation (10 min)

Complétez `requireMemberOrg` : lisez le MSP ID avec `ctx.getClientIdentity().getMSPID()`, levez
`error(AssetApprovalError.ORG_NOT_AUTHORIZED, …)` s’il n’est pas dans `MEMBER_ORGS`.
Les tests du bloc `CreateAsset / ReadAsset` doivent passer.

> Le MSP ID est extrait du certificat qui a **signé** la proposition : il est impossible de « se faire passer »
> pour Org2 sans sa clé privée. C’est l’équivalent de `msg.sender`… mais au niveau organisation.

### 3. `ProposeTransfer` (15 min)

Suivez les commentaires TODO. Points d’attention :
- la demande est stockée sous `transferKey(assetId)` (clé **composite**, invisible pour `getStateByRange`) ;
- `txId` vient de `ctx.getStub().getTxId()` – **jamais** de `UUID.randomUUID()` ni `Instant.now()`.

### 4. `ApproveTransfer` et `RevokeApproval` (15 min)

Une approbation par organisation : `ALREADY_APPROVED` si l’org a déjà approuvé, `NOT_APPROVED` si elle révoque
sans avoir approuvé. Utilisez `withApproval` / `withoutApproval` du record.

### 5. `ExecuteTransfer` (15 min)

Refusez avec `NOT_ENOUGH_APPROVALS` tant que **chaque** org de `REQUIRED_APPROVALS` n’a pas approuvé
(le message doit citer les orgs manquantes). Sinon : changer le propriétaire, supprimer la demande (`delState`),
émettre `TransferExecuted`.

### 6. `GetAssetHistory` (10 min)

Parcourez `ctx.getStub().getHistoryForKey(assetId)` dans un *try-with-resources* et renvoyez un tableau JSON
`{txId, timestamp, isDelete, value}`. `./gradlew test` doit être entièrement vert.

### 7. Déployer et invoquer sur le réseau (15 min)

```bash
cd ../..                                # j4-fabric/
CC_SRC=starter ./scripts/deploy-cc.sh   # package / install / approve x2 / commit avec AND(Org1, Org2)
source scripts/peer-env.sh org1
peer lifecycle chaincode querycommitted -C mychannel -n asset-approval   # vérifier la politique
cc_invoke '{"function":"CreateAsset","Args":["a1","Serveurs","Org1MSP","15000"]}'
cc_invoke '{"function":"ProposeTransfer","Args":["a1","Org2MSP"]}'
cc_invoke '{"function":"ApproveTransfer","Args":["a1"]}'
cc_invoke '{"function":"ExecuteTransfer","Args":["a1"]}'      # doit échouer : NOT_ENOUGH_APPROVALS
source scripts/peer-env.sh org2
cc_invoke '{"function":"ApproveTransfer","Args":["a1"]}'
cc_invoke '{"function":"ExecuteTransfer","Args":["a1"]}'
cc_query  '{"function":"GetAssetHistory","Args":["a1"]}'
```

Puis faites l’expérience suivante et expliquez le résultat :

```bash
# Invoke endossé par le SEUL peer d'Org1
peer chaincode invoke -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com --tls --cafile "$ORDERER_CA" \
  -C mychannel -n asset-approval --peerAddresses localhost:7051 --tlsRootCertFiles "$PEER0_ORG1_CA" \
  --waitForEvent -c '{"function":"CreateAsset","Args":["a2","x","Org1MSP","1"]}'
cc_query '{"function":"AssetExists","Args":["a2"]}'
```

> Attendu : la transaction est ordonnée mais marquée **`ENDORSEMENT_POLICY_FAILURE`** à la validation ; `a2` n’existe pas.

Pour redéployer après une modification : `CC_SRC=starter CC_VERSION=1.1 CC_SEQUENCE=2 ./scripts/deploy-cc.sh`.

## Critères de réussite

- [ ] `./gradlew test` : 21 tests verts.
- [ ] Le chaincode est committé avec `AND('Org1MSP.peer','Org2MSP.peer')`.
- [ ] Le scénario « Org1 seule ne peut pas exécuter, Org1 + Org2 peuvent » fonctionne sur le réseau.
- [ ] Vous savez expliquer la différence entre **approbation métier** (MSP ID du client, dans le chaincode) et
      **politique d’endossement** (signatures des peers, vérifiée à la validation).

## Pièges classiques

- `Map.of(...)`, `HashMap`, `Set.of(...)` sérialisés en JSON : ordre d’itération non garanti → JSON différent
  d’un peer à l’autre → transaction invalidée. Utiliser `LinkedHashMap`, `TreeSet`, listes triées.
- `Instant.now()`, `Math.random()`, appels HTTP : interdits. Utiliser `ctx.getStub().getTxTimestamp()` / `getTxId()`.
- Lire puis écrire la même clé dans deux transactions du même bloc → `MVCC_READ_CONFLICT` pour la seconde.
- Le nom du projet Gradle doit égaler le nom du chaincode (`settings.gradle`) : `packageCC.sh` empaquette
  `build/install/<nom>`.

## Pour aller plus loin

- **Endorsement basé sur l’état** (*state-based endorsement*) : exiger, pour la clé d’un actif, la signature du
  peer de l’organisation propriétaire (`org.hyperledger.fabric.shim.ext.sbe`).
- **Collections de données privées** : stocker `appraisedValue` dans une collection visible des seules orgs concernées
  (`-cccg` de `network.sh`).
- Ajouter une échéance : une demande expire après N heures (en se basant sur `getTxTimestamp()`).
- Passer à N organisations avec un seuil configurable (`threshold` comme le MultiSigWallet).
