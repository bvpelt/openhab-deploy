#!/bin/bash -xv

# Structuur opbouwen (home als voorbeeld; kerk daarna kopieren en aanpassen)
mkdir -p config-home/{homeassistant,mosquitto/data,zigbee2mqtt,node-red,esphome}

mkdir -p config-kerk/{homeassistant,mosquitto/data,zigbee2mqtt,node-red,esphome}
 
# Mosquitto wachtwoord
docker run --rm -u 1000:1000 -v $(pwd)/config-home/mosquitto/passwd:/passwd \
  eclipse-mosquitto:2 mosquitto_passwd -b -c /passwd homeassistant 'brtvnplt'  

# Mosquitto wachtwoord
docker run --rm -v $(pwd)/config-kerk/mosquitto/passwd:/passwd \
  eclipse-mosquitto:2 mosquitto_passwd -b -c /passwd homeassistant 'brtvnplt'  
