#!/bin/sh
# Gebruik: client.sh add|revoke <naam>
set -e
export EASYRSA_PKI=/etc/openvpn/pki EASYRSA_BATCH=1 EASYRSA_ALGO=ec EASYRSA_CURVE=prime256v1 EASYRSA_CRL_DAYS=3650
E=/usr/share/easy-rsa/easyrsa
N="${2:?Gebruik: client.sh add|revoke <naam>}"
case "$1" in
add)
  $E build-client-full "$N" nopass >&2
  cat <<CONF
client
dev tun
proto udp
remote $OVPN_HOST $OVPN_PORT
nobind
persist-tun
remote-cert-tls server
data-ciphers AES-256-GCM:CHACHA20-POLY1305
verb 3
<ca>
$(cat $EASYRSA_PKI/ca.crt)
</ca>
<cert>
$(sed -n '/BEGIN/,/END/p' "$EASYRSA_PKI/issued/$N.crt")
</cert>
<key>
$(cat "$EASYRSA_PKI/private/$N.key")
</key>
<tls-crypt>
$(cat /etc/openvpn/tc.key)
</tls-crypt>
CONF
  ;;
revoke)
  $E revoke "$N"
  $E gen-crl
  install -m 644 "$EASYRSA_PKI/crl.pem" /etc/openvpn/crl.pem
  ;;
*) echo "Onbekende actie: $1" >&2; exit 1 ;;
esac