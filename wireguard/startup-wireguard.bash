#!/usr/bin/env bash

set -euo pipefail

BASE_DIR="/home/bvpelt/Develop/openhab-deploy/wireguard"  # home config
# BASE_DIR="/home/bvpelt/Develop/openhab-deploy/wireguard"

echo "=================================="
echo " WireGuard Docker deployment"
echo "=================================="

cd "$BASE_DIR"

# Controleer configuratie
if [[ ! -f .env ]]; then
    echo "ERROR: .env ontbreekt"
    exit 1
fi

# Docker controleren
if ! docker info >/dev/null 2>&1; then
    echo "ERROR: Docker is niet beschikbaar"
    exit 1
fi

# WireGuard kernelmodule controleren
if ! sudo modprobe wireguard; then
    echo "ERROR: WireGuard kernelmodule niet beschikbaar"
    exit 1
fi

# IP forwarding inschakelen
sudo sysctl -w net.ipv4.ip_forward=1

# Permanent maken
sudo tee /etc/sysctl.d/99-wireguard.conf >/dev/null <<EOF
net.ipv4.ip_forward=1
EOF

sudo sysctl --system >/dev/null

# Configuratiemappen aanmaken
mkdir -p admin/config
mkdir -p user/config

# Rechten instellen
PUID=$(grep '^PUID=' .env | cut -d= -f2)
PGID=$(grep '^PGID=' .env | cut -d= -f2)

sudo chown -R "$PUID:$PGID" admin user
chmod 700 admin/config user/config

# Docker images ophalen
docker compose pull

# Containers starten
docker compose up -d

echo
echo "WireGuard containers gestart."
echo

docker compose ps

echo
echo "Peer-configuraties:"
echo "$BASE_DIR/admin/config"
echo "$BASE_DIR/user/config"
