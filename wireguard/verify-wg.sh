#!/bin/bash
# Gebruik: ./verify-wg.sh wireguard-user | wireguard-admin
C="${1:?Gebruik: $0 <containernaam>}"
FAIL=0
d() { docker exec "$C" "$@"; }
chk() {  # chk "omschrijving" commando...
    local m="$1"; shift
    if "$@" >/dev/null 2>&1; then echo "  [OK]   $m"; else echo "  [FAIL] $m"; FAIL=1; fi
}

echo "== $C"
chk "wg0 bestaat"                    d ip link show wg0
chk "ip_forward = 1"                 d sh -c "[ \"\$(sysctl -n net.ipv4.ip_forward)\" = 1 ]"
chk "FORWARD policy DROP"            d sh -c "iptables -S FORWARD | grep -qx -- '-P FORWARD DROP'"
chk "INPUT policy DROP"              d sh -c "iptables -S INPUT   | grep -qx -- '-P INPUT DROP'"
chk "IPv6 FORWARD policy DROP"       d sh -c "ip6tables -S FORWARD 2>/dev/null | grep -qx -- '-P FORWARD DROP' || ! ip6tables -S >/dev/null 2>&1"
chk "FORWARD -i wg0 -> VPN-ACL"      d iptables -C FORWARD -i wg0 -j VPN-ACL
chk "FORWARD -o wg0 -> VPN-ACL"      d iptables -C FORWARD -o wg0 -j VPN-ACL
chk "INPUT -> VPN-IN"                d iptables -C INPUT -j VPN-IN
chk "VPN-ACL eindigt op DROP"        d sh -c "iptables -S VPN-ACL | tail -1 | grep -qx -- '-A VPN-ACL -j DROP'"
chk "VPN-IN eindigt op DROP"         d sh -c "iptables -S VPN-IN  | tail -1 | grep -qx -- '-A VPN-IN -j DROP'"
chk "WireGuard-poort open in INPUT"  d iptables -C VPN-IN -p udp --dport 51820 -j ACCEPT

if [ "$C" = "wireguard-user" ]; then
    chk "HA:8123 toegestaan"         d iptables -C VPN-ACL -i wg0 -s 10.13.14.0/24 -d 192.168.2.34 -p tcp --dport 8123 -j ACCEPT
    chk "NAT alleen naar HA:8123"    d iptables -t nat -C POSTROUTING -s 10.13.14.0/24 -d 192.168.2.34 -p tcp --dport 8123 -j MASQUERADE
    chk "GEEN NAT voor heel LAN"     d sh -c "! iptables -t nat -S POSTROUTING | grep -q -- '-d 192.168.2.0/24'"
    # Het aantal ACCEPT-regels in VPN-ACL moet exact 2 zijn (conntrack + HA)
    chk "VPN-ACL heeft precies 2 ACCEPT-regels" d sh -c "[ \$(iptables -S VPN-ACL | grep -c -- '-j ACCEPT') -eq 2 ]"
else
    chk "ADMIN -> LAN toegestaan"    d iptables -C VPN-ACL -i wg0 -s 10.13.13.0/24 -d 192.168.2.0/24 -j ACCEPT
    chk "ADMIN onderling toegestaan" d iptables -C VPN-ACL -i wg0 -s 10.13.13.0/24 -d 10.13.13.0/24 -j ACCEPT
fi

echo
[ "$FAIL" = 0 ] && echo "Alles OK" || echo "Er zijn FAIL's: bekijk 'docker exec $C iptables -S'"
exit $FAIL