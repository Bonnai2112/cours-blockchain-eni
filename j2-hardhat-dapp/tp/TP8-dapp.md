# TP8 – dApp React pour le MultiSigWallet (Vite + React + wagmi + viem)

| | |
|---|---|
| **Durée** | 1 h 40 |
| **Module** | 3 – Applications décentralisées (dApp) |
| **Point de départ** | `dapp/starter/` |
| **Corrigé** | `dapp/solution/` |

## Objectifs

- Comprendre le rôle de chaque brique : **front** (React), **wallet** (MetaMask, signe), **RPC** (nœud, lit et diffuse), **chaîne** (exécute).
- Distinguer **lecture** (`eth_call`, gratuite, sans wallet) et **écriture** (transaction signée, payante, minée).
- Utiliser **wagmi v3** : `useConnection`, `useConnect`, `useSwitchChain`, `useReadContract(s)`, `useWriteContract`, `useWaitForTransactionReceipt`, `useWatchContractEvent`.
- Gérer le compte connecté, le **changement de réseau**, les **erreurs** (custom errors décodées) et les **événements**.

## Prérequis

- TP7 : nœud `npx hardhat node` **lancé** et contrat déployé avec Ignition (adresse `0x5FbD…0aa3` sur un nœud neuf).
- MetaMask (ou un autre wallet injecté) installé dans le navigateur.
- React « moyen » : composants, `useState`, props. Pas besoin de connaître TanStack Query : wagmi s'en sert en interne.

## Ce qui est déjà prêt dans le starter

| Fichier | Contenu |
|---|---|
| `src/wagmi.ts` | `createConfig` : chaîne `hardhat` (31337), connecteur `injected()`, transport `http("http://127.0.0.1:8545")` |
| `src/main.tsx` | `WagmiProvider` + `QueryClientProvider` |
| `src/contracts/` | ABI `as const` (générée par `export-abi.ts`) + adresse (`VITE_MULTISIG_ADDRESS`) |
| `src/components/DepositForm.tsx` | **Exemple complet** d'écriture (`useSendTransaction` + reçu) |
| `src/lib/errors.ts` | Messages français des custom errors, décodage à compléter |

## Étapes

### 1. Configurer MetaMask et lancer le starter (15 min)

1. Dans MetaMask : *Ajouter un réseau manuellement* → nom « Hardhat local », RPC `http://127.0.0.1:8545`, **chainId 31337**, symbole ETH.
2. *Importer un compte* avec la clé privée du **compte #0** puis du **compte #1** affichées par `npx hardhat node` (clés publiques de test : **jamais** sur un vrai réseau).
3. Lancer la dApp :
   ```bash
   cd dapp/starter
   npm install
   npm run dev          # http://localhost:5173
   ```
4. Cliquez « Connecter Injected » : l'adresse s'affiche.

> Si vous redémarrez `hardhat node`, MetaMask garde un ancien *nonce* : *Paramètres → Avancé → Effacer les données de l'onglet Activité*.

### 2. Réseau (10 min) – `TODO 2` dans `ConnectButton.tsx`

Comparez `useConnection().chainId` (chaîne du wallet) et `useChainId()` (chaîne de la dApp). S'ils diffèrent : message « Mauvais réseau » + bouton `useSwitchChain().mutate({ chainId: hardhat.id })`.
Test : basculez MetaMask sur un autre réseau, le message doit apparaître ; le bouton doit vous ramener sur 31337.

> wagmi v3 : les hooks d'action renvoient un objet de **mutation** (`.mutate`, `.mutateAsync`, `.isPending`, `.error`, `.data`).

### 3. Lectures (15 min) – `TODO 3` dans `WalletInfo.tsx`

`useReadContracts` avec `getOwners` et `threshold` (`allowFailure: false`), et `useBalance({ address })`.
Affichez propriétaires, seuil « 2 / 3 » et solde en ETH (`formatEther`). Gérez `isPending` et `error` (contrat non déployé ?).
Remarque : ces lectures fonctionnent **sans wallet connecté** (elles passent par le transport HTTP).

