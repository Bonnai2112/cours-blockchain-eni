#!/usr/bin/env bash
# Prépare Hyperledger Fabric pour le jour 4 : binaires, fabric-samples, images Docker.
# À lancer UNE FOIS sur chaque poste/VM (ou automatiquement par le devcontainer), avec Internet.
#   ./install-fabric-env.sh              -> installe dans ~/fabric-samples
#   FABRIC_HOME=/opt ./install-fabric-env.sh
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
source "${DIR}/versions.env"
FABRIC_HOME="${FABRIC_HOME:-$HOME}"

command -v docker >/dev/null || { echo "Docker est requis." >&2; exit 1; }
docker info >/dev/null 2>&1 || { echo "Le démon Docker ne répond pas (docker info)." >&2; exit 1; }

cd "${FABRIC_HOME}"
if [ ! -f install-fabric.sh ]; then
  curl -sSLO https://raw.githubusercontent.com/hyperledger/fabric/main/scripts/install-fabric.sh
  chmod +x install-fabric.sh
fi

# Le script crée/complète ./fabric-samples (clone, bin/, config/) et tire les images
# fabric-peer, fabric-orderer, fabric-ccenv, fabric-baseos et fabric-ca (retaguées :latest).
# Sans -f/-c il installerait la LTS 2.5 : on force la 3.1.
./install-fabric.sh --fabric-version "${FABRIC_VERSION}" --ca-version "${FABRIC_CA_VERSION}" docker binary samples

# Images NON tirées par install-fabric.sh mais nécessaires au jour 4
docker pull "hyperledger/fabric-javaenv:${FABRIC_JAVAENV_TAG}"   # build/exécution du chaincode Java
docker pull "couchdb:${COUCHDB_VERSION}"                          # option -s couchdb
docker pull busybox                                               # utilisé par network.sh down

echo
"${FABRIC_HOME}/fabric-samples/bin/peer" version | head -3
echo "Fabric installé dans ${FABRIC_HOME}/fabric-samples"
echo "Ajoutez à votre ~/.bashrc :"
echo "  export FABRIC_SAMPLES=${FABRIC_HOME}/fabric-samples"
echo "  export PATH=\$FABRIC_SAMPLES/bin:\$PATH"
