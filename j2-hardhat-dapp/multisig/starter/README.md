# MultiSigWallet – projet de départ (TP5 → TP7)

Squelette Hardhat 3 déjà configuré (toolbox viem, OpenZeppelin v5, forge-std).
Les `TODO` numérotés renvoient aux énoncés :

- `contracts/MultiSigWallet.sol` → [TP5](../../tp/TP5-hardhat-multisig.md)
- `test/MultiSigWallet.ts`, `test/MultiSigWallet.t.sol` → [TP6](../../tp/TP6-tests.md)
- `ignition/modules/MultiSigWallet.ts`, `scripts/client.ts` → [TP7](../../tp/TP7-deploiement-client.md)

```bash
npm install
npx hardhat build
npx hardhat test        # au départ : 2 tests en échec, c'est normal
```

Les contrats `contracts/mocks/*` sont fournis : ce sont des cibles pour les tests.
