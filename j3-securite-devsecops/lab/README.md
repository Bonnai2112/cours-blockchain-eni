# Labo J3 — Sécurité des smart contracts & DevSecOps

Un **seul projet Hardhat 3** (Solidity 0.8.28, viem, `node:test`, tests Solidity avec forge-std,
OpenZeppelin 5.6) décliné en deux dossiers :

| Dossier | Pour qui | Contenu |
|---|---|---|
| `starter/` | apprenants | contrats vulnérables complets, **squelettes** d’attaque et de correctif avec `TODO`, tests qui servent de critères de réussite (≈ 20 rouges au départ) |
| `solution/` | formateur, CI | tout est complété : 37 tests verts, Slither vert, déploiement Ignition |

Pourquoi deux dossiers plutôt que des fichiers `*_solution` ? Les tests importent les contrats
**par leur nom** (`viem.deployContract("SafeBank")`) : avoir deux projets identiques à la
complétion près permet de garder exactement les mêmes tests et de faire `diff -r starter solution`
pour voir le corrigé d’un coup d’œil.

## Arborescence

```
contracts/
  vulnerable/   cibles VOLONTAIREMENT vulnérables (ne pas modifier)
  attackers/    contrats d'attaque (TODO dans le starter)
  fixed/        versions corrigées (copies vulnérables + TODO dans le starter)
  mocks/        jetons de test, AMM simplifié, flux de prix, proxy ERC-1967
  multisig/     MultiSigWallet du fil rouge (copie de J2) — cible des invariants
test/
  exploits/*.ts           un fichier par faille : « exploit OK sur vulnérable » + « exploit KO sur corrigé »
  *.t.sol                 tests Solidity : fuzz et invariants (TP10)
ignition/modules/SecureLab.ts   déploiement des seuls contrats corrigés (job `deploy` de la CI)
slither.config.json     configuration CI : analyse fixed/ + multisig/, échec sur HIGH
slither.audit.json      configuration d'audit (TP9) : analyse vulnerable/, n'échoue jamais
```

## Correspondance failles ↔ fichiers ↔ OWASP ↔ LearnEth

| Faille | OWASP SC Top 10 2026 | Vulnérable | Attaque | Corrigé | Test | Atelier LearnEth (Remix) pour revoir |
|---|---|---|---|---|---|---|
| Réentrance | SC08 | `VulnerableBank` | `ReentrancyAttacker` | `SafeBank` (CEI + `nonReentrant`) | `reentrancy.ts`, `SafeBank.invariants.t.sol` | *Reentrancy Attack* |
| Initialiseur non protégé + upgrade ouvert | SC01, SC10 | `VulnerableTreasury` (UUPS) | test direct | `FixedTreasury` (`initializer`, `_disableInitializers`, `onlyOwner`) | `access-control.ts` | *Access Control Exploit* |
| Authentification par `tx.origin` | SC01 | `TxOriginWallet` | `PhishingAirdrop` | `SafeWallet` (`msg.sender`) | `tx-origin.ts` | *tx.origin Phishing Attack* |
| Valeur de retour ignorée | SC06 | `VulnerableTokenVault` | test direct (+ `LegacyToken`) | `SafeTokenVault` (`SafeERC20`) | `unchecked-call.ts` | *Unchecked Low-Level Calls* |
| Oracle = prix spot d’un AMM | SC03 (SC04 avec flash loan) | `VulnerableLending` | `OracleAttacker` | `SafeLending` (flux externe + fraîcheur) | `oracle-manipulation.ts` | *Oracle Manipulation* |
| Sens d’arrondi | SC07 | `VulnerableShareVault` | `RoundingAttacker` | `SafeShareVault` (`Math.mulDiv` + `Ceil`) | `rounding.ts`, `ShareVault.fuzz.t.sol` | *Rounding Direction Exploit* |
| Rejeu de signature | SC01/SC02 (autorisation, logique) | `VulnerableVoucherVault` | test direct | `SafeVoucherVault` (EIP-712, nonce, deadline) | `signature-replay.ts` | *Signature Replay* |
| Front-running / MEV (démo) | SC02 | `HashBounty` | test (mempool) | `CommitRevealBounty` | `frontrun.ts` | *Front-running* |
| Collision de storage (démo) | SC10 | `NaiveProxy` + `LogicV1` | `ProxyHijacker` | proxy ERC-1967 d’OZ | `proxy-storage-collision.ts` | *All about Proxy Contracts* |
| Phishing par `approve` (démo) | SC01 (autorisation donnée par l’utilisateur) | aucun : le jeton `MockERC20` est sain | `ApprovalDrainer` | révocation `approve(spender, 0)`, montant exact | `approve-phishing.ts` | – |
| DoS par remboursement « push » (bonus) | SC02/SC06 | `KingOfTheHill` | `GriefingKing` | `PullPaymentKing` | `dos.ts` | *Denial of Service* |

Les ateliers LearnEth se trouvent dans Remix (plugin LearnEth, déjà utilisé en J1) ; le code
de ce labo est une réécriture indépendante, pas une copie.

## Commandes

```bash
cd starter            # ou solution
npm ci
npx hardhat test                                       # tout (TS + Solidity)
npx hardhat test nodejs test/exploits/reentrancy.ts    # une faille
npx hardhat test solidity                              # fuzz & invariants
npx hardhat test --coverage                            # rapport : coverage/html/index.html
npm run deploy:local                                   # Ignition sur le réseau en mémoire
```

### Slither (analyse statique)

```bash
python3 -m pip install --user slither-analyzer   # ou : pipx install slither-analyzer
npm run slither:audit   # TP9 : alertes sur contracts/vulnerable (n'échoue pas)
npm run slither         # CI  : contracts/fixed + multisig, code retour ≠ 0 si HIGH
```

Les scripts font `hardhat clean && hardhat build --no-tests` avant `slither . --ignore-compile` :
Hardhat 3 compile aussi les `*.t.sol` de `test/` et crytic-compile 0.4.x ne sait résoudre que les
sources situées sous `contracts/`. Sans ce nettoyage, Slither s’arrête sur
`Unknown file: project/test/...`.

Résultat de référence (Slither 0.11.6, décembre 2026) :
- `slither:audit` signale en **High** `reentrancy-eth` (VulnerableBank), `unchecked-transfer`
  (VulnerableTokenVault), `arbitrary-send-eth` (TxOriginWallet, VulnerableVoucherVault, HashBounty)
  et en **Medium** `tx-origin`. Il ne voit **ni** l’oracle manipulable, **ni** le sens d’arrondi,
  **ni** l’initialiseur non protégé, **ni** la collision de storage, **ni** le rejeu de signature :
  d’où les tests d’exploit et les invariants. Vérifié aussi : une fonction `mint` sans `onlyRole` et une
  clôture rejouable donnent « 0 result(s) found », même avec `--fail-medium`. 0 alerte ne prouve pas
  qu’un contrat est sûr.
- `slither` (config CI) : 0 High (un faux positif `arbitrary-send-eth` est trié dans
  `SafeVoucherVault` par un commentaire `slither-disable-next-line` justifié), quelques Medium/Low
  à discuter en restitution.

### Salle derrière un proxy filtrant

Si `binaries.soliditylang.org` est bloqué (erreur `HHE905`), utiliser le compilateur JavaScript
publié sur npm :

```bash
npm i --no-save solc@0.8.28
SOLC_PATH=node_modules/solc/soljson.js npx hardhat test
```

(`hardhat.config.ts` lit la variable `SOLC_PATH` ; option `path` de la configuration du compilateur.)
