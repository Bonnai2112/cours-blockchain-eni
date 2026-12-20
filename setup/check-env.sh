#!/usr/bin/env bash
# Vérifie les prérequis de la semaine « Smart contracts et blockchain ».
#   ./check-env.sh          -> tout vérifier
#   ./check-env.sh j4       -> seulement ce qui sert au jour 4 (Fabric)
# Code de sortie = nombre de vérifications en échec.
set -uo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
source "${DIR}/versions.env"
SCOPE="${1:-all}"
FAIL=0; WARN=0

ok()   { printf '  \033[32m[OK]\033[0m   %s\n' "$1"; }
ko()   { printf '  \033[31m[KO]\033[0m   %s\n' "$1"; FAIL=$((FAIL+1)); }
warn() { printf '  \033[33m[WARN]\033[0m %s\n' "$1"; WARN=$((WARN+1)); }

major() { echo "$1" | grep -oE '[0-9]+' | head -1; }

check_cmd_version() { # nom commande version_min
  local name="$1" cmd="$2" min="$3" out v
  if ! out=$(eval "$cmd" 2>&1); then ko "$name absent ($cmd)"; return; fi
  v=$(major "$out")
  if [ -n "$v" ] && [ "$v" -ge "$min" ]; then ok "$name $(echo "$out" | head -1)"; else ko "$name version >= $min requise (trouvé : $(echo "$out" | head -1))"; fi
}

echo "== Outils de base"
command -v git >/dev/null && ok "git $(git --version | awk '{print $3}')" || ko "git absent"
command -v curl >/dev/null && ok "curl" || ko "curl absent"
command -v jq >/dev/null && ok "jq $(jq --version)" || ko "jq absent (requis par le test-network Fabric)"

if [ "$SCOPE" = "all" ]; then
  echo "== JavaScript / Hardhat (J1-J3)"
  check_cmd_version "Node.js" "node --version | tr -d v" "$NODE_MAJOR"
  command -v npm >/dev/null && ok "npm $(npm --version)" || ko "npm absent"
  echo "== Sécurité (J3)"
  py_minor=$(python3 -c 'import sys;print(sys.version_info[1])' 2>/dev/null || echo 0)
  [ "$py_minor" -ge 10 ] && ok "Python 3.$py_minor (>= 3.10 requis par Slither)" || ko "Python >= 3.10 requis par Slither"
  command -v slither >/dev/null && ok "slither $(slither --version 2>/dev/null)" || ko "slither absent (pipx install slither-analyzer)"
  command -v solc-select >/dev/null && ok "solc-select" || warn "solc-select absent (pratique pour Slither)"
fi

echo "== Java (J4)"
check_cmd_version "Java (JDK)" "javac -version 2>&1 | grep -E '^javac' | awk '{print \$2}'" "$JAVA_MAJOR"
if command -v gradle >/dev/null; then ok "gradle $(gradle --version 2>/dev/null | awk '/^Gradle/{print $2}')"; else warn "gradle absent : les projets fournissent ./gradlew (téléchargement au 1er lancement)"; fi

echo "== Docker (J4)"
if command -v docker >/dev/null; then
  ok "docker $(docker --version | awk '{print $3}' | tr -d ,)"
  if docker info >/dev/null 2>&1; then ok "démon Docker joignable"; else ko "démon Docker injoignable (docker info)"; fi
  docker compose version >/dev/null 2>&1 && ok "docker compose $(docker compose version --short)" || ko "plugin docker compose v2 absent"
  mem=$(docker info --format '{{.MemTotal}}' 2>/dev/null | grep -E '^[0-9]+$' || true)
  if ! docker info >/dev/null 2>&1 || [ -z "$mem" ]; then :; elif [ "$mem" -ge $((6*1024*1024*1024)) ]; then ok "mémoire Docker $((mem/1024/1024/1024)) Go"; else warn "mémoire Docker < 6 Go : le test-network + chaincode Java peut être lent"; fi
else
  ko "docker absent"
fi

echo "== Hyperledger Fabric ${FABRIC_VERSION} (J4)"
FS="${FABRIC_SAMPLES:-$HOME/fabric-samples}"
if [ -x "$FS/test-network/network.sh" ]; then ok "fabric-samples : $FS"; else ko "fabric-samples introuvable ($FS) : lancer setup/install-fabric-env.sh"; fi
if [ -x "$FS/bin/peer" ]; then
  pv=$("$FS/bin/peer" version 2>/dev/null | sed -ne 's/^ Version: //p')
  [ "$pv" = "$FABRIC_VERSION" ] && ok "binaire peer $pv" || warn "binaire peer $pv (attendu $FABRIC_VERSION)"
else
  ko "binaire peer absent ($FS/bin)"
fi
[ -x "$FS/bin/fabric-ca-client" ] && ok "fabric-ca-client" || ko "fabric-ca-client absent (requis par network.sh -ca)"
if docker info >/dev/null 2>&1; then
  for img in "hyperledger/fabric-peer:${FABRIC_VERSION}" "hyperledger/fabric-orderer:${FABRIC_VERSION}" \
             "hyperledger/fabric-ccenv:${FABRIC_VERSION}" "hyperledger/fabric-baseos:${FABRIC_VERSION}" \
             "hyperledger/fabric-ca:${FABRIC_CA_VERSION}" "hyperledger/fabric-javaenv:${FABRIC_JAVAENV_TAG}" \
             "hyperledger/fabric-peer:latest" "couchdb:${COUCHDB_VERSION}" "busybox:latest"; do
    docker image inspect "$img" >/dev/null 2>&1 && ok "image $img" || ko "image $img non préchargée"
  done
fi

echo "== Navigateur (J1-J2) : à vérifier manuellement"
echo "  - Remix IDE accessible : https://remix.ethereum.org (plugin LearnEth activé)"
echo "  - Extension MetaMask installée, phrase de récupération de TEST uniquement"

echo
if [ "$FAIL" -eq 0 ]; then echo "Environnement prêt ($WARN avertissement(s))."; else echo "$FAIL vérification(s) en échec, $WARN avertissement(s)."; fi
exit "$FAIL"
