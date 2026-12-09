#!/bin/bash
# setup_homeassistant.sh — installeer Home Assistant (Container) op een Linux-PC
set -euo pipefail

# --- Configuratie ---
HA_DIR="/home/bvpelt/Develop/openhab-deploy/homeassistant"
TZ="Europe/Amsterdam"

# --- Vereisten ---
if ! command -v docker &>/dev/null; then
  echo "Docker niet gevonden. Installeer eerst Docker (docker.io of docker-ce)."
  exit 1
fi

sudo mkdir -p "$HA_DIR/config"
sudo chown -R 1000:1000 "$HA_DIR/config"

# --- docker-compose.yml aanmaken ---
cat > "$HA_DIR/docker-compose.yml" <<EOF
services:
  homeassistant:
    container_name: homeassistant
    image: ghcr.io/home-assistant/home-assistant:stable
    volumes:
      - $HA_DIR/config:/config
      - /etc/localtime:/etc/localtime:ro
    restart: unless-stopped
    privileged: true
    network_mode: host   # nodig voor Bluetooth (Casambi) en UPnP; poort 8123 zit hiermee rechtstreeks op de host
    environment:
      - TZ=$TZ

  cloudflared:
    container_name: cloudflared
    image: cloudflare/cloudflared:latest
    restart: unless-stopped
    command: tunnel run
    environment:
      - TUNNEL_TOKEN=${CLOUDFLARE_TUNNEL_TOKEN}
EOF

echo "Mapstructuur aangemaakt in $HA_DIR"
echo "Start daarna met: cd $HA_DIR && sudo docker compose up -d"