#!/usr/bin/env bash
# Variables communes aux scripts du jour 4. À sourcer, pas à exécuter.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
J4_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

export FABRIC_SAMPLES="${FABRIC_SAMPLES:-$HOME/fabric-samples}"
export TEST_NETWORK_HOME="${TEST_NETWORK_HOME:-$FABRIC_SAMPLES/test-network}"
export CHANNEL_NAME="${CHANNEL_NAME:-mychannel}"
export CC_NAME="${CC_NAME:-asset-approval}"

if [ ! -x "${TEST_NETWORK_HOME}/network.sh" ]; then
  echo "ERREUR : ${TEST_NETWORK_HOME}/network.sh introuvable." >&2
  echo "Installez fabric-samples (voir setup/README.md) ou exportez FABRIC_SAMPLES." >&2
  exit 1
fi
# Binaires peer, osnadmin, configtxgen, fabric-ca-client fournis par install-fabric.sh
export PATH="${FABRIC_SAMPLES}/bin:${PATH}"
