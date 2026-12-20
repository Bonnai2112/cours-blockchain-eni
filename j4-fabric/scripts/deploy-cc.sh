#!/usr/bin/env bash
# Package / install / approve (Org1 puis Org2) / commit du chaincode Java asset-approval
# avec la politique d'endossement AND(Org1, Org2).
#
#   ./deploy-cc.sh                       -> déploie la solution (version 1.0, séquence 1)
#   CC_SRC=starter ./deploy-cc.sh        -> déploie votre code du dossier starter/
#   CC_VERSION=1.1 CC_SEQUENCE=2 ./deploy-cc.sh   -> mise à jour du chaincode
set -euo pipefail
source "$(dirname "$0")/common.sh"

CC_SRC="${CC_SRC:-solution}"
CC_PATH="${CC_PATH:-${J4_DIR}/${CC_SRC}/asset-approval-chaincode}"
CC_VERSION="${CC_VERSION:-1.0}"
CC_SEQUENCE="${CC_SEQUENCE:-1}"
CC_POLICY="${CC_POLICY:-AND('Org1MSP.peer','Org2MSP.peer')}"

# packageCC.sh exécute « ./gradlew installDist » puis empaquette build/install/${CC_NAME} :
# le rootProject.name Gradle lit CHAINCODE_NAME (voir settings.gradle).
export CHAINCODE_NAME="${CC_NAME}"
chmod +x "${CC_PATH}/gradlew"

cd "${TEST_NETWORK_HOME}"
echo ">>> deployCC ${CC_NAME} v${CC_VERSION} seq ${CC_SEQUENCE} depuis ${CC_PATH}"
echo ">>> politique d'endossement : ${CC_POLICY}"
./network.sh deployCC \
  -c "${CHANNEL_NAME}" \
  -ccn "${CC_NAME}" \
  -ccp "${CC_PATH}" \
  -ccl java \
  -ccv "${CC_VERSION}" \
  -ccs "${CC_SEQUENCE}" \
  -ccep "${CC_POLICY}"

echo
echo "Chaincode committé. Vérification :"
echo "  source $(dirname "$0")/peer-env.sh org1 && peer lifecycle chaincode querycommitted -C ${CHANNEL_NAME} -n ${CC_NAME}"
