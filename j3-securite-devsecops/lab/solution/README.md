# Labo J3 — SOLUTION (corrigé complet)

Projet Hardhat 3 complet : exploits, correctifs, tests fuzz/invariants, configuration Slither.
C'est ce dossier que la CI (`.github/workflows/ci.yml`) teste, analyse et déploie.

Voir `../README.md` pour l'organisation du labo et toutes les commandes.

```bash
npm ci
npx hardhat test            # 37 tests : 28 TypeScript (exploits et démos) + 9 Solidity (fuzz, invariants)
npx hardhat test --coverage
npm run slither             # nécessite slither (pip) — échoue si une alerte HIGH subsiste
```
