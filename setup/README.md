# Installation de l’environnement – guide formateur (J1 à J4)

Ce dossier prépare **tous** les postes de la semaine « Smart contracts et blockchain » (ENI, DEV25_0522B).
Trois options, de la plus simple à la plus maîtrisée :

| Option | Pour qui | Ce qu’il faut sur le poste |
|---|---|---|
| **A. Devcontainer** (recommandé) | VS Code + Docker Desktop / Docker Engine | VS Code, extension *Dev Containers*, Docker, 8 Go de RAM pour Docker |
| **B. VM Linux préparée** | salle ENI, postes verrouillés | une VM Ubuntu 24.04 (4 vCPU, 8 Go) préparée avec la procédure manuelle ci-dessous puis clonée |
| **C. Installation manuelle** | apprenant autonome sous Linux / macOS / WSL2 | voir « Installation manuelle » |

> À faire **la semaine précédente** : lancer `./check-env.sh` sur un poste type ; tout doit être `[OK]` sauf les vérifications navigateur (manuelles).

## Versions de référence (décembre 2026)

Centralisées dans [`versions.env`](versions.env).

| Outil | Version | Jour | Remarque |
|---|---|---|---|
| Navigateur + **Remix IDE** (web) | remix.ethereum.org | J1 | plugin **LearnEth** activé depuis le Plugin Manager ; aucune installation |
| **MetaMask** (extension) | dernière | J1–J2 | créer un portefeuille **dédié à la formation**, jamais de vraie phrase de récupération |
| **Node.js** | 22 LTS | J2–J3 | Hardhat 3 exige Node ≥ 22 |
| **Python** + **Slither** | Python ≥ 3.10, slither-analyzer 0.11.6 | J3 | `pipx install slither-analyzer` ; `solc-select` conseillé |
| **Foundry** (facultatif) | anvil, cast, forge 1.x | J2 (slide « Foundry »), J3 | `curl -L https://foundry.paradigm.xyz \| bash` puis `foundryup` ; non requis par les TP |
| **Java (JDK)** | 21 (Temurin ou OpenJDK) | J4 | les projets Gradle ciblent Java 21 |
| **Gradle** | 8.14.3 | J4 | facultatif : chaque projet fournit `./gradlew` |
| **Docker** + Compose v2 | Docker Engine ≥ 24 / Docker Desktop | J4 | ≥ 6 Go de RAM alloués ; sous Windows : **WSL2 obligatoire** |
| **Hyperledger Fabric** | **3.1.5** (binaires + images) | J4 | `install-fabric.sh` installe la LTS 2.5 par défaut : toujours passer `-f 3.1.5` |
| **Fabric CA** | 1.5.22 | J4 | requis par `network.sh up -ca` |
| Image `hyperledger/fabric-javaenv` | 2.5 | J4 | Fabric 3.x réutilise l’image Java 2.5 ; **non tirée** par `install-fabric.sh` |
| `jq` | ≥ 1.6 | J4 | utilisé par les scripts du test-network |

## Option A – Devcontainer

1. Cloner le dépôt de cours, ouvrir le dossier **`setup/`** dans VS Code.
2. *Dev Containers: Reopen in Container*. Le dépôt entier est monté dans `/workspaces/course`.
3. Le premier lancement (10 à 20 min selon le réseau) exécute [`post-create.sh`](.devcontainer/post-create.sh) :
   Slither, solc-select, binaires Fabric 3.1.5 dans `~/fabric-samples`, préchargement des images Docker, puis `check-env.sh`.
4. Ports redirigés : 8545 (nœud Hardhat), 5173 (dApp Vite), 5984 (CouchDB/Fauxton).

Points d’attention :

- Le devcontainer utilise **Docker-in-Docker** : le test-network monte `${PWD}` dans ses conteneurs et les peers démarrent les conteneurs de chaincode par le socket Docker ; avec *docker-outside-of-docker*, les chemins ne correspondent plus.
- **MetaMask ne tourne pas dans le conteneur** : il reste dans le navigateur de l’hôte et se connecte à `http://127.0.0.1:8545` grâce à la redirection de port.
- Sur Mac Apple Silicon, les images Fabric existent en arm64 (le projet ne teste officiellement qu’amd64).

