#!/bin/bash

DEPLOYMENT=$1
ACTION=$2
COMPONENT="Home Assistant"


# 1. Ask for environment if not provided
if [ -z "$DEPLOYMENT" ]; then
    read -p "Enter deployment environment (home/church): " DEPLOYMENT
    if [ -z "$DEPLOYMENT" ]; then
        DEPLOYMENT="home"
        echo "Using default deployment environment: $DEPLOYMENT"
    fi
fi
DEPLOYMENT=${DEPLOYMENT,,}

# 2. Ask for action if not provided
if [ -z "$ACTION" ]; then
    read -p "Enter action (start/stop/status): " ACTION
    if [ -z "$ACTION" ]; then
        ACTION="status"
        echo "Using default action: $ACTION"
    fi
fi
ACTION=${ACTION,,}

# 3. Clean up existing config and copy the appropriate config for the selected deployment
sudo rm -rf ./config
sudo cp -R ./config-$DEPLOYMENT ./config

# 5. Logic Switch
COMPOSE_CMD="docker compose --env-file ./env-$DEPLOYMENT.env -f ./docker-compose.yml"

case "$ACTION" in
    start)
        echo "🚀 Starting $COMPONENT for $DEPLOYMENT..."
        $COMPOSE_CMD up -d
        ;;
    stop)
        echo "🛑 Stopping $COMPONENT for $DEPLOYMENT..."
        $COMPOSE_CMD stop
        ;;
    status)
        echo "📊 Status for $DEPLOYMENT:"
        sudo $COMPOSE_CMD ps
        ;;
    *)
        echo "Usage: $0 {home|church} {start|stop|status}"
        exit 1
        ;;
esac