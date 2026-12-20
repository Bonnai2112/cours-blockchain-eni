# TP15 – Ethereum ou Fabric ? Même besoin, deux architectures

**Durée** : 45 min (25 min en groupe + 20 min de restitution)
**Modalité** : groupes de 3–4, chaque groupe rend une grille argumentée

## Objectifs

- Comparer le `MultiSigWallet` (Solidity, J2–J3) et `asset-approval` (Fabric, J4) sur **le même besoin métier** :
  « un transfert d’actif n’a lieu qu’après l’accord de deux parties ».
- Argumenter un choix d’architecture avec des critères explicites (gouvernance, confidentialité, finalité,
  coûts, sécurité, compétences), dans la continuité de l’atelier « blockchain ou pas ? » de J1.

## Prérequis

- Code de J2 (`MultiSigWallet`) et de J4 (`asset-approval`) sous les yeux.
- Notes de J3 sur les vulnérabilités (réentrance, contrôle d’accès…).

## Étapes

1. **(5 min)** Chaque groupe tire un **scénario client** :
   - A. Deux banques partenaires transfèrent la propriété de lots d’obligations tokenisées ; régulateur observateur.
   - B. Une DAO d’associations gère une trésorerie commune en stablecoins avec des donateurs du monde entier.
   - C. Un consortium de 5 industriels trace des pièces aéronautiques ; un transfert exige l’accord du vendeur et de l’acheteur.
   - D. Une start-up veut un « coffre partagé » entre cofondateurs pour des NFT de collection.
2. **(15 min)** Remplissez la grille ci-dessous pour **les deux** technologies (une phrase argumentée par case,
   avec un renvoi au code quand c’est possible : nom de fonction, de modifier, de politique…).
3. **(5 min)** Rédigez une recommandation pour votre scénario (3 phrases max) et les **conditions** qui la feraient changer.
4. **(20 min, collectif)** Restitution : 3 min par groupe, le formateur complète le corrigé au tableau.

## Grille à compléter

| # | Critère | Ethereum – `MultiSigWallet` | Fabric – `asset-approval` |
|---|---|---|---|
| 1 | Qui peut lire les données ? | | |
| 2 | Qui peut soumettre une transaction ? Comment est-il identifié ? | | |
| 3 | Comment est exprimé « 2 approbations » ? Où est-ce vérifié ? | | |
| 4 | Qui valide / ordonne les transactions ? Modèle de confiance | | |
| 5 | Finalité (quand le transfert est-il définitif ?) | | |
| 6 | Ordre d’exécution : *order-execute* ou *execute-order-validate* ? Conséquences | | |
| 7 | Coût d’une transaction, qui le paie ? | | |
| 8 | Confidentialité entre participants | | |
| 9 | Mise à jour du code (bug découvert en production) | | |
| 10 | Principales vulnérabilités à surveiller | | |
| 11 | Gouvernance : ajouter un participant | | |
| 12 | Outillage, langages, compétences de l’équipe | | |
| 13 | Interopérabilité / actif natif (crypto-monnaie, tokens) | | |

## Critères de réussite

- Chaque case contient un **argument** (pas un mot-clé) et, si possible, un renvoi au code ou à la configuration.
- La recommandation cite au moins deux critères décisifs pour le scénario et une condition de remise en cause.

## Pour aller plus loin

- Une 3ᵉ voie : chaîne EVM permissionnée (par ex. Hyperledger Besu en mode privé avec permissionnement). Qu’est-ce
  qu’elle reprend de chaque modèle ?
- Comment ancrer périodiquement un condensat (hash) de l’état Fabric sur une chaîne publique, et pourquoi le faire ?

---

## Corrigé (formateur)

