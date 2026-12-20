# TP7 – Déployer avec Ignition sur un nœud local et piloter le contrat avec viem

| | |
|---|---|
| **Durée** | 35 min |
| **Module** | 2 – Développement de smart contracts |
| **Point de départ** | votre projet du TP6 (`multisig/starter/`) |
| **Corrigé** | `multisig/solution/ignition/modules/MultiSigWallet.ts`, `multisig/solution/scripts/client.ts` |

## Objectifs

- Lancer une blockchain locale persistante avec `npx hardhat node`.
- Décrire un déploiement **déclaratif** avec **Hardhat Ignition** (module, paramètres, comptes).
- Écrire un **client viem autonome** (sans Hardhat) : lecture, dépôt d'ETH, soumission, confirmation, exécution, décodage d'une *custom error*, lecture des événements.

## Prérequis

- TP5 et TP6 terminés (tous les tests passent).
- Deux terminaux ouverts dans le projet.

## Étapes

### 1. Démarrer le nœud local (3 min) – terminal 1

```bash
npx hardhat node
```

Notez : l'URL `http://127.0.0.1:8545`, le **chainId 31337**, les 20 comptes pré-financés (10 000 ETH) et leurs **clés privées publiques** – à n'utiliser **jamais** ailleurs qu'en local.

> ⚠️ Ces comptes viennent de la phrase « `test test test test test test test test test test test junk` », la même pour Hardhat et Anvil (Foundry). Elle est publiée partout : n'importe qui peut signer avec le compte n°0 `0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266`. Ne l'importez jamais dans un portefeuille utilisé sur le réseau principal et n'y envoyez jamais de vrais fonds : des robots vident ces adresses en quelques secondes, et aucun portefeuille ne bloque l'envoi.

Laissez ce terminal ouvert : il affiche chaque transaction reçue.

### 2. Écrire le module Ignition (10 min) – `ignition/modules/MultiSigWallet.ts`

Complétez les `TODO 1` à `6` :

```ts
const owners = [m.getAccount(0), m.getAccount(1), m.getAccount(2)];
const threshold = m.getParameter("threshold", 2n);
const initialFunds = m.getParameter("initialFunds", parseEther("5"));
const wallet = m.contract("MultiSigWallet", [owners, threshold]);
m.send("FundWallet", wallet, initialFunds);   // déclenche receive() -> Deposit
return { wallet };
```

Ignition construit un **graphe de futurs** : `m.send` dépend de `wallet`, il sera exécuté dans un second lot (*batch*).

### 3. Déployer (5 min) – terminal 2

Testez d'abord sur la chaîne simulée en mémoire (rien n'est conservé) :

```bash
npx hardhat ignition deploy ignition/modules/MultiSigWallet.ts
```

Puis sur le nœud local, avec le fichier de paramètres :

```bash
npx hardhat ignition deploy ignition/modules/MultiSigWallet.ts \
  --network localhost --parameters ignition/parameters/localhost.json
```

Observez `ignition/deployments/chain-31337/` : `deployed_addresses.json` (adresse), `journal.jsonl` (journal rejouable), `artifacts/` (ABI).
Relancez la même commande : que se passe-t-il ? (Ignition reprend le journal et ne redéploie pas.)

> Sur un nœud Hardhat **neuf**, le premier contrat déployé par le compte #0 est toujours à l'adresse `0x5FbDB2315678afecb367f032d93F642f64180aa3` (adresse dérivée de l'expéditeur et de son *nonce*). La dApp de l'après-midi l'utilise par défaut.

### 4. Écrire le client viem (15 min) – `scripts/client.ts`

Le début du script est fourni : lecture de l'adresse et de l'ABI, création d'un `publicClient` (lectures) et de `walletClient`s (écritures, comptes déverrouillés du nœud), fonction `write()` qui **simule** (`simulateContract`) avant d'envoyer.

Complétez les `TODO 1` à `6` :

1. lire `threshold` et le solde du contrat ;
2. déposer 1 ETH (`sendTransaction`) et attendre le reçu ;
3. soumettre un paiement de 0,5 ETH vers `outsider` ;
4. tenter `executeTransaction` trop tôt et afficher `NotEnoughConfirmations(0, 2)` en remontant l'erreur jusqu'à `ContractFunctionRevertedError` ;
5. confirmer avec `owner0` et `owner1`, exécuter, afficher les soldes ;
6. lister les événements avec `getContractEvents`.

```bash
node scripts/client.ts        # ou : npm run client
```

Sortie attendue (extrait) :

```
Seuil : 2
Solde initial : 5 ETH
Après dépôt : 6 ETH
Transaction soumise, txId = 0
  Refusé comme prévu : NotEnoughConfirmations(0, 2)
Destinataire : 10000 -> 10000.5 ETH
Événements : Deposit, Deposit, SubmitTransaction, ConfirmTransaction, ConfirmTransaction, ExecuteTransaction
```

### 5. Préparer l'après-midi (2 min)

Exportez l'ABI typée pour la dApp :

```bash
node scripts/export-abi.ts ../../dapp/starter/src/contracts/multiSigWalletAbi.ts
```

**Gardez le nœud lancé** pour le TP8.

## Critères de réussite

- [ ] `deployed_addresses.json` contient l'adresse de `MultiSigWalletModule#MultiSigWallet`.
- [ ] Le client affiche la *custom error* décodée par son nom, puis un solde final de 5,5 ETH.
- [ ] Le terminal du nœud montre les appels `eth_sendTransaction` / `eth_call` correspondants.

## Pour aller plus loin

- Écrivez `scripts/interact.ts` exécuté par `npx hardhat run scripts/interact.ts --network localhost` en utilisant `const { viem } = await network.create()` puis `viem.getContractAt("MultiSigWallet", adresse)` : comparez avec le client « pur » (typage de l'ABI, comptes).
- `npx hardhat ignition visualize ignition/modules/MultiSigWallet.ts` : visualisez le graphe de déploiement.
- **La même chose avec Foundry (Anvil et cast)**, si Foundry est installé (`curl -L https://foundry.paradigm.xyz | bash` puis `foundryup`). Arrêtez `npx hardhat node`, lancez `anvil` à la place (même port 8545, même chainId 31337, mêmes comptes), puis :

  ```bash
  npx hardhat ignition deploy ignition/modules/MultiSigWallet.ts \
    --network localhost --parameters ignition/parameters/localhost.json   # inchangé
  ADDR=0x5FbDB2315678afecb367f032d93F642f64180aa3
  cast call $ADDR "threshold()(uint256)"      # 2
  cast storage $ADDR 2                        # 0x…02 : threshold est au slot 2
  cast balance $ADDR --ether                  # 5.000000000000000000
  cast wallet address --mnemonic "test test test test test test test test test test test junk"
  node scripts/client.ts                      # le client viem fonctionne sans changement
  ```

  `cast storage` lit n'importe quel slot, que la variable soit `public` ou `private` : `private` n'est jamais un secret (démo formateur : `contracts/demo/CoffreSecret.sol` et `test/StorageDemo.ts` dans `multisig/solution`).
- Déploiement sur Sepolia : ajoutez un réseau `type: "http"` avec `configVariable("SEPOLIA_RPC_URL")` et stockez la clé avec `npx hardhat keystore set SEPOLIA_PRIVATE_KEY` (jamais de clé dans le code ni dans Git).