## Option B/C – Installation manuelle (Ubuntu 24.04 / WSL2)

```bash
# Outils de base
sudo apt-get update && sudo apt-get install -y git curl jq unzip pipx

# Node 22 (via nvm)
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/master/install.sh | bash
source ~/.nvm/nvm.sh && nvm install 22

# Java 21 et Gradle (via SDKMAN)
curl -s "https://get.sdkman.io" | bash
source ~/.sdkman/bin/sdkman-init.sh
sdk install java 21-tem && sdk install gradle 8.14.3

# Python + Slither (J3)
pipx install slither-analyzer==0.11.6 && pipx install solc-select && pipx ensurepath

# Docker Engine + plugin compose (https://docs.docker.com/engine/install/ubuntu/)
sudo usermod -aG docker "$USER"   # puis se reconnecter

# Fabric 3.1.5 : binaires, fabric-samples, images (dont fabric-javaenv:2.5, couchdb, busybox)
./install-fabric-env.sh
echo 'export FABRIC_SAMPLES=$HOME/fabric-samples' >> ~/.bashrc
echo 'export PATH=$FABRIC_SAMPLES/bin:$PATH' >> ~/.bashrc
```

Le cœur de [`install-fabric-env.sh`](install-fabric-env.sh) :

```bash
curl -sSLO https://raw.githubusercontent.com/hyperledger/fabric/main/scripts/install-fabric.sh
chmod +x install-fabric.sh
./install-fabric.sh --fabric-version 3.1.5 --ca-version 1.5.22 docker binary samples
docker pull hyperledger/fabric-javaenv:2.5
```

## Vérification : `check-env.sh`

```bash
./setup/check-env.sh        # toute la semaine
./setup/check-env.sh j4     # seulement Fabric / Java / Docker
```

Le code de sortie est le nombre de vérifications en échec (utilisable en CI ou dans un script de préparation de salle).

## Répétition générale du jour 4 (à faire sur le poste type)

```bash
cd j4-fabric
./scripts/network-up.sh          # ~1 à 2 min
./scripts/deploy-cc.sh           # ~2 à 4 min au 1er déploiement (build Gradle + image du chaincode)
./scripts/demo-cli.sh            # scénario multisig au CLI peer
(cd solution/gateway-client && ./gradlew run)
./scripts/down.sh
```

Le premier `deploy-cc.sh` télécharge la distribution Gradle du wrapper et les dépendances Maven : **le faire une fois avant la session** pour remplir les caches (`~/.gradle`). En salle sans Internet, préparer la VM avec ces caches.

## Dépannage fréquent

| Symptôme | Cause probable | Correctif |
|---|---|---|
| `Local Fabric binary version ... does not match` | binaires 2.5 et images 3.1 mélangés | relancer `install-fabric-env.sh` ; vérifier `which peer` |
| `fabric-ca-client binary not found` | binaires absents du `PATH` | `export PATH=$FABRIC_SAMPLES/bin:$PATH` |
| `deployCC` bloque sur « Compiling Java code » | proxy / pas d’accès à Maven Central | préchauffer le cache Gradle, configurer `~/.gradle/gradle.properties` (proxy) |
| `chaincode install failed ... fabric-javaenv` | image Java non préchargée | `docker pull hyperledger/fabric-javaenv:2.5` |
| `permission denied ... docker.sock` | utilisateur hors groupe `docker` | `sudo usermod -aG docker $USER` puis reconnexion |
| Scripts `\r: command not found` (Windows) | fins de ligne CRLF | cloner dans WSL2, `git config --global core.autocrlf input` |
| Ports 7050/7051/9051 occupés | ancien réseau encore actif | `./scripts/down.sh` puis `docker ps -a` |
