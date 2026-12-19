#!/bin/bash
# Draait IN de admin-container via wg-quick (PreUp / PostUp / PostDown).
# Beleid: admin mag het hele LAN en andere admin-peers bereiken, verder niets.
set -euo pipefail

WG_IF="wg0"
VPN_SUBNET="10.13.13.0/24"
LAN_SUBNET="192.168.2.0/24"
WG_PORT="51820"

FWD_CHAIN="VPN-ACL"
IN_CHAIN="VPN-IN"
LOG_PREFIX="ADMIN-DROP: "

ipt()  { iptables  -w "$@"; }
ip6t() { ip6tables -w "$@" 2>/dev/null || true; }

lock() {
    ipt  -P FORWARD DROP
    ip6t -P FORWARD DROP
}

unlink_all() {
    while ipt -D FORWARD -i "$WG_IF" -j "$FWD_CHAIN" 2>/dev/null; do :; done
    while ipt -D FORWARD -o "$WG_IF" -j "$FWD_CHAIN" 2>/dev/null; do :; done
    while ipt -D INPUT -j "$IN_CHAIN" 2>/dev/null; do :; done
    while ipt -t nat -D POSTROUTING -s "$VPN_SUBNET" -d "$LAN_SUBNET" -j MASQUERADE 2>/dev/null; do :; done
}

up() {
    lock
    unlink_all

    # FORWARD-ACL
    ipt -N "$FWD_CHAIN" 2>/dev/null || true
    ipt -F "$FWD_CHAIN"
    ipt -A "$FWD_CHAIN" -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
    ipt -A "$FWD_CHAIN" -i "$WG_IF" -s "$VPN_SUBNET" -d "$LAN_SUBNET" -j ACCEPT
    ipt -A "$FWD_CHAIN" -i "$WG_IF" -s "$VPN_SUBNET" -d "$VPN_SUBNET" -j ACCEPT
    ipt -A "$FWD_CHAIN" -m limit --limit 5/min --limit-burst 10 \
        -j LOG --log-prefix "$LOG_PREFIX"
    ipt -A "$FWD_CHAIN" -j DROP

    # INPUT-ACL (admin gebruikt CoreDNS in de container bij PEERDNS=auto)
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
        -j LOG --log-prefix "ADMIN-INPUT-DROP: "
    ipt -A "$IN_CHAIN" -j DROP

    # NAT VPN -> LAN
    ipt -t nat -A POSTROUTING -s "$VPN_SUBNET" -d "$LAN_SUBNET" -j MASQUERADE

    # Koppelen
    ipt -I FORWARD 1 -o "$WG_IF" -j "$FWD_CHAIN"
    ipt -I FORWARD 1 -i "$WG_IF" -j "$FWD_CHAIN"
    ipt -I INPUT   1 -j "$IN_CHAIN"
    ipt -P INPUT DROP

    echo "ADMIN firewall geactiveerd"
}

down() {
    unlink_all
    for c in "$FWD_CHAIN" "$IN_CHAIN"; do
        if ipt -nL "$c" >/dev/null 2>&1; then
            ipt -F "$c"
            ipt -X "$c"
        fi
    done
    lock
    echo "ADMIN firewall verwijderd (policy blijft DROP)"
}

case "${1:-}" in
    lock) lock ;;
    up)   up ;;
    down) down ;;
    *)    echo "Gebruik: $0 {lock|up|down}" >&2; exit 1 ;;
esac