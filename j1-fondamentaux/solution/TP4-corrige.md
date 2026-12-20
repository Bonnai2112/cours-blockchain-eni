# Corrigé TP4 – `Counter` et `DocumentRegistry`

Fichiers de solution : [`Counter.sol`](Counter.sol) et [`DocumentRegistry.sol`](DocumentRegistry.sol).

> Vérifié : les deux contrats compilent avec solc 0.8.28 (aucun avertissement) et ont été exécutés dans une EVM locale sur 20 scénarios (contrôle d’accès, erreurs personnalisées, événements, révocation, compteurs).

## Partie A – `Counter`

### Réponses aux questions

- **Étape 2** (`incrementBy(2**256 - 1)` avec `count > 0`) : la transaction **échoue** avec une *panic* `0x11` (dépassement arithmétique). Depuis Solidity 0.8, `+`, `-`, `*` sont vérifiés ; avant 0.8, la valeur aurait « bouclé » silencieusement (cause de failles célèbres, J3). Un bloc `unchecked { … }` désactive la vérification : à réserver aux cas prouvés sûrs.
- **Étape 4** : sans le test explicite, `count - 1` avec `count == 0` revert aussi (panic `0x11`) ; l’erreur personnalisée `Underflow()` rend le diagnostic lisible côté client et dans les tests.
- **Étape 9** : le terminal affiche `The transaction has been reverted to the initial state` et le nom de l’erreur décodée `NotOwner`.
- **Étape 11** : le champ `logs` contient l’événement avec `by` (indexé), `oldValue`, `newValue`.

### Points de correction

| Point | Attendu |
|---|---|
| Événement émis **après** la modification de l’état, avec ancienne et nouvelle valeur | oui |
| `onlyOwner` en modifier, erreur personnalisée | `if (msg.sender != owner) revert NotOwner();` |
| `transferOwnership` refuse `address(0)` | sinon le contrat devient définitivement sans propriétaire |
| Visibilité `external` pour les fonctions appelées uniquement de l’extérieur | bonne pratique |
| Pas de `require(..., "message")` | les custom errors sont plus économes (pas de chaîne stockée dans le bytecode) et typées |

### Pourquoi custom errors plutôt que `require` + chaîne ?
- Bytecode plus petit et revert moins coûteux (sélecteur de 4 octets + arguments ABI au lieu d’une chaîne).
- Erreurs **typées** avec paramètres (`NotIssuer(address caller)`), faciles à tester (J2 : `assert.rejects` / `revertedWithCustomError` selon l’outil).
- Depuis Solidity 0.8.26, `require(condition, CustomError())` est aussi possible ; on garde la forme `if (...) revert ...;` dans ce cours car elle est explicite et compatible avec toutes les versions 0.8.4+.

## Partie B – `DocumentRegistry`

### Choix de conception à commenter

- **Empreinte, pas document** : `bytes32 docHash` ; le document (données personnelles) reste hors chaîne → compatible RGPD si l’empreinte ne permet pas de retrouver le document (en production : ajouter un sel aléatoire connu du seul titulaire, sinon une empreinte de données devinables peut être retrouvée par force brute).
- **Révocation plutôt que suppression** : sur une blockchain, on n’efface pas l’historique ; même un `delete` sur le stockage laisse la donnée dans l’historique des transactions.
- **`string calldata label`** : paramètre `external` en lecture seule, pas de copie inutile ; la copie vers le stockage se fait une seule fois dans `records[docHash] = Record(...)`.
- **`Record storage r = records[docHash];`** dans `revoke` : référence → la modification `r.revoked = true` touche directement l’état. Avec `memory`, la révocation serait perdue (bug classique à faire trouver).
- **`getRecord` renvoie `Record memory`** : copie de l’état vers la mémoire pour la renvoyer ; gratuit en appel `view` hors transaction.
- **`uint64 timestamp`** : `block.timestamp` tient largement dans 64 bits ; avec `address` (20 octets) et `bool`, les trois champs sont **regroupés dans un seul slot** de 32 octets → une écriture `SSTORE` de moins.
- **Contrôle d’accès à deux niveaux** (owner → émetteurs) : version artisanale de ce qu’apporte `AccessControl` d’OpenZeppelin (J2).

### Étape 18 – coût d’un libellé long
Une chaîne de plus de 31 octets est stockée sur plusieurs slots (un slot de longueur + `ceil(n/32)` slots de données) : chaque nouveau slot écrit coûte de l’ordre de 20 000 gas. Conclusion : **on stocke le minimum on-chain** ; les métadonnées volumineuses vont hors chaîne (IPFS, serveur) avec leur empreinte on-chain (J2, IPFS).

### Erreurs fréquentes
- Oublier de vérifier l’existence (`issuer != address(0)`) → on peut « révoquer » un document inexistant.
- Utiliser `Record memory r` dans `revoke` → la révocation ne persiste pas.
- Stocker le nom du diplômé dans `label` → contraire au RGPD : le libellé doit rester non personnel.
- `hashOf("…")` appelé en transaction plutôt qu’en lecture : c’est une fonction `pure`, l’appel est gratuit.
