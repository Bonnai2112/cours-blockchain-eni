# Corrigé TP3 – Remix + LearnEth

> Les solutions officielles sont disponibles dans LearnEth (bouton *Show answer*). Ce document donne, pour le formateur, **les points à vérifier** et des **pistes de solution rédigées pour ce cours**, sans reprendre le contenu du tutoriel.

## Problèmes fréquents de mise en place

| Symptôme | Cause probable | Solution |
|---|---|---|
| La liste des tutoriels LearnEth ne se charge pas | limite de requêtes GitHub (beaucoup d’apprenants derrière la même IP) | jeton GitHub dans *Remix → Settings → GitHub credentials*, puis recharger le plugin |
| *Check Answer* échoue alors que le code semble juste | nom de variable / fonction différent de celui demandé, mauvaise visibilité (`public` oublié) | relire l’énoncé : les tests appellent les noms exacts |
| « Compiler version mismatch » | `pragma` incompatible avec la version choisie | laisser Remix choisir la version ou ajuster le sélecteur |
| La transaction n’apparaît pas | contrat non redéployé après modification | toujours redéployer après une modification (l’ancien déploiement garde l’ancien code) |

## Points clés par étape ★

### 1. Introduction
Vérifier que chacun sait : compiler (Ctrl + S), déployer sur *Remix VM*, ouvrir le contrat déployé, distinguer les boutons **orange** (transaction, écriture), **rouge** (transaction payable) et **bleus** (appel en lecture).

### 3. Primitive Data Types
- Pour un nombre négatif, il faut un type **signé** (`int…`) : `int256 public neg = -1;`
- Le plus petit entier non signé est `uint8` et sa plus petite valeur est 0 : `uint8 public newU = 0;`
- Une adresse doit être au format avec somme de contrôle (*checksum* EIP-55), sinon le compilateur refuse le littéral.

### 5.2 Functions - View and Pure
La fonction demandée **modifie** l’état : elle ne peut donc être ni `view` ni `pure`.
```solidity
function addToX2(uint256 y) public {
    x = x + y;
}
```
Question à poser : pourquoi la version `view` ne compile-t-elle pas ?

### 5.3 Functions - Modifiers and Constructors
Le corps de la fonction doit rester vide : toute la logique passe par des modifiers, ce qui montre que le code du modifier s’exécute « autour » de `_;`.
```solidity
modifier increaseOnly(uint256 amount) {
    require(amount > 0, "must increase");
    _;
    x += amount; // exécuté après le corps (vide) de la fonction
}
function increaseX(uint256 amount) public increaseOnly(amount) {}
```
Variante acceptée : vérifier puis incrémenter dans un modifier, avant `_;`. Faire remarquer que la logique métier cachée dans un modifier nuit à la lisibilité : en production, on réserve les modifiers aux **préconditions** (contrôle d’accès, validation).

### 6. Visibility
- Depuis un contrat enfant, on peut lire les variables d’état `public` et `internal` du parent, **pas** les `private`.
- Point essentiel : `private` empêche l’accès **depuis d’autres contrats**, mais la donnée reste **lisible par tous** dans le stockage de la blockchain (`eth_getStorageAt`). Ne jamais y mettre un secret.

### 9. Data Locations
- `storage` → référence vers l’état persistant : modifier la variable locale modifie l’état.
- `memory` → copie temporaire : la modifier ne change pas l’état.
- `calldata` → zone en lecture seule des arguments d’une fonction `external` : pas de copie, donc moins de gas.
- Faire constater en redéployant : une modification via une référence `storage` est visible au rappel du getter, pas une modification via une copie `memory`.

### 10.2 Transactions - Gas and Gas Price
- Le coût d’un déploiement se lit dans le terminal Remix (déplier la transaction : champs `gas` et `transaction cost` / `execution cost`).
- Difficulté pédagogique : ajouter la variable d’état qui stocke le coût **change** le coût du déploiement ; il faut donc itérer (déployer, relever, mettre à jour, redéployer) jusqu’à stabilisation. C’est voulu : cela montre que le stockage coûte cher.

## Questions de vérification orale

1. Quelle est la différence entre un bouton bleu et un bouton orange dans Remix ? (lecture `view`/`pure` = appel gratuit ; écriture = transaction)
2. Pourquoi `private` ne protège-t-il pas une donnée sensible ?
3. Dans quel cas choisir `calldata` plutôt que `memory` pour un paramètre ?
