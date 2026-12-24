# Wordt ingelezen door wg-deploy.bash. Maakt alleen aan wat ontbreekt en overschrijft niets.

# vraag <variabele> <omschrijving> <standaard> <bestand>
vraag() {
    local key="$1" tekst="$2" def="$3" file="$4" val=""
    grep -q "^${key}=" "$file" && return 0
    if [[ -t 0 ]]; then read -rp "$tekst [$def]: " val; fi
    val="${val:-$def}"
    [[ "$val" =~ ^[A-Za-z0-9._,:/@-]+$ ]] || die "Ongeldige waarde voor $key: '$val'"
    printf '%s=%s\n' "$key" "$val" >> "$file"
}

init_env() {
    local profile="$1" f=".env_$1" kv
    if [[ ! -f "$f" ]]; then
        echo "Nieuw profiel '$profile': $f aanmaken"
        (umask 077; : > "$f")
        vraag SERVERURL  "Externe DNS-naam of IP"            "home6.ddns.net"   "$f"
        vraag LAN_SUBNET "LAN-subnet op deze locatie"        "192.168.2.0/24"   "$f"
        vraag USER_TARGET "IP-adres dat 'user' mag bereiken" "192.168.2.34"     "$f"
    fi
    # Vul ontbrekende instellingen aan
    for kv in TZ=Europe/Amsterdam "PUID=$(id -u)" "PGID=$(id -g)" \
        WG_IMAGE=lscr.io/linuxserver/wireguard:1.0.20260223 \
        SERVERURL=home6.ddns.net LAN_SUBNET=192.168.2.0/24 LAN_DNS=auto USER_DNS=1.1.1.1 \
        ADMIN_PORT=51820 ADMIN_SUBNET=10.13.13.0 ADMIN_PEERS=adminubuntu,adminwindows,adminandroid \
        USER_PORT=51821 USER_SUBNET=10.13.14.0 USER_PEERS=userandroid \
        USER_TARGET=192.168.2.34 USER_TARGET_PORT=8123 \
        TUNNEL_MODE_DEFAULT=full \
        ADMIN_SPLIT_ALLOWED_IPS="192.168.2.0/24,10.13.13.0/24" \
        USER_SPLIT_ALLOWED_IPS="192.168.2.34/32,10.13.14.0/24" \
        ADMIN_DOCKER_SUBNET=172.20.0.0/24 ADMIN_DOCKER_GATEWAY=172.20.0.1 ADMIN_DOCKER_IP=172.20.0.2 \
        USER_DOCKER_SUBNET=172.20.1.0/24 USER_DOCKER_GATEWAY=172.20.1.1 USER_DOCKER_IP=172.20.1.3
    do
        grep -q "^${kv%%=*}=" "$f" || echo "$kv" >> "$f"
    done
}

resolve_allowed_ips() {
    local svc="$1" mode="$2"
    case "${svc}:${mode}" in
        admin:full|user:full)
            echo "0.0.0.0/0"
            ;;
        admin:split)
            echo "${ADMIN_SPLIT_ALLOWED_IPS:-${LAN_SUBNET:-192.168.2.0/24},${ADMIN_SUBNET:-10.13.13.0}.0/24}"
            ;;
        user:split)
            echo "${USER_SPLIT_ALLOWED_IPS:-${USER_TARGET:-192.168.2.34}/32,${USER_SUBNET:-10.13.14.0}.0/24}"
            ;;
        *)
            die "Ongeldige combinatie service/modus: ${svc}:${mode}"
            ;;
    esac
}

write_template() {
    cat > "$COMMON_DIR/$1/config/templates/server.conf" <<EOT
[Interface]
Address = \${INTERFACE}.1
ListenPort = 51820
PrivateKey = \$(cat /config/server/privatekey-server)
PostUp = bash /config/$1-iptable.bash -A %i
PostDown = bash /config/$1-iptable.bash -D %i
EOT
}

write_admin_rules() {
    cat > "$COMMON_DIR/admin/config/admin-iptable.bash" <<'EOT'
#!/bin/bash
# admin: verkeer uit de tunnel naar LAN, peers en optioneel internet (via TUNNEL_MODE)
A="$1"; WG="$2"
MODE="${TUNNEL_MODE:-full}"
iptables "$A" FORWARD -i "$WG" -j ACCEPT
iptables "$A" FORWARD -o "$WG" -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
if [[ "$MODE" == "full" ]]; then
    iptables -t nat "$A" POSTROUTING -o eth+ -j MASQUERADE
else
    iptables -t nat "$A" POSTROUTING -s "${ADMIN_SUBNET:-10.13.13.0}/24" -d "${LAN_SUBNET:-192.168.2.0/24}" -j MASQUERADE
fi
EOT
}

write_user_rules() {
    cat > "$COMMON_DIR/user/config/user-iptable.bash" <<'EOT'
#!/bin/bash
# user: TARGET_IP op TCP TARGET_PORT; bij full-tunnel ook uitgaand internet
A="$1"; WG="$2"
MODE="${TUNNEL_MODE:-full}"
: "${TARGET_IP:?TARGET_IP ontbreekt}" "${TARGET_PORT:?TARGET_PORT ontbreekt}"
iptables "$A" INPUT -i "$WG" -p icmp -j ACCEPT
iptables "$A" INPUT -i "$WG" -j DROP
iptables "$A" FORWARD -i "$WG" -d "$TARGET_IP" -p tcp --dport "$TARGET_PORT" -j ACCEPT
if [[ "$MODE" == "full" ]]; then
    iptables "$A" FORWARD -i "$WG" -o eth+ -j ACCEPT
    iptables -t nat "$A" POSTROUTING -o eth+ -j MASQUERADE
fi
iptables "$A" FORWARD -i "$WG" -j DROP
iptables "$A" FORWARD -o "$WG" -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables "$A" FORWARD -o "$WG" -j DROP
EOT
}

init_common() {
    local s t r
    for s in admin user; do
        t="$COMMON_DIR/$s/config/templates/server.conf"
        r="$COMMON_DIR/$s/config/$s-iptable.bash"
        [[ -f "$t" && -f "$r" ]] && continue
        [[ -f "$t" || -f "$r" ]] && die "Van $t en $r ontbreekt er een; herstel dit handmatig"
        echo "Standaard template en firewallregels aanmaken voor $s"
        mkdir -p "$COMMON_DIR/$s/config/templates"
        write_template "$s"
        "write_${s}_rules"
    done
}

init_profile() {
    [[ -f docker-compose.yml ]] || die "docker-compose.yml ontbreekt"
    if [[ -z "$(active_profile)" ]]; then
        local s
        for s in admin user; do
            [[ -d "$s" ]] && sudo find "$s" -depth -type d -empty -delete
        done
    fi
    init_env "$1"
    init_common
}

verify_start() {
    local c i
    for c in wireguard-admin wireguard-user; do
        for i in $(seq 1 30); do
            docker exec "$c" wg show wg0 >/dev/null 2>&1 && break
            [[ "$i" -lt 30 ]] || die "$c heeft geen wg0, zie: docker logs $c"
            sleep 2
        done
        echo "$c: wg0 actief"
    done
}
