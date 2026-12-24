#!/usr/bin/env bash
# Beheer van de WireGuard docker-compose omgeving met twee profielen (home, kerk)
# en schakelbare tunnelmodus (full, split) met behoud van sleutels.
#
# Gebruik:
#   ./wg-deploy.bash start <home|kerk> [full|split]
#   ./wg-deploy.bash stop
#   ./wg-deploy.bash status

set -euo pipefail

BASE_DIR="${BASE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"

PROFILES=(home kerk)
MODES=(full split)
SERVICES=(admin user)
CONTAINERS=(wireguard-admin wireguard-user)
COMMON_DIR="common"
MARKER=".active_profile"
MODE_MARKER=".active_mode"

# Bestanden die uit common/ komen en dus nooit naar het profiel terug gekopieerd worden
EXCL=(--exclude='/config/templates/' --exclude='/config/*-iptable.bash')

usage() {
    cat <<EOF
Gebruik: $(basename "$0") <optie> [profiel] [modus]

Opties:
  start <profiel> [modus]   Activeer een profiel en start de containers
                            Profielen: ${PROFILES[*]}
                            Modi:      ${MODES[*]} (standaard: uit .env_<profiel> of full)
  stop                      Stop de containers en bewaar de configuratie in het profiel
  status                    Toon het actieve profiel, de tunnelmodus en containerstatus

Configuratie: $BASE_DIR
EOF
}

die() { echo "ERROR: $*" >&2; exit 1; }

is_profile() {
    local p
    for p in "${PROFILES[@]}"; do [[ "$p" == "$1" ]] && return 0; done
    return 1
}

is_mode() {
    local m
    for m in "${MODES[@]}"; do [[ "$m" == "$1" ]] && return 0; done
    return 1
}

active_profile() {
    [[ -f "$MARKER" ]] && cat "$MARKER" || true
}

active_mode() {
    [[ -f "$MODE_MARKER" ]] && cat "$MODE_MARKER" || true
}

check_docker() {
    docker info >/dev/null 2>&1 || die "Docker is niet beschikbaar"
}

check_rsync() {
    command -v rsync >/dev/null 2>&1 || die "rsync ontbreekt (sudo apt install rsync)"
}

load_env() {
    [[ -f .env ]] || die ".env ontbreekt"
    set -a
    # shellcheck disable=SC1091
    source ./.env
    set +a
}

rsync_service() {
    local src="$1" dst="$2"; shift 2
    sudo rsync -a --delete "${EXCL[@]}" "$@" "$src/" "$dst/"
}

restore_profile() {
    local profile="$1" s
    for s in "${SERVICES[@]}"; do
        sudo mkdir -p "$profile/$s/config" "$s/config"
        rsync_service "$profile/$s" "$s"
    done
    refresh_common
}

refresh_common() {
    local s
    for s in "${SERVICES[@]}"; do
        [[ -f "$COMMON_DIR/$s/config/templates/server.conf" ]] \
            || die "$COMMON_DIR/$s/config/templates/server.conf ontbreekt"
        [[ -f "$COMMON_DIR/$s/config/$s-iptable.bash" ]] \
            || die "$COMMON_DIR/$s/config/$s-iptable.bash ontbreekt"
        sudo mkdir -p "$s/config"
        sudo rsync -a --chown="${PUID}:${PGID}" "$COMMON_DIR/$s/" "$s/"
        sudo chmod 750 "$s/config/$s-iptable.bash"
    done
    sudo chown -R "${PUID}:${PGID}" "${SERVICES[@]}"
    sudo chmod 700 admin/config user/config
}

persist_profile() {
    local profile="$1" s diffs
    sudo mkdir -p "$profile"
    for s in "${SERVICES[@]}"; do
        [[ -d "$s" ]] || { echo "  waarschuwing: werkmap $s ontbreekt, overgeslagen"; continue; }
        sudo mkdir -p "$profile/$s"
        rsync_service "$s" "$profile/$s"
    done
    sudo chmod 700 "$profile"

    for s in "${SERVICES[@]}"; do
        [[ -d "$s" ]] || continue
        diffs="$(sudo rsync -anci --delete "${EXCL[@]}" "$s/" "$profile/$s/" | grep -v '^\.d' || true)"
        if [[ -n "$diffs" ]]; then
            echo "$diffs" >&2
            die "Verificatie van $profile/$s mislukt, werkmappen blijven staan"
        fi
    done

    sudo rm -rf "${SERVICES[@]}"
}