| # | Critère | Ethereum – `MultiSigWallet` | Fabric – `asset-approval` |
|---|---|---|---|
| 1 | Lecture | Tout le monde : état, transactions et événements sont publics (même une variable `private` se lit hors chaîne). | Seuls les membres du canal (politique `Readers`). Les orgs hors canal ne voient rien ; collections privées pour aller plus finement. |
| 2 | Soumission / identité | N’importe quelle adresse peut envoyer une transaction ; le contrat filtre avec `onlyOwner` / `isOwner[msg.sender]` (pseudonyme : une clé = une adresse). | Seuls les clients disposant d’un certificat émis par une CA reconnue d’un MSP du canal (`Writers`). Le chaincode lit `ClientIdentity.getMSPID()` : identité **organisationnelle** réelle, révocable. |
| 3 | « 2 approbations » | Dans le code : `numConfirmations >= threshold` dans `executeTransaction`, `NotEnoughConfirmations(have, need)`. Une seule couche, logique applicative. | **Deux couches** : (a) métier – `ExecuteTransfer` exige `Org1MSP` et `Org2MSP` dans `approvals` ; (b) infrastructure – politique d’endossement `AND('Org1MSP.peer','Org2MSP.peer')` : chaque écriture doit être exécutée et signée par un peer de chaque org, vérifié à la validation. |
| 4 | Validation / confiance | Validateurs PoS ouverts et anonymes ; confiance dans le protocole et l’incitation économique (mise en jeu). | Ordering service opéré par des orgs connues (Raft = tolérance aux pannes ; SmartBFT en 3.x = tolérance à moins d’un tiers de nœuds malveillants) ; les peers des orgs valident les endorsements. Confiance contractuelle + cryptographique. |
| 5 | Finalité | Probabiliste puis économique : finalisation après ~2 epochs (de l’ordre de 13 min) sur le mainnet ; réorganisations possibles avant. | Déterministe : une fois le bloc committé (quelques secondes), pas de fork. |
| 6 | Modèle d’exécution | *Order-execute* : tous les nœuds rejouent séquentiellement ; le code doit être déterministe par construction (EVM). Risques : réentrance, front-running dans le mempool. | *Execute-order-validate* : exécution parallèle sur les endosseurs, puis ordre, puis contrôle MVCC. Le chaincode doit être déterministe (pas de `Map.of` sérialisé, pas d’horloge) ; conflits `MVCC_READ_CONFLICT` sur les clés « chaudes ». Pas de mempool public → pas de front-running au sens Ethereum. |
| 7 | Coût | Gas payé en ETH par l’émetteur de chaque transaction (confirmations comprises) ; coût variable avec la congestion. | Pas de gas ni de monnaie native ; coût = infrastructure (peers, orderers, CA) et exploitation par chaque org. |
| 8 | Confidentialité | Aucune par défaut (montants, adresses, `data` visibles). Nécessite chiffrement hors chaîne, L2 ou preuves à divulgation nulle. | Canaux + collections de données privées (seul un hash va dans le registre partagé), identités connues des seuls membres. Attention : tous les membres d’un canal lisent tout le registre du canal ; pour cacher une donnée à certains membres (par exemple des résultats avant une date), collection privée ou canal dédié. |
| 9 | Mise à jour du code | Contrat immuable ; sinon proxy (risques : collision de stockage, cf. J3) ou redéploiement + migration. | Cycle de vie : nouvelle version / séquence, approuvée par la majorité des orgs (`LifecycleEndorsement`) puis committée. Gouvernance intégrée mais pas d’« immutabilité du code » garantie aux utilisateurs. |
| 10 | Vulnérabilités | OWASP SC Top 10 : contrôle d’accès, réentrance (d’où `nonReentrant` + CEI), appels non vérifiés, DoS par gas, signature replay… | Non-déterminisme, contrôle d’accès oublié (tout membre du canal peut appeler toutes les fonctions), dépendances Java vulnérables, gestion des clés privées et des CA, conflits MVCC, politique d’endossement trop faible (`OR`). |
| 11 | Ajouter un participant | Ajouter un owner = transaction du contrat (si prévue) ; tout le monde peut déjà rejoindre le réseau. | Mise à jour de configuration du canal signée par les admins (politique `Admins` : majorité) + nouvelle CA/MSP ; éventuellement nouvelle politique d’endossement. Processus lourd mais maîtrisé. |
| 12 | Outillage / compétences | Solidity, Hardhat, viem/wagmi, MetaMask ; écosystème très riche ; compétences sécurité Solidity rares. | Java/Go/TypeScript, Docker, PKI, exploitation d’un réseau distribué ; compétences « entreprise » classiques, mais opérations plus complexes. |
| 13 | Actif natif / interopérabilité | ETH et tokens ERC-20/721 composables avec toute la DeFi ; liquidité. | Aucun actif natif ; les « tokens » sont des données métier ; l’interopérabilité passe par des ponts / API. |

**Recommandations attendues** (à argumenter, d’autres réponses sont acceptables si justifiées) :

- **A (banques)** → Fabric (ou EVM permissionné) : participants identifiés, confidentialité exigée, régulateur ajoutable
  comme org en lecture, finalité déterministe. Remise en cause : besoin de règlement en monnaie on-chain publique.
- **B (DAO internationale)** → Ethereum (ou L2) : participants ouverts et pseudonymes, actif natif (stablecoin),
  transparence voulue. Le MultiSigWallet audité (J3) répond directement au besoin.
- **C (consortium industriel)** → Fabric : 5 orgs connues, secrets industriels, politique d’endossement « vendeur ET acheteur »
  (endorsement basé sur l’état pour la rendre dynamique par actif).
- **D (cofondateurs + NFT)** → Ethereum : les NFT vivent déjà sur une chaîne publique ; un multisig éprouvé suffit.
  Un réseau Fabric serait disproportionné.

Message clé : **le besoin « 2 parties doivent approuver » s’implémente partout** ; ce qui décide, c’est
*qui* sont les parties (connues ou non), *qui* doit voir les données, et *qui* opère l’infrastructure.
