# TP6 – Tester le MultiSigWallet : TypeScript (viem + `node:test`) et Solidity (dont fuzz)

| | |
|---|---|
| **Durée** | 55 min |
| **Module** | 2 – Développement de smart contracts |
| **Point de départ** | votre projet du TP5 (`multisig/starter/`) |
| **Corrigé** | `multisig/solution/test/MultiSigWallet.ts`, `multisig/solution/test/MultiSigWallet.t.sol` |

## Objectifs

- Écrire des **tests d'intégration TypeScript** avec le lanceur natif `node:test`, viem et les assertions `viem.assertions` de Hardhat.
- Écrire des **tests unitaires Solidity** (style Foundry, `forge-std`) exécutés par Hardhat 3, avec *cheatcodes* (`vm.prank`, `vm.expectRevert`, `vm.deal`…).
- Écrire un **test fuzz** simple et comprendre `bound` / `vm.assume`.
- Mesurer la **couverture** de code.

## Prérequis

- TP5 terminé (le contrat compile, les 2 tests fournis passent).
- Bases de `async/await` et de `bigint` (`1n`, `parseEther("1")`).

## Repères

| Besoin | TypeScript (`test/*.ts`) | Solidity (`test/*.t.sol`) |
|---|---|---|
| Nouvelle chaîne isolée | `const { viem, networkHelpers } = await network.create()` | `setUp()` avant chaque test |
| Changer d'expéditeur | `{ account: bob.account }` | `vm.prank(bob)` |
| Attendre un revert | `viem.assertions.revertWithCustomErrorWithArgs(promesse, contrat, "Nom", [args])` | `vm.expectRevert(abi.encodeWithSelector(C.Nom.selector, args))` |
| Attendre un événement | `viem.assertions.emitWithArgs(promesse, contrat, "Event", [args])` | `vm.expectEmit(...)` puis `emit C.Event(...)` |
| Soldes | `viem.assertions.balancesHaveChanged(promesse, [{ address, amount }])` | `addr.balance` |
| Fixture / état | `networkHelpers.loadFixture(fonctionNommée)` | `setUp()` |

> Passez la promesse **non attendue** (`wallet.write.x(...)`, sans `await`) aux assertions `viem.assertions.*`.

## Étapes

### 1. Lancer les tests existants (5 min)

```bash
npx hardhat test              # Solidity puis node:test
npx hardhat test solidity     # uniquement les .t.sol
npx hardhat test nodejs       # uniquement les .ts
```

Lisez `test/MultiSigWallet.ts` : la fixture `deployWalletFixture` déploie le contrat avec 3 propriétaires, un seuil de 2, et y dépose 10 ETH.

### 2. Tests TypeScript (25 min) – `TODO a` à `TODO h`

Écrivez au moins un test par ligne :

1. **Constructeur** : `InvalidThreshold` (seuil 0 et 4), `InvalidOwner` (adresse zéro), `DuplicateOwner` avec l'adresse en argument. Astuce : un déploiement qui échoue se teste comme un appel ; il faut un contrat déjà déployé pour fournir l'ABI des erreurs.
2. **Dépôt** : `emitWithArgs(mallory.sendTransaction({ to: wallet.address, value }), wallet, "Deposit", [...])`.
3. **Soumission** : événement `SubmitTransaction` + lecture de `getTransaction([0n])`.
4. **Confirmation / révocation** : double confirmation → `TxAlreadyConfirmed(0)` ; révocation sans confirmation → `TxNotConfirmed(0)`.
5. **Seuil non atteint** : `NotEnoughConfirmations(1, 2)`.
6. **Exécution** : après 2 confirmations, `balancesHaveChanged` (le wallet perd `value`, le destinataire la gagne) ; ré-exécution → `TxAlreadyExecuted`.
7. **Appel de contrat** : `data = encodeFunctionData({ abi: target.abi, functionName: "setValue", args: [123n] })` puis vérifier `target.read.value()`.
8. **Échec de l'appel** : cible `alwaysReverts` → `TxFailed(0)` et `executed` reste `false` (le revert annule tout).

Comparez les adresses avec `getAddress(...)` (forme *checksum*).

### 3. Tests Solidity (10 min) – `TODO A` à `TODO C`

Dans `test/MultiSigWallet.t.sol` : scénario complet avec `vm.prank`, puis `vm.expectRevert(MultiSigWallet.NotOwner.selector)` et `vm.expectRevert(abi.encodeWithSelector(MultiSigWallet.NotEnoughConfirmations.selector, 1, 2))`.

### 4. Test fuzz (10 min) – `TODO D`

```solidity
function testFuzz_ExecuteTransfersExactAmount(address to, uint256 amount) public {
    amount = bound(amount, 0, address(wallet).balance);
    vm.assume(to.code.length == 0 && uint160(to) > 0x1000 && to != address(wallet));
    assumeNotForgeAddress(to);
    // soumettre, 2 confirmations, exécuter… puis vérifier les soldes
}
```

Hardhat exécute la fonction avec de nombreuses entrées aléatoires (256 par défaut) et affiche `(runs: 256)`.
Question : pourquoi exclure les adresses qui ont du code ou les précompilés ?

### 5. Couverture (5 min)

```bash
npx hardhat test --coverage
```

Ouvrez `coverage/html/index.html`. Visez **100 % des lignes** de `MultiSigWallet.sol` : quelle branche manque-t-il ?

## Critères de réussite

- [ ] `npx hardhat test` : tous les tests passent, dont au moins **1 test fuzz**.
- [ ] Chaque *custom error* de la spécification est déclenchée par au moins un test.
- [ ] Les 5 événements sont vérifiés avec leurs arguments.
- [ ] Couverture de lignes de `MultiSigWallet.sol` ≥ 95 %.

## Pour aller plus loin

- `TODO i` : test de réentrance avec `contracts/mocks/ReentrantOwner.sol` (l'attaquant est propriétaire et tente de ré-exécuter dans `receive()`). Que se passe-t-il si vous retirez `nonReentrant` **et** placez `executed = true` après l'appel ? (Ce sera le point de départ de J3.)
- Fuzz sur `revokeConfirmation` : pour toute suite de confirm/revoke, `numConfirmations` = nombre d'owners ayant `isConfirmed == true` (premier invariant, repris en J3).
- `npx hardhat test --gas-stats` : quelle fonction coûte le plus cher ? Pourquoi ?