# Werk AllowedIPs in bestaande peer-*.conf bij zonder sleutels te wijzigen
sync_peer_allowed_ips() {
    local svc="${1:-}"
    local allowed_ips="${2:-}"
    [[ -n "$svc" ]] || die "sync_peer_allowed_ips: service ontbreekt"
    [[ -n "$allowed_ips" ]] || die "sync_peer_allowed_ips: allowed_ips ontbreekt"

    local conf_dir="$BASE_DIR/$svc/config"
    local f
    [[ -d "$conf_dir" ]] || return 0

    while IFS= read -r -d '' f; do
        if grep -q '^AllowedIPs[[:space:]]*=' "$f"; then
            sudo sed -i "s|^AllowedIPs[[:space:]]*=.*|AllowedIPs = ${allowed_ips}|" "$f"
        fi
    done < <(sudo find "$conf_dir" -maxdepth 3 -type f -name '*.conf' ! -name 'wg0.conf' -print0 2>/dev/null || true)
}

do_start() {
    local profile="${1:-}" mode_arg="${2:-}"
    [[ -n "$profile" ]] || { usage; exit 1; }
    is_profile "$profile" || { echo "ERROR: onbekend profiel '$profile'" >&2; usage; exit 1; }
    if [[ -n "$mode_arg" ]]; then
        is_mode "$mode_arg" || { echo "ERROR: onbekende modus '$mode_arg'" >&2; usage; exit 1; }
    fi

    echo "=================================="
    echo " WireGuard Docker: start ($profile)"
    echo "=================================="

    check_docker
    check_rsync

    source "$BASE_DIR/wg-init.bash"
    init_profile "$profile"

    local current resume=0
    current="$(active_profile)"
    if [[ -n "$current" ]]; then
        if [[ "$current" != "$profile" ]]; then
            die "Profiel '$current' is nog actief. Voer eerst uit: $(basename "$0") stop"
        fi
        resume=1
        echo "Profiel '$profile' is al actief, werkmappen en sleutels blijven ongewijzigd."
    elif [[ -e admin || -e user ]]; then
        die "admin/ of user/ bestaat zonder actief profiel. Verplaats ze eerst naar $profile/ om dataverlies te voorkomen."
    fi

    sudo modprobe wireguard || die "WireGuard kernelmodule niet beschikbaar"
    sudo sysctl -w net.ipv4.ip_forward=1 >/dev/null
    sudo tee /etc/sysctl.d/99-wireguard.conf >/dev/null <<EOF
net.ipv4.ip_forward=1
EOF
    sudo sysctl --system >/dev/null

    cp -f ".env_$profile" .env
    chmod 600 .env
    load_env

    local mode
    mode="${mode_arg:-$(active_mode)}"
    mode="${mode:-${TUNNEL_MODE_DEFAULT:-full}}"
    is_mode "$mode" || die "Ongeldige tunnelmodus '$mode'"

   
    ADMIN_ALLOWED_IPS="$(resolve_allowed_ips admin "$mode")"
    USER_ALLOWED_IPS="$(resolve_allowed_ips user "$mode")"
    export TUNNEL_MODE="$mode"
    export ADMIN_ALLOWED_IPS
    export USER_ALLOWED_IPS

    if [[ "$resume" -eq 1 ]]; then
        refresh_common
    else
        restore_profile "$profile"
        echo "$profile" > "$MARKER"
    fi
    echo "$mode" > "$MODE_MARKER"

    sync_peer_allowed_ips admin "$ADMIN_ALLOWED_IPS"
    sync_peer_allowed_ips user "$USER_ALLOWED_IPS"

    docker compose pull || echo "waarschuwing: pull mislukt, bestaande images worden gebruikt"
    docker compose up -d

    verify_start

    echo
    echo "WireGuard containers gestart (profiel: $profile, modus: $mode, server: ${SERVERURL:-onbekend})."
    echo "  admin AllowedIPs: $ADMIN_ALLOWED_IPS"
    echo "  user  AllowedIPs: $USER_ALLOWED_IPS"
    echo
    docker compose ps
    echo
    echo "Peer-configuraties:"
    echo "  $BASE_DIR/admin/config   (wordt bij stop bewaard in $profile/admin/config)"
    echo "  $BASE_DIR/user/config    (wordt bij stop bewaard in $profile/user/config)"
}

