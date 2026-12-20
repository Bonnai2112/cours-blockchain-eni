# TP12 – Lancer et explorer un réseau Hyperledger Fabric

**Durée** : 50 min (après 10 min de démo formateur)
**Modalité** : binôme

## Objectifs

- Démarrer le *test-network* de `fabric-samples` (2 organisations, 1 orderer Raft, CA Fabric) et créer un canal.
- Identifier chaque composant (peer, orderer, CA, conteneur de chaincode) et son rôle dans le flux *execute-order-validate*.
- Lire une identité X.509 et relier certificat ↔ organisation ↔ MSP ID.
- Dérouler à la main le **cycle de vie** d’un chaincode (package, install, approve, commit) et l’invoquer.

## Prérequis

- `../setup/check-env.sh j4` sans `[KO]` (Docker, Java 21, `~/fabric-samples` avec Fabric 3.1.5).
- Théorie du matin : peers, ordering service, canaux, MSP, endorsement.

## Étapes

### 1. Démarrer le réseau (5 min)

```bash
cd j4-fabric
./scripts/network-up.sh          # = network.sh up createChannel -c mychannel -ca
docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Ports}}'
```

Notez dans votre compte rendu les conteneurs lancés et leurs ports. Associez chacun à un rôle :
`orderer.example.com`, `peer0.org1.example.com`, `peer0.org2.example.com`, `ca_org1`, `ca_org2`, `ca_orderer`.

> Question : pourquoi chaque organisation a-t-elle **sa propre** autorité de certification ?

### 2. Explorer les identités (10 min)

```bash
cd ~/fabric-samples/test-network/organizations/peerOrganizations/org1.example.com
ls users/                                   # Admin@... et User1@...
openssl x509 -in users/User1@org1.example.com/msp/signcerts/cert.pem -noout -subject -issuer -dates
openssl x509 -in peers/peer0.org1.example.com/msp/signcerts/cert.pem -noout -subject
cat msp/config.yaml                         # NodeOUs : client / peer / admin / orderer
```

1. Relevez le champ `OU` du certificat de `User1` et de `peer0`. Quel mécanisme permet à Fabric de distinguer
   un **client** d’un **peer** de la même organisation ?
2. Qui a signé ces certificats (`issuer`) ?
3. Où se trouve la clé privée de `User1` ? Qui d’autre la connaît ?

### 3. Interroger le canal avec le CLI `peer` (10 min)

```bash
cd j4-fabric
source scripts/peer-env.sh org1
peer channel list
peer channel getinfo -c mychannel            # hauteur de la chaîne et hash du dernier bloc
osnadmin channel list -o localhost:7053 --ca-file "$ORDERER_CA" \
  --client-cert ~/fabric-samples/test-network/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/tls/server.crt \
  --client-key  ~/fabric-samples/test-network/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/tls/server.key
```

> Fabric 3 n’a plus de *system channel* : les canaux sont créés via l’API *channel participation* (`osnadmin`).

### 4. Déployer un chaincode d’exemple étape par étape (20 min)

On déploie le chaincode Java officiel `asset-transfer-basic` **à la main** pour voir chaque étape du cycle de vie.

```bash
export CC_SRC=~/fabric-samples/asset-transfer-basic/chaincode-java
(cd "$CC_SRC" && CHAINCODE_NAME=basic ./gradlew installDist)

# 4.1 Package (une seule fois, par n'importe quelle org)
peer lifecycle chaincode package basic.tar.gz --path "$CC_SRC/build/install/basic" --lang java --label basic_1.0

# 4.2 Install sur le peer de chaque org
source scripts/peer-env.sh org1 && peer lifecycle chaincode install basic.tar.gz
source scripts/peer-env.sh org2 && peer lifecycle chaincode install basic.tar.gz
export PACKAGE_ID=$(peer lifecycle chaincode calculatepackageid basic.tar.gz)

# 4.3 Approve : CHAQUE organisation approuve la même définition
for org in org1 org2; do
  source scripts/peer-env.sh $org
  peer lifecycle chaincode approveformyorg -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com \
    --tls --cafile "$ORDERER_CA" --channelID mychannel --name basic --version 1.0 \
    --package-id "$PACKAGE_ID" --sequence 1
  peer lifecycle chaincode checkcommitreadiness --channelID mychannel --name basic --version 1.0 --sequence 1 --output json
done

# 4.4 Commit (une seule fois, endossé par assez d'orgs pour satisfaire la politique LifecycleEndorsement)
peer lifecycle chaincode commit -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com \
  --tls --cafile "$ORDERER_CA" --channelID mychannel --name basic --version 1.0 --sequence 1 \
  --peerAddresses localhost:7051 --tlsRootCertFiles "$PEER0_ORG1_CA" \
  --peerAddresses localhost:9051 --tlsRootCertFiles "$PEER0_ORG2_CA"
peer lifecycle chaincode querycommitted --channelID mychannel --name basic
```

Invoquez-le puis lisez le résultat :

```bash
CC_NAME=basic cc_invoke '{"function":"InitLedger","Args":[]}'
CC_NAME=basic cc_query  '{"Args":["GetAllAssets"]}'
docker ps --filter name=dev-peer             # les conteneurs de chaincode lancés par les peers
```

1. Après `approveformyorg` par Org1 seulement, que renvoie `checkcommitreadiness` ? Pourquoi le `commit` échouerait-il ?
2. Aucune politique `--signature-policy` n’a été passée : quelle politique d’endossement s’applique ?
   (indice : `Endorsement` dans `configtx.yaml` → `MAJORITY Endorsement`)
3. Pourquoi y a-t-il **deux** conteneurs `dev-peer…` ?

### 5. (Facultatif) CouchDB

```bash
./scripts/down.sh && DB=couchdb ./scripts/network-up.sh
```

Ouvrez <http://localhost:5984/_utils> (admin / adminpw) : chaque base `mychannel_<chaincode>` contient le world state en JSON.

## Critères de réussite

- [ ] Le réseau tourne, `peer channel getinfo` renvoie une hauteur ≥ 1.
- [ ] Vous savez expliquer le rôle de chaque conteneur et l’origine du MSP ID `Org1MSP`.
- [ ] `basic` est committé (`querycommitted`) et `GetAllAssets` renvoie 6 actifs.
- [ ] Vous savez dire ce que fait chacune des 4 étapes du cycle de vie et **qui** doit l’exécuter.

## Pour aller plus loin

- `BFT=1 ./scripts/network-up.sh` : ordering service SmartBFT (Fabric 3), 4 orderers. Combien d’orderers peuvent
  être malveillants sans compromettre le canal ?
- `peer channel fetch newest bloc.pb -c mychannel` puis `configtxlator proto_decode --type common.Block --input bloc.pb`
  pour inspecter un bloc (en-tête, transactions, signatures des endosseurs).
- Lire `~/fabric-samples/test-network/configtx/configtx.yaml` : politiques `Readers`, `Writers`, `Admins`,
  `LifecycleEndorsement`, `Endorsement`.
