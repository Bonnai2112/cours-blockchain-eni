# TP10 — Fuzzing et invariants avec Hardhat 3

| | |
|---|---|
| **Durée** | 45 min |
| **Modalité** | binômes |
| **Projet** | `j3-securite-devsecops/lab/starter/` (suite du TP9) |
| **Fichiers** | `test/SafeBank.invariants.t.sol` (exemple complet), `test/ShareVault.fuzz.t.sol`, `test/MultiSigWallet.invariants.t.sol` |

## Objectifs

- Distinguer **test unitaire** (un scénario), **test fuzz** (une propriété, des entrées aléatoires)
  et **test d’invariant** (une propriété vraie après **toute** séquence d’appels).
- Écrire un *handler* qui guide le fuzzer et des **variables fantômes** (*ghost variables*).
- Exprimer les invariants du **MultiSigWallet** du fil rouge.
- Vérifier qu’un invariant **attrape** vraiment un bug (test de mutation manuel).

## Prérequis

- TP9 terminé au moins jusqu’à l’étape 4 (`SafeBank` corrigé) et l’étape 9 (`SafeShareVault`).
- Rappels Solidity tests (J2) : fichiers `*.t.sol`, `import {Test} from "forge-std/Test.sol"`,
  fonctions `test…`, cheatcodes `vm.prank`, `vm.deal`, `vm.expectRevert`.
- Dans ce projet, les tests Solidity sont dans `test/` (`paths.tests.solidity` dans `hardhat.config.ts`).

## Rappels Hardhat 3

- Une fonction `testFuzz_x(uint256 a, …)` reçoit des entrées aléatoires (256 exécutions par défaut).
  `bound(x, min, max)` ramène une entrée dans un intervalle ; `vm.assume(cond)` rejette une entrée.
- Une fonction `invariant_x()` est vérifiée après chaque appel d’une séquence aléatoire sur les
  contrats ciblés (`targetContract(address(handler))`).
- Réglages **inline** au-dessus d’un contrat ou d’une fonction :
  `/// hardhat-config: invariant.runs = 64`, `/// hardhat-config: invariant.depth = 64`,
  `/// hardhat-config: fuzz.runs = 1000`.

## Étapes

### Étape 1 — Lire l’exemple complet (5 min)

```bash
npx hardhat test solidity test/SafeBank.invariants.t.sol
```

Repérez dans le fichier : le *handler* (`deposit`, `withdraw`), les acteurs, la variable fantôme
`ghostTotal`, l’invariant de **solvabilité** et le test fuzz `testFuzz_depositWithdrawRoundTrip`.

### Étape 2 — Propriétés d’arrondi du coffre (10 min)

Dans `test/ShareVault.fuzz.t.sol` :

1. Complétez `testFuzz_withdrawBurnsEnoughShares` : la valeur des parts brûlées couvre les actifs
   retirés, soit `burned * totalAssetsBefore >= amount * totalSharesBefore`.
2. Complétez `testFuzz_noFreeMoney` : après dépôt puis retrait total, `USER` n’a jamais plus que sa mise.
3. `npx hardhat test solidity test/ShareVault.fuzz.t.sol` → vert sur `SafeShareVault`.

### Étape 3 — Faire échouer la propriété (5 min)

Dans `setUp()`, remplacez `new SafeShareVault(asset)` par `new VulnerableShareVault(asset)` et relancez.

- Lisez le **contre-exemple** (`Counterexample: … args: …`) : quelles valeurs le fuzzer a-t-il trouvées ?
- Pourquoi `testFuzz_noFreeMoney` reste-t-il vert alors que le coffre est vulnérable ?
  (indice : un seul retrait ; l’exploit du TP9 en enchaîne cinquante → c’est le rôle d’un **invariant**.)

Remettez `SafeShareVault` avant de continuer.

### Étape 4 — Invariants du MultiSigWallet (15 min)

`test/MultiSigWallet.invariants.t.sol` contient un *handler* complet (`deposit`, `submit`,
`confirm`, `revoke`, `execute`) qui tient trois variables fantômes. Complétez les invariants issus
de la spécification du fil rouge :

| Invariant | À écrire |
|---|---|
| INV-1 « jamais exécutée sans `threshold` confirmations » | `ghostExecutedBelowThreshold == 0` et, pour chaque transaction exécutée, `numConfirmations >= threshold` |
| INV-2 « solde = dépôts − exécutés » | `address(wallet).balance == ghostDeposited - ghostExecutedValue` (et le destinataire a reçu `ghostExecutedValue`) |
| INV-3 « compteur cohérent » | pour chaque transaction, `numConfirmations` = nombre de propriétaires avec `isConfirmed[txId][owner]` |
| INV-4 « configuration stable » | déjà écrit : 3 propriétaires, seuil 2 |

```bash
npx hardhat test solidity test/MultiSigWallet.invariants.t.sol
```

### Étape 5 — Test de mutation (10 min)

Un invariant qui ne peut pas échouer ne sert à rien. Introduisez **un** bug à la fois dans
`contracts/multisig/MultiSigWallet.sol`, relancez, puis annulez (`git checkout -- contracts/multisig`) :

1. `if (txn.numConfirmations + 1 < threshold)` dans `executeTransaction` → quel invariant casse ?
2. Supprimez `transactions[txId].numConfirmations -= 1;` dans `revokeConfirmation` → quel invariant casse ?
3. Supprimez le modificateur `notExecuted(txId)` de `executeTransaction` → est-ce détecté ? Si non,
   écrivez l’invariant manquant (INV-5 : une transaction n’est exécutée qu’une fois ; indice : compter
   les exécutions réussies par `txId` dans le handler).

## Critères de réussite

- [ ] `npx hardhat test solidity` : 9 tests verts (ou plus si vous avez ajouté INV-5).
- [ ] Vous avez observé au moins un contre-exemple (étape 3) et su l’expliquer.
- [ ] Chaque mutation de l’étape 5 fait échouer au moins un invariant (après ajout d’INV-5 si nécessaire).
- [ ] Vous savez dire pourquoi la cible du fuzzer est le *handler* et non le wallet directement.

## Pour aller plus loin

- Augmentez `invariant.depth` à 256 et mesurez le temps ; à quel moment le coût devient-il gênant en CI ?
  (Hardhat 3 propose des **profils de test** : `ci.fuzz.runs = …`.)
- Écrivez l’invariant « la somme des parts = `totalShares` » pour `SafeShareVault` avec un handler à plusieurs acteurs.
- **Echidna** (Trail of Bits) : mêmes idées, propriétés `echidna_…` retournant `bool`, très efficace
  pour les séquences longues. **Foundry** (`forge test`) : syntaxe quasi identique à ce TP.
  Les deux sont présentés en cours mais hors périmètre du TP.
