# Smart contracts et blockchain – dépôt des stagiaires

Ce dépôt contient tout ce qu'il faut pour les travaux pratiques des quatre jours de formation.

| Jour | Dossier | Thème |
|---|---|---|
| J1 | `j1-fondamentaux/` | Fondamentaux de la blockchain, premiers contrats Solidity |
| J2 | `j2-hardhat-dapp/` | Hardhat, tests, déploiement, dApp (fil rouge : `MultiSigWallet`) |
| J3 | `j3-securite-devsecops/` | Audit, exploits, invariants et fuzzing, pipeline DevSecOps |
| J4 | `j4-fabric/` | Hyperledger Fabric : réseau, chaincode Java, client Gateway |

## Avant le J1 : préparer votre poste

Suivez `setup/README.md`, puis lancez le script de vérification :

```bash
./setup/check-env.sh
```

Le script doit finir sans erreur. Sinon, signalez-le au formateur **avant** la session.
Le dossier `setup/.devcontainer/` permet aussi de tout faire dans un conteneur (VS Code Dev Containers ou GitHub Codespaces).

## Organisation de chaque jour

- `tp/` : les énoncés. Chaque TP indique son objectif, sa durée et ses critères de réussite.
- `starter/` : le code de départ. Les commentaires `TODO` vous indiquent quoi compléter.

Travaillez dans les dossiers `starter/`. Pour le TP11 (J3), vous travaillerez sur votre propre **fork** de ce dépôt : l'énoncé explique tout.

## Les solutions

Les solutions sont publiées ici **au fur et à mesure**, une fois la correction faite en séance. Elles arrivent dans des dossiers `solution/`, à côté des `starter/`. Pour les récupérer :

```bash
git pull
```

Vos modifications dans les dossiers `starter/` ne touchent pas les fichiers publiés : `git pull` se passe sans conflit.

## Évaluation

Les TP servent à vous entraîner et ne sont pas notés. La note repose sur le QCM final et sur la restitution d'audit du J3. Le quiz de fin de journée sert seulement à vérifier vos acquis.
