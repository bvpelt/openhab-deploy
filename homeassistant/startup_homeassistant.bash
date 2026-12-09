#!/bin/bash

COMPONENT="Home Assistant"
STATE_FILE="./.active_deployment"

# ---------- 1. Deployment bepalen ----------
if [ -z "$1" ]; then
    read -p "Enter deployment environment (home/church): " DEPLOYMENT
    [ -z "$DEPLOYMENT" ] && DEPLOYMENT="home"
else
    DEPLOYMENT="$1"
fi
DEPLOYMENT="${DEPLOYMENT,,}"

case "$DEPLOYMENT" in
    home|thuis) DEPLOYMENT="home" ;;
    church|kerk) DEPLOYMENT="church" ;;
    *) echo "Unknown deployment: $DEPLOYMENT (use home|church)"; exit 1 ;;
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
    *) echo "Usage: $0 {home|church} {start|stop|status}"; exit 1 ;;
esac

COMPOSE_CMD="docker compose --env-file ./env-$DEPLOYMENT.env -f ./docker-compose.yml"

# ---------- 3. Safeguard: actieve config veiligstellen ----------
save_active_config() {
    # Alleen als er een known deployment actief is EN ./config bestaat
    if [ -f "$STATE_FILE" ] && [ -d "./config" ]; then
        PREV=$(cat "$STATE_FILE")
        echo "💾 Safeguard: saving current config to ./config-$PREV (was active)"
        sudo rm -rf "./config-$PREV"
        sudo cp -R ./config "./config-$PREV"
    fi
}

# ---------- 4. Acties ----------
case "$ACTION" in
    start)
        echo "🚀 Starting $COMPONENT for $DEPLOYMENT..."

        # Safeguard vóór alles: wijzigingen uit ./config terug naar de
        # deployment die nog actief was, zodat een dubbele start zonder
        # tussenliggende stop niets verliest.
        save_active_config

        # Nu de gewenste deployment activeren
        sudo rm -rf ./config
        sudo cp -R "./config-$DEPLOYMENT" ./config
        echo "$DEPLOYMENT" > "$STATE_FILE"

        $COMPOSE_CMD up -d
        echo "✅ Active deployment: $DEPLOYMENT (recorded in $STATE_FILE)"
        ;;
    stop)
        echo "🛑 Stopping $COMPONENT for $DEPLOYMENT..."

        # Wijzigingen uit ./config terug naar de actieve deployment
        if [ -f "$STATE_FILE" ] && [ -d "./config" ]; then
            ACTIVE=$(cat "$STATE_FILE")
            echo "💾 Saving changes from ./config to ./config-$ACTIVE"
            sudo rm -rf "./config-$ACTIVE"
            sudo cp -R ./config "./config-$ACTIVE"
        else
            echo "⚠️  No active deployment recorded; nothing to save."
        fi

        $COMPOSE_CMD stop

        # State wissen: ./config is nu consistent met config-<deployment>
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
        sudo $COMPOSE_CMD ps
        ;;
esac