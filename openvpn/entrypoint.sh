#!/bin/sh
set -e
export EASYRSA_PKI=/etc/openvpn/pki EASYRSA_BATCH=1 EASYRSA_ALGO=ec EASYRSA_CURVE=prime256v1 EASYRSA_CRL_DAYS=3650
E=/usr/share/easy-rsa/easyrsa
NET="$OVPN_SUBNET/24"

if [ ! -f /etc/openvpn/.klaar ]; then
  rm -rf "$EASYRSA_PKI"
  $E init-pki
  $E build-ca nopass
  $E build-server-full server nopass
  openvpn --genkey secret /etc/openvpn/tc.key
  touch /etc/openvpn/.klaar
fi

$E gen-crl
install -m 644 "$EASYRSA_PKI/crl.pem" /etc/openvpn/crl.pem
chmod 755 /etc/openvpn

# Profielen aanmaken voor nieuwe namen in OVPN_PEERS
mkdir -p -m 700 /etc/openvpn/clients
for p in $(echo "$OVPN_PEERS" | tr ',' ' '); do
  f="/etc/openvpn/clients/$p.ovpn"
  [ -f "$f" ] && continue
  (umask 077; client.sh add "$p" > "$f.tmp")
  mv "$f.tmp" "$f"
done

cat > /run/server.conf <<CONF
port 1194
proto udp
dev tun0
dev-type tun
topology subnet
server $OVPN_SUBNET 255.255.255.0
ca $EASYRSA_PKI/ca.crt
cert $EASYRSA_PKI/issued/server.crt
key $EASYRSA_PKI/private/server.key
dh none
tls-crypt /etc/openvpn/tc.key
crl-verify /etc/openvpn/crl.pem
remote-cert-tls client
tls-version-min 1.2
data-ciphers AES-256-GCM:CHACHA20-POLY1305
keepalive 10 60
persist-tun
persist-key
user nobody
group nobody
verb 3
CONF

# Routes naar de clients sturen (CIDR omzetten naar netmasker)
for c in $(echo "$OVPN_ALLOW" | tr ',' ' '); do
  m=$(ipcalc -m "$c" | cut -d= -f2)
  echo "push \"route ${c%/*} $m\"" >> /run/server.conf
done
if [ -n "$OVPN_DNS" ] && [ "$OVPN_DNS" != "auto" ]; then
  echo "push \"dhcp-option DNS $OVPN_DNS\"" >> /run/server.conf
fi
[ "$OVPN_C2C" = "true" ] && echo "client-to-client" >> /run/server.conf

# Firewall: alles dicht, behalve de toegestane bestemmingen
iptables -P FORWARD DROP
iptables -F FORWARD
iptables -F INPUT
iptables -t nat -F POSTROUTING
iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
for c in $(echo "$OVPN_ALLOW" | tr ',' ' '); do
  iptables -A FORWARD -i tun0 -o eth0 -s "$NET" -d "$c" ${OVPN_ALLOW_TCP:+-p tcp --dport $OVPN_ALLOW_TCP} -j ACCEPT
done
iptables -A INPUT -i tun0 -p icmp -j ACCEPT
iptables -A INPUT -i tun0 -j DROP
iptables -t nat -A POSTROUTING -s "$NET" -o eth0 -j MASQUERADE

if [ "${OVPN_FULL:-false}" = "true" ]; then
  echo 'push "redirect-gateway def1"' >> /run/server.conf
  echo 'push "block-ipv6"' >> /run/server.conf
  iptables -A FORWARD -i tun0 -o eth0 -s "$NET" -j ACCEPT
fi

exec openvpn --config /run/server.conf