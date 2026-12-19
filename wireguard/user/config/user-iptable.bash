#!/bin/bash
# Draait IN de user-container via wg-quick (PreUp / PostUp / PostDown).
# Beleid: de user-tunnel mag uitsluitend TCP 8123 op Home Assistant bereiken.
set -euo pipefail

WG_IF="wg0"
VPN_SUBNET="10.13.14.0/24"
HA_IP="192.168.2.34"
HA_PORT="8123"
WG_PORT="51820"

FWD_CHAIN="VPN-ACL"     # doorgestuurd verkeer (VPN <-> rest)
IN_CHAIN="VPN-IN"       # verkeer voor de container zelf
LOG_PREFIX="USER-DROP: "

ipt()  { iptables  -w "$@"; }
ip6t() { ip6tables -w "$@" 2>/dev/null || true; }   # IPv6 is optioneel aanwezig

# Fail-closed: zonder geladen regels wordt niets doorgestuurd.
lock() {
    ipt  -P FORWARD DROP
    ip6t -P FORWARD DROP
}

# Haal alle koppelingen weg, zodat up/down herhaalbaar (idempotent) zijn.
unlink_all() {
    while ipt -D FORWARD -i "$WG_IF" -j "$FWD_CHAIN" 2>/dev/null; do :; done
    while ipt -D FORWARD -o "$WG_IF" -j "$FWD_CHAIN" 2>/dev/null; do :; done
    while ipt -D INPUT -j "$IN_CHAIN" 2>/dev/null; do :; done
    while ipt -t nat -D POSTROUTING -s "$VPN_SUBNET" -d "$HA_IP" \
              -p tcp --dport "$HA_PORT" -j MASQUERADE 2>/dev/null; do :; done
}

up() {
    # 1. Eerst dichtzetten, dan pas regels opbouwen.
    lock
    unlink_all

    # 2. FORWARD-ACL
    ipt -N "$FWD_CHAIN" 2>/dev/null || true
    ipt -F "$FWD_CHAIN"

    # Retourverkeer en bijbehorende ICMP-foutmeldingen
    ipt -A "$FWD_CHAIN" -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

    # USER mag uitsluitend Home Assistant bereiken (bron alleen uit het VPN-subnet)
    ipt -A "$FWD_CHAIN" -i "$WG_IF" -s "$VPN_SUBNET" -d "$HA_IP" \
        -p tcp --dport "$HA_PORT" -j ACCEPT

    # Alles anders: loggen (beperkt) en droppen
    ipt -A "$FWD_CHAIN" -m limit --limit 5/min --limit-burst 10 \
        -j LOG --log-prefix "$LOG_PREFIX"
    ipt -A "$FWD_CHAIN" -j DROP

    # 3. INPUT-ACL: wat de container zelf mag ontvangen
    ipt -N "$IN_CHAIN" 2>/dev/null || true
    ipt -F "$IN_CHAIN"
    ipt -A "$IN_CHAIN" -i lo -j ACCEPT
    ipt -A "$IN_CHAIN" -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
    ipt -A "$IN_CHAIN" -p udp --dport "$WG_PORT" -j ACCEPT      # WireGuard-handshake
    # Geen DNS/HTTP/SSH vanaf de tunnel naar de container zelf (USER_DNS is publiek)
    ipt -A "$IN_CHAIN" -i "$WG_IF" -m limit --limit 5/min --limit-burst 10 \
        -j LOG --log-prefix "USER-INPUT-DROP: "
    ipt -A "$IN_CHAIN" -j DROP

    # 4. NAT alleen voor het toegestane verkeer (niet het hele LAN)
    ipt -t nat -A POSTROUTING -s "$VPN_SUBNET" -d "$HA_IP" \
        -p tcp --dport "$HA_PORT" -j MASQUERADE

    # 5. Koppelen vóór alle overige regels
    ipt -I FORWARD 1 -o "$WG_IF" -j "$FWD_CHAIN"
    ipt -I FORWARD 1 -i "$WG_IF" -j "$FWD_CHAIN"
    ipt -I INPUT   1 -j "$IN_CHAIN"

    # 6. INPUT-policy pas als laatste, zodat de handshake niet wegvalt
    ipt -P INPUT DROP

    echo "USER firewall geactiveerd"
}

down() {
    unlink_all
    for c in "$FWD_CHAIN" "$IN_CHAIN"; do
        if ipt -nL "$c" >/dev/null 2>&1; then
            ipt -F "$c"
            ipt -X "$c"
        fi
    done
    # Policies blijven bewust op DROP: fail-closed
    lock
    echo "USER firewall verwijderd (policy blijft DROP)"
}

case "${1:-}" in
    lock) lock ;;
    up)   up ;;
    down) down ;;
    *)    echo "Gebruik: $0 {lock|up|down}" >&2; exit 1 ;;
esac