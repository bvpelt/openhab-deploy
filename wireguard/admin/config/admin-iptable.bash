#!/bin/bash
set -euo pipefail

CHAIN="VPN-ACL"
WG_IF="wg0"
VPN_SUBNET="10.13.13.0/24"
LAN_SUBNET="192.168.2.0/24"

up() {
    # Maak de eigen keten aan als deze nog niet bestaat.
    iptables -w -N "$CHAIN" 2>/dev/null || true

    # Verwijder oude regels uit onze eigen keten.
    iptables -w -F "$CHAIN"

    # Bestaande verbindingen en retourverkeer toestaan.
    iptables -w -A "$CHAIN" \
        -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

    # ADMIN mag het volledige LAN bereiken.
    iptables -w -A "$CHAIN" \
        -i "$WG_IF" \
        -s "$VPN_SUBNET" \
        -d "$LAN_SUBNET" -j ACCEPT

    # ADMIN-peers mogen onderling communiceren.
    iptables -w -A "$CHAIN" \
        -i "$WG_IF" \
        -s "$VPN_SUBNET" \
        -d "$VPN_SUBNET" -j ACCEPT

    # Alles wat niet expliciet toegestaan is blokkeren.
    iptables -w -A "$CHAIN" -j DROP

    # Verwijder eventueel bestaande koppelingen.
    while iptables -w -C FORWARD -i "$WG_IF" -j "$CHAIN" 2>/dev/null; do
        iptables -w -D FORWARD -i "$WG_IF" -j "$CHAIN"
    done

    while iptables -w -C FORWARD -o "$WG_IF" -j "$CHAIN" 2>/dev/null; do
        iptables -w -D FORWARD -o "$WG_IF" -j "$CHAIN"
    done

    # Verwijder eventueel bestaande NAT-regels.
    while iptables -w -t nat -C POSTROUTING -s "$VPN_SUBNET" -d "$LAN_SUBNET" -j MASQUERADE 2>/dev/null; do
        iptables -w -t nat -D POSTROUTING -s "$VPN_SUBNET" -d "$LAN_SUBNET" -j MASQUERADE
    done

    # Voeg NAT-regel toe voor verkeer van VPN naar LAN.
    iptables -w -t nat -A POSTROUTING -s "$VPN_SUBNET" -d "$LAN_SUBNET" -j MASQUERADE

    # Plaats de ACL vóór de bestaande algemene FORWARD-regels.
    iptables -w -I FORWARD 1 -o "$WG_IF" -j "$CHAIN"
    iptables -w -I FORWARD 1 -i "$WG_IF" -j "$CHAIN"

    echo "ADMIN firewall geactiveerd"
}

down() {
    # Verwijder alle koppelingen naar onze keten.
    while iptables -w -C FORWARD -i "$WG_IF" -j "$CHAIN" 2>/dev/null; do
        iptables -w -D FORWARD -i "$WG_IF" -j "$CHAIN"
    done

    while iptables -w -C FORWARD -o "$WG_IF" -j "$CHAIN" 2>/dev/null; do
        iptables -w -D FORWARD -o "$WG_IF" -j "$CHAIN"
    done

    # Verwijder eventueel bestaande NAT-regels.
    while iptables -w -t nat -C POSTROUTING -s "$VPN_SUBNET" -d "$LAN_SUBNET" -j MASQUERADE 2>/dev/null; do
        iptables -w -t nat -D POSTROUTING -s "$VPN_SUBNET" -d "$LAN_SUBNET" -j MASQUERADE
    done


    # Verwijder onze eigen keten.
    if iptables -w -nL "$CHAIN" >/dev/null 2>&1; then
        iptables -w -F "$CHAIN"
        iptables -w -X "$CHAIN"
    fi

    echo "ADMIN firewall verwijderd"
}

case "${1:-}" in
    up)
        up
        ;;
    down)
        down
        ;;
    *)
        echo "Gebruik: $0 {up|down}" >&2
        exit 1
        ;;
esac
