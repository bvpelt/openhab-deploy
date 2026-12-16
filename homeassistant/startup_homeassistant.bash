#!/bin/bash

COMPONENT="Home Assistant"
STATE_FILE="./.active_deployment"
SYNC_ROOT="./config"
DIRS="homeassistant mosquitto/data zigbee2mqtt node-red esphome"

# ---------- 1. Deployment bepalen ----------
if [ -z "$1" ]; then
    read -p "Enter deployment environment (home/kerk): " DEPLOYMENT
    [ -z "$DEPLOYMENT" ] && DEPLOYMENT="home"
else
    DEPLOYMENT="$1"
fi
DEPLOYMENT="${DEPLOYMENT,,}"

case "$DEPLOYMENT" in
    home|kerk) ;;
    *) echo "Unknown deployment: $DEPLOYMENT (use home|kerk)"; exit 1 ;;
esac

# ---------- 2. Action bepalen ----------
if [ -z "$2" ]; then
    read -p "Enter action (start/stop/status): " ACTION
    [ -z "$ACTION" ] && ACTION="status"
else
    ACTION="$2"
fi
ACTION="${ACTION,,}"

case "$ACTION" in
    start|stop|status) ;;
    *) echo "Usage: $0 {home|kerk} {start|stop|status}"; exit 1 ;;
esac

COMPOSE_CMD="docker compose --env-file ./env-$DEPLOYMENT.env -f ./docker-compose.yml"

# ---------- 3. Bootstrap: minimale structuur aanmaken ----------
bootstrap_deployment() {
    local dep="$1" dir="./config-$dep"
    echo "🔧 Bootstrapping ./config-$dep (first run)"
    mkdir -p "$dir"/{$(echo $DIRS | tr ' ' ',')}

    # Minimale HA-config zodat de container start
    if [ ! -f "$dir/homeassistant/configuration.yaml" ]; then
        cat > "$dir/homeassistant/configuration.yaml" <<'EOF'
default_config:
recorder:
  db_url: sqlite:////data/home-assistant_v2.db
  purge_keep_days: 5
EOF
    fi
    touch "$dir/homeassistant/automations.yaml" \
          "$dir/homeassistant/scripts.yaml" \
          "$dir/homeassistant/scenes.yaml"

    # Mosquitto
    if [ ! -f "$dir/mosquitto/mosquitto.conf" ]; then
        cat > "$dir/mosquitto/mosquitto.conf" <<'EOF'
listener 1883
allow_anonymous false
password_file /mosquitto/passwd
persistence true
persistence_location /mosquitto/data/
log_dest stdout
EOF
    fi

    # Zigbee2MQTT (wachtwoord vul je daarna in)
#    if [ ! -f "$dir/zigbee2mqtt/configuration.yaml" ]; then
#        cat > "$dir/zigbee2mqtt/configuration.yaml" <<'EOF'
#homeassistant:
#  enabled: true
#mqtt:
#  server: mqtt://localhost:1883
#  user: homeassistant
#  password: CHANGE_ME
#serial:
#  port: /dev/ttyUSB0
#rontend:
#  port: 8080
#permit_join: false
#EOF
#    fi

    echo "   ⚠️  Vul daarna in: mosquitto passwd, zigbee2mqtt password, devices"
}

# ---------- 4. Sync-hulpfuncties ----------
sync_config_to() {
    local target="$1"
    if [ -d "$SYNC_ROOT" ]; then
        echo "💾 Syncing $SYNC_ROOT -> ./config-$target"
        sudo rm -rf "./config-$target"
        sudo cp -R "$SYNC_ROOT" "./config-$target"
    fi
}

save_active_config() {
    if [ -f "$STATE_FILE" ] && [ -d "$SYNC_ROOT" ]; then
        PREV=$(cat "$STATE_FILE")
        if [ -d "./config-$PREV" ]; then
            sync_config_to "$PREV"
        else
            # Deployment-map bestond niet meer: maak hem aan, anders data weg
            echo "⚠️  ./config-$PREV missing; creating from current ./config"
            sudo cp -R "$SYNC_ROOT" "./config-$PREV"
        fi
    fi
}

# ---------- 5. Acties ----------
case "$ACTION" in
    start)
        echo "🚀 Starting $COMPONENT for $DEPLOYMENT..."

        # Eerste start: deployment-map bestaat nog niet -> bootstrap
        if [ ! -d "./config-$DEPLOYMENT" ]; then
            bootstrap_deployment "$DEPLOYMENT"
            # bij allereerste start is er niets om te veiligstellen
            sudo rm -rf "$SYNC_ROOT"
        else
            save_active_config
            sudo rm -rf "$SYNC_ROOT"
        fi

        sudo cp -R "./config-$DEPLOYMENT" "$SYNC_ROOT"
        echo "$DEPLOYMENT" > "$STATE_FILE"

        $COMPOSE_CMD up -d
        echo "✅ Active deployment: $DEPLOYMENT (recorded in $STATE_FILE)"
        ;;
    stop)
        echo "🛑 Stopping $COMPONENT for $DEPLOYMENT..."

        if [ -f "$STATE_FILE" ] && [ -d "$SYNC_ROOT" ]; then
            ACTIVE=$(cat "$STATE_FILE")
            sync_config_to "$ACTIVE"
        else
            echo "⚠️  No active deployment recorded; nothing to save."
        fi

        $COMPOSE_CMD stop
        rm -f "$STATE_FILE"
        echo "✅ Stopped. Active deployment cleared."
        ;;
    status)
        echo "📊 Status:"
        if [ -f "$STATE_FILE" ]; then
            echo "   Active deployment : $(cat "$STATE_FILE")"
        else
            echo "   Active deployment : none (not started via this script)"
        fi
        echo "   Requested         : $DEPLOYMENT"
        docker compose --env-file ./env-$DEPLOYMENT.env -f ./docker-compose.yml ps
        ;;
esac