
#!/bin/bash
set -euo pipefail

CHAIN="VPN-ACL"
WG_IF="wg0"
VPN_SUBNET="10.13.14.0/24"
HA_IP="192.168.2.34"
HA_PORT="8123"

up() {
    # Maak de eigen keten aan als deze nog niet bestaat.
    iptables -w -N "$CHAIN" 2>/dev/null || true

    # Verwijder oude regels uit onze eigen keten.
    iptables -w -F "$CHAIN"

    # Bestaande verbindingen en retourverkeer toestaan.
    iptables -w -A "$CHAIN" \
        -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

    # USER mag uitsluitend Home Assistant bereiken.
    iptables -w -A "$CHAIN" \
        -i "$WG_IF" \
        -s "$VPN_SUBNET" \
        -d "$HA_IP" \
        -p tcp --dport "$HA_PORT" -j ACCEPT

    # Alles wat niet expliciet toegestaan is blokkeren.
    iptables -w -A "$CHAIN" -j DROP

    # Verwijder eventueel bestaande koppelingen.
    while iptables -w -C FORWARD -i "$WG_IF" -j "$CHAIN" 2>/dev/null; do
        iptables -w -D FORWARD -i "$WG_IF" -j "$CHAIN"
    done

    while iptables -w -C FORWARD -o "$WG_IF" -j "$CHAIN" 2>/dev/null; do
        iptables -w -D FORWARD -o "$WG_IF" -j "$CHAIN"
    done

    # Plaats de ACL vóór de bestaande algemene FORWARD-regels.
    iptables -w -I FORWARD 1 -o "$WG_IF" -j "$CHAIN"
    iptables -w -I FORWARD 1 -i "$WG_IF" -j "$CHAIN"

    echo "USER firewall geactiveerd"
}

down() {
    # Verwijder alle koppelingen naar onze keten.
    while iptables -w -C FORWARD -i "$WG_IF" -j "$CHAIN" 2>/dev/null; do
        iptables -w -D FORWARD -i "$WG_IF" -j "$CHAIN"
    done

    while iptables -w -C FORWARD -o "$WG_IF" -j "$CHAIN" 2>/dev/null; do
        iptables -w -D FORWARD -o "$WG_IF" -j "$CHAIN"
    done

    # Verwijder onze eigen keten.
    if iptables -w -nL "$CHAIN" >/dev/null 2>&1; then
        iptables -w -F "$CHAIN"
        iptables -w -X "$CHAIN"
    fi

    echo "USER firewall verwijderd"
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
