#!/usr/bin/env bash
# Démarre le test-network (2 orgs + 1 orderer Raft) avec des CA Fabric et crée le canal.
#   ./network-up.sh            -> LevelDB
#   DB=couchdb ./network-up.sh -> CouchDB comme world state (requêtes riches + Fauxton sur :5984)
#   BFT=1 ./network-up.sh      -> ordering service SmartBFT (4 orderers, Fabric 3.x)
set -euo pipefail
source "$(dirname "$0")/common.sh"

cd "${TEST_NETWORK_HOME}"
./network.sh down >/dev/null 2>&1 || true

ARGS=(up createChannel -c "${CHANNEL_NAME}" -ca)
if [ "${DB:-leveldb}" = "couchdb" ]; then ARGS+=(-s couchdb); fi
if [ "${BFT:-0}" = "1" ]; then ARGS+=(-bft); fi

echo ">>> ./network.sh ${ARGS[*]}"
./network.sh "${ARGS[@]}"

echo
docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}' | grep -E 'NAMES|example.com|ca_|couchdb' || true
echo
echo "Réseau prêt. Étape suivante : $(dirname "$0")/deploy-cc.sh"
