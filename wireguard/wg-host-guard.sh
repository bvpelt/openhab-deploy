#!/bin/bash
# Tweede verdedigingslinie op de Docker-host voor de wireguard-user container.
# Beleid: de user-container mag alleen TCP 8123 op Home Assistant bereiken
# (HA draait op deze host, 192.168.2.34). Al het andere LAN-/host-verkeer wordt gedropt.
set -euo pipefail

USER_IP="172.20.1.3"       # container-IP (USER_DOCKER_IP in .env)
HOST_IP="192.168.2.34"     # LAN-adres van de host = Home Assistant
HA_PORT="8123"

FWD="WG-USER-GUARD"        # doorgestuurd verkeer (container -> LAN/internet, of naar andere containers)
INP="WG-USER-GUARD-IN"     # verkeer van de container naar de host zelf
LOG_PREFIX_FWD="HOSTGUARD-FWD-DROP: "
LOG_PREFIX_IN="HOSTGUARD-IN-DROP: "

ipt() { iptables -w "$@"; }

# Koppel een keten bovenaan een bovenliggende keten (idempotent).
link() {  # link <parent-chain> <child-chain>
    ipt -C "$1" -s "$USER_IP" -j "$2" 2>/dev/null || ipt -I "$1" 1 -s "$USER_IP" -j "$2"
}

up() {
    # --- Doorgestuurd verkeer (FORWARD via DOCKER-USER) ---
    ipt -N "$FWD" 2>/dev/null || true
    ipt -F "$FWD"

    # Alleen nodig als HA een container met gepubliceerde poort is:
    # na de DNAT is de bestemming een 172.x-adres, dus match op het oorspronkelijke doel.
    ipt -A "$FWD" -p tcp -m conntrack --ctstate DNAT \
        --ctorigdst "$HOST_IP" --ctorigdstport "$HA_PORT" -j ACCEPT

    # Alle private/LAN-bestemmingen blokkeren (ook andere containers en het admin-netwerk).
    # Internet (de versleutelde WireGuard-pakketten naar de client) blijft toegestaan.
    ipt -A "$FWD" -d 10.0.0.0/8     -m limit --limit 5/min -j LOG --log-prefix "$LOG_PREFIX_FWD"
    ipt -A "$FWD" -d 10.0.0.0/8     -j DROP
    ipt -A "$FWD" -d 172.16.0.0/12  -j DROP
    ipt -A "$FWD" -d 192.168.0.0/16 -j DROP
    ipt -A "$FWD" -d 169.254.0.0/16 -j DROP
    ipt -A "$FWD" -j RETURN

    # --- Verkeer naar de host zelf (INPUT) ---
    ipt -N "$INP" 2>/dev/null || true
    ipt -F "$INP"

    # Antwoorden op verkeer dat de host zelf is gestart
    ipt -A "$INP" -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

    # Home Assistant: uitsluitend TCP 8123 op het LAN-adres van de host
    ipt -A "$INP" -d "$HOST_IP" -p tcp --dport "$HA_PORT" -j ACCEPT

    # Al het andere richting de host (SSH, DNS, Docker-gateway 172.20.x.1, andere poorten): loggen en droppen
    ipt -A "$INP" -m limit --limit 5/min --limit-burst 10 -j LOG --log-prefix "$LOG_PREFIX_IN"
    ipt -A "$INP" -j DROP

    # --- Koppelen ---
    ipt -N DOCKER-USER 2>/dev/null || true
    link DOCKER-USER "$FWD"
    link INPUT "$INP"

    echo "Host-guard geactiveerd (HA ${HOST_IP}:${HA_PORT} toegestaan voor ${USER_IP})"
}

down() {
    for p in DOCKER-USER INPUT; do
        for c in "$FWD" "$INP"; do
            while ipt -D "$p" -s "$USER_IP" -j "$c" 2>/dev/null; do :; done
        done
    done
    for c in "$FWD" "$INP"; do
        if ipt -nL "$c" >/dev/null 2>&1; then
            ipt -F "$c"
            ipt -X "$c"
        fi
    done
    echo "Host-guard verwijderd"
}

case "${1:-}" in
    up)   up ;;
    down) down ;;
    *)    echo "Gebruik: $0 {up|down}" >&2; exit 1 ;;
esac