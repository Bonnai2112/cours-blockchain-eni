#!/usr/bin/env bash
# Exécuté une fois à la création du devcontainer.
set -euo pipefail
cd "$(dirname "$0")/.."

# Slither (J3) via pipx, et solc-select pour choisir la version du compilateur
source ./versions.env
pipx install "slither-analyzer==${SLITHER_VERSION}" || true
pipx install solc-select || true

# Fabric (J4) : binaires, fabric-samples et images (le démon Docker-in-Docker est démarré à ce stade)
for i in $(seq 1 30); do docker info >/dev/null 2>&1 && break; sleep 2; done
FABRIC_HOME="$HOME" ./install-fabric-env.sh

./check-env.sh || true