do_stop() {
    echo "=================================="
    echo " WireGuard Docker: stop"
    echo "=================================="

    check_docker
    check_rsync

    local profile
    profile="$(active_profile)"
    if [[ -z "$profile" ]]; then
        echo "Geen actief profiel, niets te stoppen."
        local c
        for c in "${CONTAINERS[@]}"; do
            if docker inspect "$c" >/dev/null 2>&1; then
                echo "waarschuwing: container $c bestaat nog. Start een profiel en stop opnieuw." >&2
            fi
        done
        return 0
    fi

    is_profile "$profile" || die "Marker bevat onbekend profiel '$profile'"
    [[ -f .env ]] || cp -f ".env_$profile" .env
    load_env

    docker compose stop || echo "waarschuwing: stop mislukt, containers blijven bestaan"

    echo "Configuratie bewaren in $profile/ ..."
    persist_profile "$profile"

    rm -f .env "$MARKER" "$MODE_MARKER"

    echo
    echo "WireGuard containers gestopt, configuratie (inclusief sleutels) bewaard in $BASE_DIR/$profile"
}

do_status() {
    echo "=================================="
    echo " WireGuard Docker: status"
    echo "=================================="

    check_docker

    local profile mode
    profile="$(active_profile)"
    mode="$(active_mode)"
    if [[ -z "$profile" ]]; then
        echo "Actief profiel: geen"
        echo "Beschikbare profielen: ${PROFILES[*]}"
        local c
        for c in "${CONTAINERS[@]}"; do
            if docker inspect "$c" >/dev/null 2>&1; then
                echo "waarschuwing: container $c bestaat toch (handmatig gestart?)" >&2
            fi
        done
        return 0
    fi

    [[ -f .env ]] && load_env
    echo "Actief profiel: $profile | Tunnelmodus: ${mode:-onbekend} (server: ${SERVERURL:-onbekend})"
    echo
    docker compose ps || true

    local c
    for c in "${CONTAINERS[@]}"; do
        echo
        echo "--- $c"
        if [[ "$(docker inspect -f '{{.State.Running}}' "$c" 2>/dev/null || echo false)" != "true" ]]; then
            echo "container draait niet (marker is wel gezet: bij crash eerst 'stop' draaien)"
            continue
        fi
        echo "Laatste handshake per peer (publieke sleutel ingekort):"
        docker exec "$c" wg show wg0 latest-handshakes 2>/dev/null | \
            awk '{ if ($2 == 0) t="nooit"; else t=strftime("%Y-%m-%d %H:%M:%S", $2);
                   printf "  %s...  %s\n", substr($1,1,8), t }' || true
        echo "Verkeer per peer:"
        docker exec "$c" wg show wg0 transfer 2>/dev/null | \
            awk '{ printf "  %s...  rx=%.1f MiB  tx=%.1f MiB\n", substr($1,1,8), $2/1048576, $3/1048576 }' || true
        echo "Firewall-policies:"
        docker exec "$c" iptables -S 2>/dev/null | grep '^-P' | sed 's/^/  /' || true
    done
}

case "${1:-}" in
    start|stop|status) ;;
    *) usage; exit 1 ;;
esac

cd "$BASE_DIR"

case "$1" in
    start)  do_start "${2:-}" "${3:-}" ;;
    stop)   do_stop ;;
    status) do_status ;;
esac
