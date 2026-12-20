# Exemple : le chaincode asset-approval en TypeScript

Le TP13 se fait en **Java**. Ce dossier montre la **même logique** écrite en TypeScript avec
`fabric-contract-api`, pour deux raisons :

- beaucoup d'exemples officiels (fabric-samples) et d'évaluations utilisent Node/TypeScript ;
- les pièges de déterminisme ont la même cause dans les deux langages, seule l'API change.

| Piège | Java (TP13) | TypeScript (ce dossier) | À utiliser à la place |
|---|---|---|---|
| Horloge locale | `Instant.now()` | `new Date()` | Java : `ctx.getStub().getTxTimestamp()` · TS : `ctx.stub.getDateTimestamp()` ou `ctx.stub.getTxTimestamp()` |
| Aléatoire | `UUID.randomUUID()` | `crypto.randomUUID()`, `Math.random()` | `getTxId()` / `ctx.stub.getTxID()` |
| Ordre de sérialisation | `Map.of()` sérialisé | objet construit dans un ordre variable | `LinkedHashMap` · objet construit champ par champ, ou tri des clés |

Symptôme commun : la Gateway refuse la transaction avec
`ProposalResponsePayloads do not match` (les peers endosseurs n'ont pas produit les mêmes écritures),
ou un échec d'endossement quand la politique est `AND('Org1MSP.peer','Org2MSP.peer')`.

```bash
npm install
npm run build        # compile dans dist/
```

Pour le déployer sur le test-network à la place du chaincode Java :
`./network.sh deployCC -ccn asset-approval-ts -ccp <chemin vers ce dossier> -ccl typescript -ccep "AND('Org1MSP.peer','Org2MSP.peer')"`.
Ce déploiement n'est pas testé dans la préparation du cours : seule la compilation l'est.
