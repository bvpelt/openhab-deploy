#!/usr/bin/env bash
# Beheer van de OpenVPN docker compose app: start | stop | status
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

BACKUPS=./backups
KEEP=10

laatste_backup() {
  ls -1 "$BACKUPS"/openvpn-*.tar.gz 2>/dev/null | tail -n 1 || true
}

start() {
  [ -c /dev/net/tun ] || sudo modprobe tun

  # Ontbreekt de configuratie, zet dan de laatste backup terug
  local b d
  b=$(laatste_backup)
  for d in admin user; do
    if [ ! -f "$d/.klaar" ] && [ -n "$b" ]; then
      echo "Configuratie '$d' ontbreekt, herstellen uit $b"
      sudo rm -rf "./$d"
      sudo tar -xzpf - "$d" < "$b"
    fi
  done

  docker compose up -d --build
  sleep 3
  status
}

backup() {
  if [ ! -f admin/.klaar ] || [ ! -f user/.klaar ]; then
    echo "Configuratie is niet compleet, geen backup gemaakt." >&2
    return 0
  fi
  umask 077
  mkdir -p "$BACKUPS"
  local f="$BACKUPS/openvpn-$(date +%Y%m%d-%H%M%S).tar.gz"
  sudo tar -czpf - admin user .env docker-compose.yml Dockerfile entrypoint.sh client.sh > "$f.tmp"
  tar -tzf "$f.tmp" > /dev/null
  mv "$f.tmp" "$f"
  echo "Backup gemaakt: $f"

  # Alleen de nieuwste $KEEP bewaren
  ls -1 "$BACKUPS"/openvpn-*.tar.gz | head -n -"$KEEP" | xargs -r rm --
}

stop() {
  docker compose stop
  backup
  docker compose down
}

status() {
  echo "== Containers =="
  docker compose ps -a
  echo
  local s
  for s in openvpn-admin openvpn-user; do
    echo "== Log $s (laatste 5 regels) =="
    docker compose logs --tail 5 "$s"
    echo "Profielen:"
    ls -1 "${s#openvpn-}/clients" 2>/dev/null || sudo ls -1 "${s#openvpn-}/clients" || true
    echo
  done
  local b
  b=$(laatste_backup)
  echo "Laatste backup: ${b:-geen}"
}

case "${1:-}" in
  start)  start ;;
  stop)   stop ;;
  status) status ;;
  *) echo "Gebruik: $0 {start|stop|status}" >&2; exit 1 ;;
esac