#!/usr/bin/env bash
# Démo formateur : le scénario multisig avec le CLI peer (sans client Java).
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
ID="${1:-asset$(date +%s)}"

source "${DIR}/peer-env.sh" org1
cc_invoke "{\"function\":\"CreateAsset\",\"Args\":[\"${ID}\",\"Lot de 10 serveurs\",\"Org1MSP\",\"15000\"]}"
cc_invoke "{\"function\":\"ProposeTransfer\",\"Args\":[\"${ID}\",\"Org2MSP\"]}"
cc_invoke "{\"function\":\"ApproveTransfer\",\"Args\":[\"${ID}\"]}"
echo "--- Exécution par Org1 avec une seule approbation : doit échouer (NOT_ENOUGH_APPROVALS)"
cc_invoke "{\"function\":\"ExecuteTransfer\",\"Args\":[\"${ID}\"]}" || true

source "${DIR}/peer-env.sh" org2
cc_invoke "{\"function\":\"ApproveTransfer\",\"Args\":[\"${ID}\"]}"
cc_invoke "{\"function\":\"ExecuteTransfer\",\"Args\":[\"${ID}\"]}"
cc_query  "{\"function\":\"ReadAsset\",\"Args\":[\"${ID}\"]}"
cc_query  "{\"function\":\"GetAssetHistory\",\"Args\":[\"${ID}\"]}"
