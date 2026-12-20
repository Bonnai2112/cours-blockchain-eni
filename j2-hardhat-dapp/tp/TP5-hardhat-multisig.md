# TP5 – Projet Hardhat 3 et contrat MultiSigWallet

| | |
|---|---|
| **Durée** | 60 min |
| **Module** | 2 – Développement de smart contracts |
| **Point de départ** | `multisig/starter/` (ou un projet vierge, voir étape 1 bis) |
| **Corrigé** | `multisig/solution/contracts/MultiSigWallet.sol` |

## Objectifs

- Créer et comprendre un projet **Hardhat 3** (toolbox viem, `hardhat.config.ts`, structure des dossiers).
- Utiliser **OpenZeppelin Contracts v5** (`ReentrancyGuard`) depuis npm.
- Écrire le contrat fil rouge **MultiSigWallet** : propriétaires, seuil, cycle « soumettre → confirmer → exécuter », événements et *custom errors*.
- Appliquer le motif **Checks-Effects-Interactions** (CEI).

## Prérequis

- Node.js **≥ 22.13** (22.18+ recommandé), npm, VS Code + extension « Solidity » de Nomic Foundation.
- J1 : types, *data locations* (`memory` / `storage` / `calldata`), `modifier`, gas (LearnEth *Solidity Beginner Course*).

## Spécification (à respecter à la lettre : J3 et J4 s'appuient dessus)

```
contract MultiSigWallet  // Solidity ^0.8.28, ReentrancyGuard d'OpenZeppelin v5
  address[] public owners; mapping(address=>bool) public isOwner; uint256 public threshold;
  struct Transaction { address to; uint256 value; bytes data; bool executed; uint256 numConfirmations; }
  Transaction[] public transactions; mapping(uint256=>mapping(address=>bool)) public isConfirmed;
  constructor(address[] memory _owners, uint256 _threshold)
  receive() external payable            -> event Deposit(address indexed sender, uint256 amount, uint256 balance)
  submitTransaction(address to, uint256 value, bytes calldata data) returns (uint256 txId)
                                         -> event SubmitTransaction(address indexed owner, uint256 indexed txId, address indexed to, uint256 value, bytes data)
  confirmTransaction(uint256 txId)      -> event ConfirmTransaction(address indexed owner, uint256 indexed txId)
  revokeConfirmation(uint256 txId)      -> event RevokeConfirmation(address indexed owner, uint256 indexed txId)
  executeTransaction(uint256 txId)      -> event ExecuteTransaction(address indexed owner, uint256 indexed txId)  (nonReentrant, CEI)
  getOwners() view, getTransactionCount() view, getTransaction(uint256) view
  custom errors: NotOwner(), TxDoesNotExist(uint256), TxAlreadyExecuted(uint256), TxAlreadyConfirmed(uint256),
                 TxNotConfirmed(uint256), NotEnoughConfirmations(uint256 have, uint256 need), InvalidThreshold(),
                 InvalidOwner(), DuplicateOwner(address), TxFailed(uint256)
```

## Étapes

### 1. Installer et explorer le starter (10 min)

```bash
cd multisig/starter
npm install
npx hardhat --help        # liste des tâches : build, test, node, ignition…
npx hardhat build
```

Ouvrez `hardhat.config.ts` et repérez :

