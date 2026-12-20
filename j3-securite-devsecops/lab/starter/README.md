# Labo J3 — STARTER (point de départ des TP9 et TP10)

Ce dossier est volontairement **incomplet** : au premier `npx hardhat test`, une vingtaine de tests
sont rouges. Votre travail (TP9 puis TP10) consiste à les faire passer au vert en complétant
les `TODO` :

- `contracts/attackers/*.sol` : écrire l'attaque ;
- `test/exploits/*.ts` : quelques étapes d'exploit à écrire directement dans le test ;
- `contracts/fixed/*.sol` : corriger (au départ, ce sont des copies des versions vulnérables) ;
- `test/*.t.sol` : compléter les propriétés et invariants (TP10).

Ne modifiez pas `contracts/vulnerable/` : ce sont les cibles.
Voir `../README.md` pour l'organisation du labo et toutes les commandes.

```bash
npm ci
npx hardhat test                               # tout
npx hardhat test nodejs test/exploits/reentrancy.ts   # une seule faille
npx hardhat test solidity                      # fuzz & invariants
```
