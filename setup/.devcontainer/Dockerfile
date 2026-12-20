# Environnement de la formation « Smart contracts et blockchain » (J1 à J4)
# Base : image Dev Containers Java 21 (Debian) ; Node 22, Docker-in-Docker et Python ajoutés par features.
FROM mcr.microsoft.com/devcontainers/java:21-bookworm

# jq : requis par les scripts du test-network Fabric ; pipx : installation isolée de Slither
RUN apt-get update \
 && export DEBIAN_FRONTEND=noninteractive \
 && apt-get install -y --no-install-recommends jq pipx unzip \
 && apt-get clean && rm -rf /var/lib/apt/lists/*
