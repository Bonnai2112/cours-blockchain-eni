#!/usr/bin/env bash
# Arrête le test-network, supprime conteneurs, volumes, crypto générée et images de chaincode.
set -euo pipefail
source "$(dirname "$0")/common.sh"
cd "${TEST_NETWORK_HOME}"
./network.sh down
# Conteneurs/images de chaincode éventuellement restants (dev-peer0.orgN…)
docker ps -aq --filter "name=dev-peer" | xargs -r docker rm -f
docker images -q "dev-peer*" | xargs -r docker rmi -f
echo "Réseau arrêté."