- `plugins: [hardhatToolboxViemPlugin]` – Hardhat 3 n'active **que** les plugins déclarés explicitement ;
- `solidity.profiles.default` / `production` – profils de compilation (le profil `production` active l'optimiseur) ;
- `networks.localhost` – réseau HTTP vers le nœud lancé par `npx hardhat node` (TP7).

Arborescence : `contracts/` (sources), `test/` (tests TS **et** Solidity), `ignition/modules/` (déploiement), `scripts/`.

### 1 bis. (Optionnel, pour voir l'initialisation) Créer un projet vierge

Dans un dossier vide de `/tmp` :

```bash
npx hardhat --init        # interactif : accepter les choix par défaut (modèle node:test + viem)
# non interactif :  npx hardhat --init --template node-test-runner-viem
npm install --save-dev @openzeppelin/contracts
```

Comparez le résultat avec le starter (le starter est simplement ce modèle, nettoyé, avec OpenZeppelin).

### 2. Modificateurs (5 min) – `TODO 1` et `TODO 2`

`onlyOwner` est fourni. Écrivez `txExists(txId)` et `notExecuted(txId)`, qui lèvent respectivement `TxDoesNotExist(txId)` et `TxAlreadyExecuted(txId)`.

> Rappel : `if (cond) revert MonErreur(arg);` est moins coûteux en gas et plus expressif que `require(cond, "texte")`.

### 3. Constructeur (10 min) – `TODO 3`

- liste vide → `InvalidOwner()` ;
- `_threshold == 0` ou `_threshold > _owners.length` → `InvalidThreshold()` ;
- `address(0)` → `InvalidOwner()` ; doublon → `DuplicateOwner(owner)` ;
- remplissez `isOwner` et `owners`, puis `threshold`.

### 4. Dépôt (2 min) – `TODO 4`

Dans `receive()`, émettez `Deposit(msg.sender, msg.value, address(this).balance)`.

### 5. Soumettre, confirmer, révoquer (15 min) – `TODO 5` à `TODO 7`

- `submitTransaction` : `txId = transactions.length`, `push` d'une `Transaction`, événement `SubmitTransaction`.
- `confirmTransaction` : ajoutez les modificateurs `txExists(txId) notExecuted(txId)` ; refusez une double confirmation (`TxAlreadyConfirmed`).
- `revokeConfirmation` : symétrique (`TxNotConfirmed` si l'appelant n'a pas confirmé).

> Pourquoi `bytes calldata data` et pas `memory` ? Données en lecture seule, non copiées : moins de gas.

### 6. Exécuter en CEI avec OpenZeppelin (10 min) – `TODO 8`

1. Importez et héritez : `import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";` puis `contract MultiSigWallet is ReentrancyGuard`.
2. Ajoutez `txExists(txId) notExecuted(txId) nonReentrant` à `executeTransaction`.
3. Respectez l'ordre **Checks** (`numConfirmations >= threshold`, sinon `NotEnoughConfirmations(have, need)`) → **Effects** (`executed = true`, événement) → **Interactions** (`to.call{value: value}(data)`, `TxFailed(txId)` si échec).

### 7. Vues (3 min) – `TODO 9`

`getTransaction(txId)` vérifie l'existence (`txExists`) et renvoie les 5 champs.

### 8. Compiler (5 min)

```bash
npx hardhat build
npx hardhat build --build-profile production   # avec optimiseur
```

Corrigez les avertissements éventuels (paramètres inutilisés = un `TODO` oublié).

## Critères de réussite

- [ ] `npx hardhat build` ne produit ni erreur ni avertissement.
- [ ] Les deux tests fournis passent : `npx hardhat test` (« enregistre les propriétaires et le seuil », `test_InitialState`, « seul un propriétaire peut soumettre »).
- [ ] La signature de chaque fonction, événement et erreur correspond **exactement** à la spécification.
- [ ] `executeTransaction` écrit `executed = true` **avant** l'appel externe et porte `nonReentrant`.

## Pour aller plus loin

- Remplacez `ReentrancyGuard` par `ReentrancyGuardTransient` (stockage transitoire EIP-1153) : OpenZeppelin annonce que la variante « storage » sera retirée en v6. Comparez le gas avec `npx hardhat test --gas-stats`.
- Ajoutez une fonction `changeThreshold(uint256)` appelable **uniquement par le multisig lui-même** (`msg.sender == address(this)`) : comment la déclencher ?
- Complément Remix / LearnEth : *ERC20 Token Course* et *NFT Course* (plugin LearnEth de Remix). Attention : ces cours importent OpenZeppelin **4.x** ; en v5, `Ownable` exige le propriétaire initial dans le constructeur et les hooks `_beforeTokenTransfer` sont remplacés par `_update`.
