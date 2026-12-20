# MultiSigWallet – solution de référence (J2)

Projet **Hardhat 3** (viem + `node:test`) contenant le contrat fil rouge du cours.
C'est le projet de référence réutilisé en J3 (sécurité, invariants) et en J4 (comparaison Fabric).

| Élément | Fichier |
|---|---|
| Contrat (Solidity ^0.8.28, OpenZeppelin v5 `ReentrancyGuard`) | `contracts/MultiSigWallet.sol` |
| Contrats d'aide aux tests | `contracts/mocks/Target.sol`, `contracts/mocks/ReentrantOwner.sol` |
| Tests TypeScript (viem + `node:test`) | `test/MultiSigWallet.ts` |
| Tests Solidity (forge-std, dont 2 tests fuzz) | `test/MultiSigWallet.t.sol` |
| Module Ignition + paramètres | `ignition/modules/MultiSigWallet.ts`, `ignition/parameters/localhost.json` |
| Client viem (dépôt, submit, confirm, execute) | `scripts/client.ts` |
| Export de l'ABI pour la dApp | `scripts/export-abi.ts` |
| Démo du matin OpenZeppelin (ERC-20 + AccessControl, ERC-721 + Ownable) | `contracts/demo/`, `test/OpenZeppelinDemo.ts` |

## Commandes

```bash
npm install
npm run build            # npx hardhat build
npm test                 # tous les tests (Solidity + node:test)
npm run test:sol         # tests Solidity seuls
npm run test:ts          # tests TypeScript seuls
npm run coverage         # npx hardhat test --coverage
npm run typecheck        # compile puis tsc --noEmit

# Réseau local : terminal 1
npm run node             # npx hardhat node (chainId 31337, port 8545)
# terminal 2
npm run deploy:local     # Ignition -> ignition/deployments/chain-31337/
npm run client           # node scripts/client.ts
npm run export-abi -- ../../dapp/solution/src/contracts/multiSigWalletAbi.ts
```

Prérequis : Node.js ≥ 22.13 (≥ 22.18 recommandé pour exécuter `scripts/*.ts` directement avec `node`).
