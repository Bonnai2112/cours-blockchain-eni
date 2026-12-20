# TP11 — Pipeline DevSecOps : aucun déploiement sans contrôles verts

| | |
|---|---|
| **Durée** | 30 min (+ 10 min « pour aller plus loin » en autonomie) |
| **Modalité** | binômes, sur un **fork** du dépôt de cours |
| **Fichier** | `.github/workflows/ci.yml` (racine du dépôt) |
| **Projets contrôlés** | `j2-hardhat-dapp/multisig/solution` et `j3-securite-devsecops/lab/solution` |

## Objectifs

- Lire un workflow GitHub Actions et identifier les **portes de qualité** (*quality gates*).
- Comprendre `needs:` : le job `deploy` ne démarre que si **tous** les contrôles réussissent.
- Démontrer le **blocage** d’un déploiement par une PR qui réintroduit une faille.
- Savoir trier une alerte Slither (vrai positif / faux positif justifié).

## Prérequis

- Compte GitHub, fork du dépôt de cours, onglet **Actions** activé sur le fork.
- TP9 compris (vous savez quelle ligne rend `SafeTokenVault` sûr).

## Le pipeline en un coup d’œil

```
 push / pull_request
        │
        ├── tests (matrice j2-multisig, j3-lab)
        │     npm ci → hardhat build → hardhat test (TS + fuzz + invariants)
        │     → hardhat test --coverage → seuil de couverture (lcov) → artefact
        │
        ├── slither (matrice j2-multisig, j3-lab)
        │     npm ci → hardhat clean → hardhat build --no-tests
        │     → crytic/slither-action@v0.4.2 (ignore-compile, fail-on: high)
        │
        └── deploy   needs: [tests, slither]
              push sur main + secrets → Ignition sur Sepolia (environnement « testnet »)
              sinon                   → Ignition SIMULÉ sur le réseau Hardhat en mémoire
```

## Étapes

### Étape 1 — Lire le workflow (5 min)

Ouvrez `.github/workflows/ci.yml` et répondez :

1. Quels événements déclenchent le pipeline ?
2. Pourquoi le job `slither` lance-t-il `hardhat clean` puis `hardhat build --no-tests` avant l’action ?
   (indice : `lab/README.md`, section Slither.)
3. Que se passe-t-il pour `deploy` si **un seul** des quatre jobs de la matrice échoue ?
4. Pourquoi ne déploie-t-on que `contracts/fixed` et `multisig` (voir `ignition/modules/SecureLab.ts`) ?

### Étape 2 — Premier passage au vert (5 min)

1. Sur votre fork : **Actions** → *CI DevSecOps* → **Run workflow** (ou poussez un commit anodin sur `main`).
2. Attendez la fin : 2 × `tests`, 2 × `slither`, puis `deploy` (en mode simulation, sans secrets).
3. Ouvrez le job `deploy` : retrouvez le message `Déploiement SIMULÉ` et les adresses Ignition.
4. Téléchargez l’artefact `coverage-j3-lab` et ouvrez `html/index.html`.

### Étape 3 — Protéger `main` (5 min)

**Settings → Branches → Add branch ruleset** (ou *branch protection rule*) sur `main` :

- *Require a pull request before merging* ;
- *Require status checks to pass* : cochez les 4 contrôles (`Tests & couverture (…)`, `Slither (…)`).

Ainsi, même un administrateur pressé ne peut plus fusionner une PR rouge.

### Étape 4 — Démontrer le blocage par une PR fautive (10 min)

1. Créez une branche : `git switch -c regression/unchecked-transfer`.
2. Dans `j3-securite-devsecops/lab/solution/contracts/fixed/SafeTokenVault.sol`, **réintroduisez la faille** :

   ```diff
   -        token.safeTransferFrom(msg.sender, address(this), amount);
   +        token.transferFrom(msg.sender, address(this), amount);
   ```

3. Poussez et ouvrez une PR vers `main` **de votre fork**.
4. Observez :
   - `Tests & couverture (j3-lab)` : **rouge** — le test `correctif : SafeERC20 transforme le false en revert` échoue ;
   - `Slither (j3-lab)` : **rouge** — détecteur `unchecked-transfer` (High) sur `SafeTokenVault.deposit` ;
   - `deploy` : **skipped** (gris) — il n’a même pas démarré ;
   - le bouton *Merge* est bloqué par la règle de l’étape 3.
5. Faites une capture d’écran de la PR : elle sert à la restitution.

> Variante à tester (5 min) : réintroduisez plutôt l’arrondi vers le bas dans
> `SafeShareVault.withdraw` (`Math.Rounding.Floor`). **Slither reste vert** ; ce sont les tests
> (`rounding.ts`, `ShareVault.fuzz.t.sol`) qui bloquent. Moralité : aucun outil seul ne suffit.

### Étape 5 — Trier une alerte (5 min)

Dans `SafeVoucherVault.sol`, repérez le commentaire `// slither-disable-next-line arbitrary-send-eth`.

- Pourquoi est-ce un **faux positif** ici ?
- Quelles conditions doit remplir un tel commentaire pour être acceptable en revue de code ?
  (justification écrite, portée d’une seule ligne, relu par un pair, jamais pour faire passer un vrai High.)

## Déploiement réel sur testnet (facultatif, formateur)

1. **Settings → Environments → New environment** : `testnet` ; ajoutez des *required reviewers*.
2. **Secrets** de l’environnement : `SEPOLIA_RPC_URL`, `SEPOLIA_PRIVATE_KEY` (compte de test dédié, jamais un compte personnel).
3. Remplacez les adresses de `lab/solution/ignition/parameters.testnet.json` par trois adresses que vous contrôlez.
4. Un push sur `main` déclenche alors : contrôles verts → approbation manuelle → déploiement Sepolia.

## Critères de réussite

- [ ] Un run complet vert sur `main` du fork, avec `deploy` exécuté (simulation).
- [ ] Une PR fautive où `deploy` est **skipped** et où la fusion est bloquée.
- [ ] Vous savez dire quel contrôle a détecté quoi (tests vs Slither) et pourquoi.

## Pour aller plus loin

- Ajoutez `sarif: results.sarif` à l’action Slither et publiez le résultat avec
  `github/codeql-action/upload-sarif` (permission `security-events: write`) : les alertes apparaissent dans l’onglet *Security*.
- Ajoutez un job `typecheck` (`npx tsc --noEmit`) et un job `npm audit --audit-level=high`.
- Fixez les actions tierces par **SHA de commit** plutôt que par tag (chaîne d’approvisionnement).
- Lancez les invariants avec un profil `ci` plus exigeant (`ci.invariant.runs = 256`) seulement sur `main`.
