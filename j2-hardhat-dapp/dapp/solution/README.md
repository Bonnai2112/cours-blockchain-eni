# MultiSig dApp – solution (TP8)

Vite + React + TypeScript + **wagmi v3** + viem + TanStack Query.

Fonctionnalités : connexion d'un wallet injecté (MetaMask…), détection/changement de réseau,
lecture des propriétaires / seuil / solde, liste des transactions, dépôt, soumission,
confirmation, révocation, exécution, décodage des custom errors, journal des événements en temps réel.

```bash
# Pré-requis : nœud local + contrat déployé (voir multisig/solution)
npm install
npm run dev        # http://localhost:5173
npm run build      # tsc -b && vite build
```

L'adresse du contrat est lue dans `VITE_MULTISIG_ADDRESS` (voir `.env.example`), par défaut
`0x5FbDB2315678afecb367f032d93F642f64180aa3` (premier déploiement sur un nœud Hardhat neuf).

Structure : `src/wagmi.ts` (config), `src/contracts/` (ABI + adresse), `src/components/`
(une responsabilité par composant), `src/lib/errors.ts` (décodage des erreurs).
