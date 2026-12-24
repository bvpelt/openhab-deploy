#!/bin/bash
# Draait IN de user-container via wg-quick (PreUp / PostUp / PostDown).
# Beleid: user mag alleen TARGET_IP (standaard 192.168.2.34) op TCP TARGET_PORT
# (standaard 8123) in het LAN en andere user-peers bereiken;
# bij TUNNEL_MODE=full ook uitgaand internet via eth+.
set -euo pipefail

WG_IF="wg0"
RAW_VPN_SUBNET="${USER_SUBNET:-10.13.14.0}"
VPN_SUBNET="${RAW_VPN_SUBNET%/*}/24"
LAN_SUBNET="${LAN_SUBNET:-192.168.2.0/24}"
TARGET_IP="${USER_TARGET:-192.168.2.34}"
TARGET_PORT="${USER_TARGET_PORT:-8123}"
WG_PORT="51820"
TUNNEL_MODE="${TUNNEL_MODE:-split}"

FWD_CHAIN="VPN-ACL"
IN_CHAIN="VPN-IN"
LOG_PREFIX="USER-DROP: "

ipt()  { iptables  -w "$@"; }
ip6t() { ip6tables -w "$@" 2>/dev/null || true; }

lock() {
    ipt  -P FORWARD DROP
    ip6t -P FORWARD DROP
}

apply_routes() {
    ip link show "$WG_IF" >/dev/null 2>&1 || return 0

    # Laat LAN- en TARGET_IP-routing via de container-defaultroute (eth0/gateway) lopen.
    # In split-modus geen default-route via wg0 achterlaten.
    if [[ "$TUNNEL_MODE" != "full" ]]; then
        ip route del default dev "$WG_IF" 2>/dev/null || true
    fi
}

cleanup_routes() {
    ip route del default dev "$WG_IF" 2>/dev/null || true
}

unlink_all() {
    while ipt -D FORWARD -i "$WG_IF" -j "$FWD_CHAIN" 2>/dev/null; do :; done
    while ipt -D FORWARD -o "$WG_IF" -j "$FWD_CHAIN" 2>/dev/null; do :; done
    while ipt -D INPUT -j "$IN_CHAIN" 2>/dev/null; do :; done

    while ipt -t nat -D POSTROUTING -s "$VPN_SUBNET" -d "$TARGET_IP" -p tcp --dport "$TARGET_PORT" -o eth+ -j MASQUERADE 2>/dev/null; do :; done
    while ipt -t nat -D POSTROUTING -s "$VPN_SUBNET" -d "$TARGET_IP" -p tcp --dport "$TARGET_PORT" -j MASQUERADE 2>/dev/null; do :; done
    while ipt -t nat -D POSTROUTING -s "$VPN_SUBNET" -d "$LAN_SUBNET" -j MASQUERADE 2>/dev/null; do :; done
    while ipt -t nat -D POSTROUTING -s "$VPN_SUBNET" -o eth+ -j MASQUERADE 2>/dev/null; do :; done
}

up() {
    lock
    unlink_all
    apply_routes

    # FORWARD-ACL (strikte allowlist: alleen TARGET_IP:TARGET_PORT en peers)
    ipt -N "$FWD_CHAIN" 2>/dev/null || true
    ipt -F "$FWD_CHAIN"
    ipt -A "$FWD_CHAIN" -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
    ipt -A "$FWD_CHAIN" -i "$WG_IF" -s "$VPN_SUBNET" -d "$VPN_SUBNET" -j ACCEPT
    ipt -A "$FWD_CHAIN" -i "$WG_IF" -s "$VPN_SUBNET" -d "$TARGET_IP" -p tcp --dport "$TARGET_PORT" -j ACCEPT
    if [[ "$TUNNEL_MODE" == "full" ]]; then
        ipt -A "$FWD_CHAIN" -i "$WG_IF" -s "$VPN_SUBNET" -o eth+ -j ACCEPT
    fi
    ipt -A "$FWD_CHAIN" -m limit --limit 5/min --limit-burst 10 \
        -j LOG --log-prefix "$LOG_PREFIX"
    ipt -A "$FWD_CHAIN" -j DROP

    # INPUT-ACL (alleen WireGuard, ICMP echo-request en DNS voor peers)
    ipt -N "$IN_CHAIN" 2>/dev/null || true
    ipt -F "$IN_CHAIN"
    ipt -A "$IN_CHAIN" -i lo -j ACCEPT
    ipt -A "$IN_CHAIN" -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
    ipt -A "$IN_CHAIN" -p udp --dport "$WG_PORT" -j ACCEPT
    ipt -A "$IN_CHAIN" -i "$WG_IF" -s "$VPN_SUBNET" -p udp --dport 53 -j ACCEPT
    ipt -A "$IN_CHAIN" -i "$WG_IF" -s "$VPN_SUBNET" -p tcp --dport 53 -j ACCEPT
    ipt -A "$IN_CHAIN" -i "$WG_IF" -s "$VPN_SUBNET" -p icmp --icmp-type echo-request \
        -m limit --limit 5/s -j ACCEPT
    ipt -A "$IN_CHAIN" -i "$WG_IF" -m limit --limit 5/min --limit-burst 10 \
        -j LOG --log-prefix "USER-INPUT-DROP: "
    ipt -A "$IN_CHAIN" -j DROP

    # NAT
    ipt -t nat -A POSTROUTING -s "$VPN_SUBNET" -d "$TARGET_IP" -p tcp --dport "$TARGET_PORT" -o eth+ -j MASQUERADE
    if [[ "$TUNNEL_MODE" == "full" ]]; then
        ipt -t nat -A POSTROUTING -s "$VPN_SUBNET" -o eth+ -j MASQUERADE
    fi

    # Koppelen
    ipt -I FORWARD 1 -o "$WG_IF" -j "$FWD_CHAIN"
    ipt -I FORWARD 1 -i "$WG_IF" -j "$FWD_CHAIN"
    ipt -I INPUT   1 -j "$IN_CHAIN"
    ipt -P INPUT DROP

    echo "USER firewall geactiveerd (modus: $TUNNEL_MODE, doel: ${TARGET_IP}:${TARGET_PORT})"
}

down() {
    unlink_all
    cleanup_routes
    for c in "$FWD_CHAIN" "$IN_CHAIN"; do
        if ipt -nL "$c" >/dev/null 2>&1; then
            ipt -F "$c"
            ipt -X "$c"
        fi
    done
    lock
    echo "USER firewall verwijderd (policy blijft DROP)"
}

case "${1:-}" in
    lock) lock ;;
    up)   up ;;
    down) down ;;
    *)    echo "Gebruik: $0 {lock|up|down}" >&2; exit 1 ;;
esac
