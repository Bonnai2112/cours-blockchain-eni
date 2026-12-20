# TP4 – Mon premier contrat : `Counter` puis `DocumentRegistry`

| | |
|---|---|
| **Durée** | 55 min (partie A : 25 min ; partie B : 30 min) |
| **Modalité** | individuel |
| **Prérequis** | TP3 terminé (au moins les étapes ★) |
| **Outils** | Remix IDE, Remix VM (fork proposé par défaut), compilateur 0.8.28 ou plus récent |
| **Fichiers** | squelettes : [`../starter/Counter.sol`](../starter/Counter.sol), [`../starter/DocumentRegistry.sol`](../starter/DocumentRegistry.sol) |

## Objectifs

- Écrire un contrat complet **sans tutoriel** : variables d’état, fonctions, événements, erreurs personnalisées, modifier.
- Introduire la notion de **propriétaire** (contrôle d’accès) qui sera industrialisée au J2 avec OpenZeppelin.
- Manipuler `storage`, `memory` et `calldata` dans un cas concret.
- Lire les **logs** d’événements et les **erreurs** dans le terminal Remix.

## Mise en place

1. Dans Remix, explorateur de fichiers : créer un dossier `j1/` et y créer `Counter.sol`.
2. Copier-coller le contenu du squelette [`starter/Counter.sol`](../starter/Counter.sol).
3. Onglet **Solidity Compiler** : version `0.8.28` ou plus récente, cocher *Auto compile*.

## Partie A – `Counter` (25 min)

Compléter les `TODO` dans l’ordre, en compilant après chaque étape.

1. `increment()` ajoute 1 à `count`.
2. `incrementBy(uint256 step)` ajoute `step`. Essayer avec `step = 2**256 - 1` (saisir `115792089237316195423570985008687907853269984665640564039457584007913129639935` dans Remix) alors que `count > 0` : que se passe-t-il ? (indice : arithmétique vérifiée depuis Solidity 0.8).
3. Déclarer l’événement `CountChanged(address indexed by, uint256 oldValue, uint256 newValue)` et l’émettre dans chaque fonction qui modifie `count`.
4. Déclarer l’erreur `Underflow()` et l’utiliser dans `decrement()` avec `if (...) revert Underflow();`.
5. Ajouter la notion de propriétaire :
   - variable `address public owner` initialisée dans le constructeur avec `msg.sender` ;
   - erreur `NotOwner()` et modifier `onlyOwner` ;
   - fonction `reset()` réservée au propriétaire.
6. Ajouter `transferOwnership(address newOwner)` réservée au propriétaire, qui refuse `address(0)` (erreur `InvalidOwner()`) et émet `OwnershipTransferred(previousOwner, newOwner)`.

### Tests manuels dans Remix

7. Onglet **Deploy & Run Transactions** : environnement *Remix VM*, déployer avec `initialCount = 5`.
8. Appeler `increment` avec le compte 1 puis avec le compte 2 (changer le champ *Account*) : vérifier `count`.
9. Avec le compte 2, appeler `reset` : la transaction doit échouer et le terminal doit afficher l’erreur `NotOwner`.
10. Avec le compte 1, `reset` puis `decrement` : erreur `Underflow`.
11. Dans le terminal, déplier une transaction réussie et lire le champ **logs** : retrouver `CountChanged` et ses arguments.
12. Transférer la propriété au compte 2 et vérifier que le compte 1 ne peut plus appeler `reset`.

## Partie B – `DocumentRegistry` (30 min)

Contexte : c’est le cas 3 du TP1 (diplômes vérifiables). On enregistre l’**empreinte** d’un document, jamais le document lui-même (coût du stockage on-chain et RGPD : une donnée personnelle inscrite ne peut plus être effacée).

Spécification :

| Élément | Comportement attendu |
|---|---|
| `struct Record { address issuer; uint64 timestamp; bool revoked; string label; }` | une entrée du registre |
| `owner`, `isIssuer` | le déployeur est propriétaire et premier émetteur |
| `setIssuer(address, bool)` | réservé au propriétaire ; émet `IssuerUpdated` |
| `register(bytes32 docHash, string calldata label)` | réservé aux émetteurs ; refuse un libellé vide (`EmptyLabel`) et un doublon (`AlreadyRegistered(docHash)`) ; émet `DocumentRegistered` |
| `revoke(bytes32 docHash)` | réservé aux émetteurs ; `UnknownDocument` si inconnu, `AlreadyRevoked` si déjà révoqué ; émet `DocumentRevoked` ; **utiliser une référence `storage`** |
| `getRecord(bytes32) view returns (Record memory)` | `UnknownDocument` si inconnu |
| `isValid(bytes32) view returns (bool)` | connu et non révoqué |
| `hashOf(string calldata) pure returns (bytes32)` | fourni : `keccak256` d’un texte |

Étapes :

13. Créer `DocumentRegistry.sol` à partir du squelette et compléter les `TODO`.
14. Déployer, puis appeler `hashOf("diplome-2026-0042")` et copier le `bytes32` obtenu.
15. `register(hash, "Titre pro CDA 2026")` → vérifier `isValid(hash) == true`, puis `getRecord(hash)`.
16. Rejouer `register` avec le même hash → erreur `AlreadyRegistered`.
17. Avec le compte 2 → erreur `NotIssuer` ; l’autoriser via `setIssuer` puis révoquer le document avec le compte 2.
18. Comparer, dans le terminal, le gas consommé par `register` avec un libellé court et avec un libellé de 100 caractères. Conclusion ?

## Critères de réussite

- Les deux contrats compilent sans erreur ni avertissement.
- Tous les scénarios des étapes 8 à 12 et 14 à 17 se comportent comme attendu.
- `onlyOwner` et `onlyIssuer` sont des **modifiers**, les erreurs sont des **custom errors** (pas de `require` avec chaîne).
- L’apprenant sait justifier chaque `memory` / `calldata` / `storage` utilisé.

## Pour aller plus loin

- Ajouter un `mapping(address => uint256) public registeredBy` qui compte les documents par émetteur.
- Ajouter une fonction `registerBatch(bytes32[] calldata hashes, string calldata label)` et mesurer le gas par document.
- Remplacer `owner` par un rôle « émetteur » multi-acteurs : c’est exactement ce qu’apporte `AccessControl` d’OpenZeppelin (J2).
- Déployer sur Sepolia via *Injected Provider* (nécessite MetaMask et un faucet : prévu au J2).

Corrigé : [../solution/TP4-corrige.md](../solution/TP4-corrige.md), [`../solution/Counter.sol`](../solution/Counter.sol), [`../solution/DocumentRegistry.sol`](../solution/DocumentRegistry.sol)
