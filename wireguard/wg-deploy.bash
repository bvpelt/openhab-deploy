#!/usr/bin/env bash
# Beheer van de WireGuard docker-compose omgeving.
# Gebruik: ./wg-deploy.sh {start|stop|status}

set -euo pipefail

# Standaard de map waarin dit script staat. Overschrijven kan met:
#   BASE_DIR=/ander/pad ./wg-deploy.sh start
BASE_DIR="${BASE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
CONTAINERS=(wireguard-admin wireguard-user)

usage() {
    cat <<EOF
Gebruik: $(basename "$0") <optie>

Opties:
  start    Controleer de omgeving, haal images op en start de containers
  stop     Stop de containers en verwijder de containers en netwerken
  status   Toon de status van de containers en de WireGuard-peers

Configuratie: $BASE_DIR/.env
EOF
}

# Geen optie of onbekende optie: toon de mogelijkheden en stop
case "${1:-}" in
    start|stop|status) ;;
    *) usage; exit 1 ;;
esac

cd "$BASE_DIR"

# Alle variabelen uit .env beschikbaar maken als environment variabelen
if [[ ! -f .env ]]; then
    echo "ERROR: $BASE_DIR/.env ontbreekt" >&2
    exit 1
fi
set -a
# shellcheck disable=SC1091
source ./.env
set +a

check_docker() {
    if ! docker info >/dev/null 2>&1; then
        echo "ERROR: Docker is niet beschikbaar" >&2
        exit 1
    fi
}

do_start() {
    echo "=================================="
    echo " WireGuard Docker: start"
    echo "=================================="

    check_docker

    # De container laadt geen kernelmodules meer (SYS_MODULE is verwijderd),
    # dus WireGuard moet in de host-kernel beschikbaar zijn.
    if ! sudo modprobe wireguard; then
        echo "ERROR: WireGuard kernelmodule niet beschikbaar" >&2
        exit 1
    fi

    # IP forwarding inschakelen, ook permanent
    sudo sysctl -w net.ipv4.ip_forward=1 >/dev/null
    sudo tee /etc/sysctl.d/99-wireguard.conf >/dev/null <<EOF
net.ipv4.ip_forward=1
EOF
    sudo sysctl --system >/dev/null

    # Configuratiemappen en rechten (PUID/PGID komen uit .env)
    mkdir -p admin/config user/config
    sudo chown -R "${PUID}:${PGID}" admin user
    chmod 700 admin/config user/config

    # Firewallscripts uitvoerbaar maken als ze er staan
    for f in admin/config/admin-iptable.bash user/config/user-iptable.bash; do
        [[ -f "$f" ]] && chmod 750 "$f"
    done

    docker compose pull
    docker compose up -d

    echo
    echo "WireGuard containers gestart."
    echo
    docker compose ps
    echo
    echo "Peer-configuraties:"
    echo "  $BASE_DIR/admin/config"
    echo "  $BASE_DIR/user/config"
}

do_stop() {
    echo "=================================="
    echo " WireGuard Docker: stop"
    echo "=================================="

    check_docker
    docker compose down

    echo
    echo "WireGuard containers gestopt."
}

do_status() {
    echo "=================================="
    echo " WireGuard Docker: status"
    echo "=================================="

    check_docker
    docker compose ps

    for c in "${CONTAINERS[@]}"; do
        echo
        echo "--- $c"
        if [[ "$(docker inspect -f '{{.State.Running}}' "$c" 2>/dev/null || echo false)" != "true" ]]; then
            echo "container draait niet"
            continue
        fi
        echo "Laatste handshake per peer (publieke sleutel ingekort):"
        docker exec "$c" wg show wg0 latest-handshakes 2>/dev/null | \
            awk '{ if ($2 == 0) t="nooit"; else t=strftime("%Y-%m-%d %H:%M:%S", $2);
                   printf "  %s...  %s\n", substr($1,1,8), t }' || true
        echo "Verkeer per peer:"
        docker exec "$c" wg show wg0 transfer 2>/dev/null | \
            awk '{ printf "  %s...  rx=%.1f MiB  tx=%.1f MiB\n", substr($1,1,8), $2/1048576, $3/1048576 }' || true
        echo "Firewall-policies:"
        docker exec "$c" iptables -S 2>/dev/null | grep '^-P' | sed 's/^/  /' || true
    done
}

case "$1" in
    start)  do_start ;;
    stop)   do_stop ;;
    status) do_status ;;
esac