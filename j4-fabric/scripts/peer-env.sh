#!/usr/bin/env bash
# Configure le CLI « peer » pour agir en tant qu'admin d'Org1 ou d'Org2.
#   source scripts/peer-env.sh org1   |   source scripts/peer-env.sh org2
# (à SOURCER : les variables doivent rester dans votre shell)
_J4_SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export FABRIC_SAMPLES="${FABRIC_SAMPLES:-$HOME/fabric-samples}"
export TEST_NETWORK_HOME="${TEST_NETWORK_HOME:-$FABRIC_SAMPLES/test-network}"
export PATH="${FABRIC_SAMPLES}/bin:${PATH}"
export FABRIC_CFG_PATH="${FABRIC_SAMPLES}/config"
export CHANNEL_NAME="${CHANNEL_NAME:-mychannel}"
export CC_NAME="${CC_NAME:-asset-approval}"

_ORGS="${TEST_NETWORK_HOME}/organizations"
export ORDERER_CA="${_ORGS}/ordererOrganizations/example.com/tlsca/tlsca.example.com-cert.pem"
export PEER0_ORG1_CA="${_ORGS}/peerOrganizations/org1.example.com/tlsca/tlsca.org1.example.com-cert.pem"
export PEER0_ORG2_CA="${_ORGS}/peerOrganizations/org2.example.com/tlsca/tlsca.org2.example.com-cert.pem"
export CORE_PEER_TLS_ENABLED=true

case "${1:-org1}" in
  org1)
    export CORE_PEER_LOCALMSPID=Org1MSP
    export CORE_PEER_TLS_ROOTCERT_FILE="${PEER0_ORG1_CA}"
    export CORE_PEER_MSPCONFIGPATH="${_ORGS}/peerOrganizations/org1.example.com/users/Admin@org1.example.com/msp"
    export CORE_PEER_ADDRESS=localhost:7051 ;;
  org2)
    export CORE_PEER_LOCALMSPID=Org2MSP
    export CORE_PEER_TLS_ROOTCERT_FILE="${PEER0_ORG2_CA}"
    export CORE_PEER_MSPCONFIGPATH="${_ORGS}/peerOrganizations/org2.example.com/users/Admin@org2.example.com/msp"
    export CORE_PEER_ADDRESS=localhost:9051 ;;
  *) echo "Usage : source peer-env.sh org1|org2" >&2; return 1 2>/dev/null || exit 1 ;;
esac

# Raccourci : invoke endossé par les DEUX peers (obligatoire avec AND(Org1, Org2))
cc_invoke() {
  peer chaincode invoke -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com \
    --tls --cafile "${ORDERER_CA}" -C "${CHANNEL_NAME}" -n "${CC_NAME}" \
    --peerAddresses localhost:7051 --tlsRootCertFiles "${PEER0_ORG1_CA}" \
    --peerAddresses localhost:9051 --tlsRootCertFiles "${PEER0_ORG2_CA}" \
    --waitForEvent -c "$1"
}
# Raccourci : query (evaluate) sur le peer courant
cc_query() {
  peer chaincode query -C "${CHANNEL_NAME}" -n "${CC_NAME}" -c "$1"
}
echo "CLI peer configuré pour ${CORE_PEER_LOCALMSPID} (${CORE_PEER_ADDRESS}). Fonctions : cc_invoke '<json>', cc_query '<json>'"