### 4. Soumettre (15 min) – `TODO 4` dans `SubmitForm.tsx`

`useWriteContract()` + `useWaitForTransactionReceipt({ hash: submit.data })`. Validez l'adresse (`isAddress`) et le montant (`parseEther`) avant `submit.mutate({ ...multiSigWallet, functionName: "submitTransaction", args: [to, value, "0x"] })`.
Affichez les états : *Signature…* (`isPending`), *Minage…* (`receipt.isLoading`), succès avec le numéro de bloc.

### 5. Liste des transactions (15 min) – `TODO 5` dans `TransactionList.tsx`

1. `useReadContract` → `getTransactionCount` ;
2. `useReadContracts` avec, pour chaque `id`, `getTransaction([id])` **et** `isConfirmed([id, address])` ;
3. tableau : n°, destinataire, montant, confirmations / seuil, statut.

### 6. Actions (15 min) – `TODO 6`

Un seul `useWriteContract()` pour `confirmTransaction`, `revokeConfirmation`, `executeTransaction`. Bouton « Confirmer » ou « Révoquer » selon `isConfirmed` ; bouton « Exécuter » **toujours actif** (on laisse le contrat refuser).
Scénario : soumettez avec le compte #0, confirmez, changez de compte dans MetaMask (#1), confirmez, exécutez.

### 7. Erreurs lisibles (10 min) – `TODO 7` dans `lib/errors.ts`

Cliquez « Exécuter » avec une seule confirmation : le message brut est illisible.
Avec `error.walk((e) => e instanceof ContractFunctionRevertedError)`, récupérez `data.errorName` et `data.args` et affichez :
`NotEnoughConfirmations – Confirmations insuffisantes : 1 sur 2 requises.`
Pourquoi viem sait-il décoder ? (l'ABI contient les `error` ; le *revert* renvoie le sélecteur + les arguments encodés).

### 8. Événements en temps réel (10 min) – `TODO 8` dans `EventFeed.tsx`

`useWatchContractEvent({ ...multiSigWallet, onLogs(logs) { … } })` : une ligne par log (`log.eventName`, `log.args`, `log.blockNumber`), puis `queryClient.invalidateQueries()` pour rafraîchir toutes les lectures.
Test : lancez `node scripts/client.ts` dans `multisig/` : la dApp doit se mettre à jour **sans recharger la page**.

## Critères de réussite

- [ ] Connexion / déconnexion, détection du mauvais réseau et retour sur 31337.
- [ ] Propriétaires, seuil, solde et liste des transactions affichés (même sans wallet).
- [ ] Cycle complet dépôt → soumission → 2 confirmations (2 comptes) → exécution depuis l'interface.
- [ ] Les erreurs du contrat sont affichées par leur **nom** et un message français ; un refus dans MetaMask affiche « Transaction refusée ».
- [ ] Le journal d'événements se met à jour quand un autre client agit sur le contrat.
- [ ] `npm run build` passe (TypeScript strict).

## Pour aller plus loin

- Simulation préalable avec `useSimulateContract` : désactiver « Exécuter » quand la simulation échoue et afficher la raison.
- Historique complet au chargement avec `usePublicClient().getContractEvents({ fromBlock: 0n })`.
- Formulaire « appel de contrat » : `encodeFunctionData` pour soumettre une transaction avec `data` (ex. `Target.setValue`).
- Générer hooks et types avec `@wagmi/cli` au lieu de `export-abi.ts` (vérifier la compatibilité de son plugin `hardhat` avec Hardhat 3 ; à défaut, plugin `react` + ABI exportée).
- IPFS : héberger le build statique (`dist/`) sur IPFS et l'ouvrir via une passerelle (voir la présentation de fin de journée).
