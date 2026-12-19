# Wireguard

[external link](https://docs.linuxserver.io/images/docker-wireguard/)

Download the github project

First time
- start the docker config using ```./startup-wireguard.bash``` from the root directory

After installing wg-host-guard.sh in /usr/local/sbin/ you could use the wg-host-guard service.
If you installed the [wg-host-guard.service](./wg-host-guard.service) by placing it in /etc/systemd/system/wg-host-guard.service then start it by ```sudo systemctl daemon-reload && sudo systemctl enable --now wg-host-guard```.

These configurations files (wg_confs/wg0.conf) are geneated based on the .env file and the docker-compose file, but contains the key values. Thats why they are not included into the github repository.

Testing after startup

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ ./verify-wg.sh wireguard-user
== wireguard-user
  [OK]   wg0 bestaat
  [OK]   ip_forward = 1
  [OK]   FORWARD policy DROP
  [OK]   INPUT policy DROP
  [OK]   IPv6 FORWARD policy DROP
  [OK]   FORWARD -i wg0 -> VPN-ACL
  [OK]   FORWARD -o wg0 -> VPN-ACL
  [OK]   INPUT -> VPN-IN
  [OK]   VPN-ACL eindigt op DROP
  [OK]   VPN-IN eindigt op DROP
  [OK]   WireGuard-poort open in INPUT
  [OK]   HA:8123 toegestaan
  [OK]   NAT alleen naar HA:8123
  [OK]   GEEN NAT voor heel LAN
  [OK]   VPN-ACL heeft precies 2 ACCEPT-regels

Alles OK
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ ./verify-wg.sh wireguard-admin
== wireguard-admin
  [OK]   wg0 bestaat
  [OK]   ip_forward = 1
  [OK]   FORWARD policy DROP
  [OK]   INPUT policy DROP
  [OK]   IPv6 FORWARD policy DROP
  [OK]   FORWARD -i wg0 -> VPN-ACL
  [OK]   FORWARD -o wg0 -> VPN-ACL
  [OK]   INPUT -> VPN-IN
  [OK]   VPN-ACL eindigt op DROP
  [OK]   VPN-IN eindigt op DROP
  [OK]   WireGuard-poort open in INPUT
  [OK]   ADMIN -> LAN toegestaan
  [OK]   ADMIN onderling toegestaan

Alles OK
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 
```


**Logging bekijken**

Logging: LOG vanuit een container-namespace verschijnt pas in het hostlog als je op de host dit zet:
```bash
echo 'net.netfilter.nf_log_all_netns=1' | sudo tee /etc/sysctl.d/99-nflog.conf
sudo sysctl --system
```

Bekijk daarna de logs met sudo journalctl -k | grep -E 'USER-|ADMIN-'. Zonder deze sysctl blijven de regels werken, maar zie je alleen de counters (```iptables -L VPN-ACL -nv```).

# Netwerkarchitectuur
Ik gebruik voorlopig het volgende IP-plan.

![arch](./wireguard-arch.png)


Waarom twee WireGuard-instanties?
- Beheerders krijgen toegang tot alle noodzakelijke interne netwerkdiensten.
- Normale gebruikers krijgen uitsluitend toegang tot toegestane services.
- Een fout in de configuratie van de ene VPN-instantie hoeft niet de andere te beïnvloeden.
- De firewall kan de twee VPN-subnetten afzonderlijk behandelen.
Dit is een goede basis voor verdere netwerksegmentatie.

Belangrijk: twee VPN-subnetten zijn nog geen toegangsbeveiliging. We moeten de firewallregels daadwerkelijk instellen. Dat doen we in de volgende configuratiestap.

# KPN Experia Box V10 configureren
We moeten één UDP-poort per WireGuard-instantie doorsturen naar de Ubuntu-machine.

Stap 1. Geef de server een vast IP-adres
Ik adviseer een DHCP-reservering op de Experia Box.

Bijvoorbeeld:

| Instelling    | Waarde        |
|---------------|---------------|
| Hostnaam	    | <servernaam>  | 
| Vast IP-adres | 192.168.2.34  | 
| Subnetmasker  | 255.255.255.0 | 
| Gateway       | 192.168.2.254 | 

Dit zijn voorbeeldwaarden. Controleer eerst het huidige IP-adres van pluto.

Stap 2. Maak twee port-forwardingregels


## Regel 1 – WireGuard ADMIN        
| Instelling	 | Waarde          |
|----------------|-----------------|
| Naam	         | WireGuard-ADMIN |
| Protocol	     | UDP             |  
| Externe poort	 | 51820-51820     | 
| Interne poort	 | 51820-51820     |
| Bestemmings-IP | 192.168.2.34    |

## Regel 2 – WireGuard USER         
| Instelling	 | Waarde          | 
|----------------|-----------------|
| Naam	         | WireGuard-USER  |
| Protocol	     | UDP             |   
| Externe poort	 | 51821-51821     |
| Interne poort	 | 51821-51821     | 
| Bestemmings-IP | 192.168.2.34    |


Let op:
- Gebruik UDP, niet TCP.
- Maak geen port-forwarding voor SSH, RDP, Docker, Home Assistant of openHAB.
- Schakel UPnP bij voorkeur uit als je dit niet nodig hebt.
KPN heeft een eigen handleiding en verwijst voor de V10 ook naar de port-forwarding-instructies in de community: [KPN Experia Box V10 ondersteuning](https://www.kpn.com/service/internet/experia-box-v10-handleiding-en-hulp-bij-problemen?utm_source=chatgpt.com).

# Docker configuratie op Ubuntu
Ik stel voor dat we beide instanties in één Docker Compose-project onderbrengen.

De configuratiebestanden worden gescheiden opgeslagen:

```text
<root>
├── docker-compose.yml
├── start-wireguard.sh
├── .env
├── admin/
│   └── config/
└── user/
    └── config/
```

De directories admin/config en user/config bevatten de private sleutels, serverconfiguraties en gegenereerde clientconfiguraties.

Belangrijk voor de verhuizing naar Raspberry Pi: deze directories zijn de blijvende configuratie. Je verhuist dus niet alleen de Docker-image, maar ook deze configuratiegegevens. De private sleutels moeten geheim blijven.

## Environment variables
Ik zou de volgende variabelen gebruiken:

| Variabele	      | ADMIN	                      | USER                         |
|-----------------|-----------------------------|------------------------------|
| SERVERURL	      | Jouw publieke IP/DNS	      | Idem                         |
| SERVERPORT	    | 51820	                      | 51821                        |
| PEERS	          | admin-laptop, admin-android | user-android                 |
| PEERDNS	        | 192.168.2.254	              | 192.168.2.254                |
| INTERNAL_SUBNET | 10.13.13.0	                | 10.13.14.0                   |
| ALLOWEDIPS	    | 192.168.2.0/24	            | Voorlopig nader in te vullen |
| PUID	          | 1000	                      | 1000                         |
| PGID	          | 1000	                      | 1000                         |
| TZ	            | Europe/Amsterdam	          | Europe/Amsterdam             | 

De LinuxServer-image gebruikt deze variabelen om de WireGuard-server en clientprofielen te genereren. De peers worden opgeslagen onder /config/peer_....  [LinuxServer.io](https://github.com/linuxserver/docker-wireguard)


Een belangrijk detail: ALLOWEDIPS bepaalt welke routes in het clientprofiel worden opgenomen. Het is geen server-side beveiligingsregel. Daarom gaan we de normale gebruikers straks ook met firewallregels beperken.

# Docker-compose

Hierbij zijn beide containers intern op poort 51820 bereikbaar. Docker vertaalt de externe poorten naar de interne poort.

De image is geschikt voor verschillende Linux-architecturen, waaronder ARM64. Dat maakt een latere migratie naar een Raspberry Pi 64-bit OS mogelijk. Controleer wel dat je Pi-model en OS ARM64 ondersteunen.

Nog niet als definitieve beveiligingsconfiguratie beschouwen: op dit moment kunnen de twee VPN-instanties wel afzonderlijke verbindingen maken, maar moeten de server-side toegangsregels nog worden aangebracht. Dat is essentieel voordat je de USER-instantie daadwerkelijk aan anderen beschikbaar stelt.


# Testen

Installeer [Wireguard](https://play.google.com/store/apps/details?id=com.wireguard.android) uit de google app store.
Controleer dat er geen andere VPN actief/always-on is, zoals bv firefox, duckduckgo. Via instellingen/netwerk en internet/vpn. Als dat wel zo is, dan kan Wireguard niet opstarten.

Gebruik de qr code voor [admin](./admin/config/peer_adminandroid/peer_adminandroid.png) of [user](./user/config/peer_userandroid/peer_userandroid.png). PS Deze bestanden staan niet in github!!!! Wel op de server.


# Netwerk routering

Mijn voorstel voor de implementatievolgorde:
1. Huidige firewall- en Dockerconfiguratie inventariseren.
2. De ADMIN- en USER-firewallregels in afzonderlijke scripts vastleggen.
3. De scripts automatisch bij het starten van WireGuard laten uitvoeren.
4. De hostfirewall controleren en waar nodig aanvullen.
5. ADMIN- en USER-verbindingen afzonderlijk testen.
6. Pas daarna de externe USER-poort 51821 openstellen.

## Analyse van de huidige situatie

Beveiliging nog niet voldoende

| Onderdeel	         | Huidige situatie                                |
|--------------------|-------------------------------------------------|
| UFW	               | Uitgeschakeld                                   |
| Firewallbackend    | iptables v1.8.10 met nftables-backend           |
| Docker-netwerk     | wireguard_default, subnet 172.20.0.0/16         |
| ADMIN-container    | 172.20.0.3                                      |
| USER-container     | 172.20.0.2                                      |
| Docker DOCKER-USER | Nog leeg                                        |
| Containerfirewall  | ADMIN	Staat al het doorgestuurde verkeer toe |
| Containerfirewall  | USER	Staat al het doorgestuurde verkeer toe     |
| NAT	               | Masquerading actief in beide containers         |

De huidige regels:
- \-A FORWARD \-i wg0 \-j ACCEPT
- \-A FORWARD \-o wg0 \-j ACCEPT
zijn te ruim. Ze maken nog geen onderscheid tussen ADMIN en USER.

Ook is de hostfirewall momenteel niet actief. De INPUT-keten heeft een standaardbeleid ACCEPT.

** Belangrijk: verkeer naar uranus zelf**

Er is een onderscheid tussen twee soorten verkeer:
1. Verkeer van USER naar een ander apparaat in het LAN loopt via forwarding.
2. Verkeer van USER naar 192.168.2.34 (uranus zelf) komt uiteindelijk bij de INPUT-keten van Ubuntu terecht.
Daarom is alleen een firewall in de WireGuard-container niet voldoende. We moeten ook op de Ubuntu-host toegang tot de eigen diensten beperken.

Omdat de containers NAT gebruiken, kan de host verkeer van USER herkennen aan het Docker-adres 172.20.0.2. ADMIN komt via 172.20.0.3.

Dat geeft ons een bruikbare manier om de groepen van elkaar te onderscheiden.

## De gewenste firewallarchitectuur

Ik stel voor om de regels op twee niveaus in te voeren.

### Laag 1 – WireGuard-containers
**ADMIN – 172.20.0.3**
- LAN 192.168.2.0/24: toestaan.
- ADMIN-clients onderling: toestaan.
- Overig verkeer: blokkeren.

**USER – 172.20.0.2**
- Naar uranus: alleen expliciet toegestane diensten.
- Naar overige LAN-apparaten: blokkeren.
- Naar ADMIN-clients: blokkeren.
- Overig verkeer: blokkeren.

### Laag 2 – Ubuntu-host uranus
- ADMIN-container mag de toegestane hostdiensten gebruiken.
- USER-container mag alleen de later gekozen USER-diensten gebruiken.
- SSH en Samba zijn voor USER geblokkeerd.
- Overige inkomende verbindingen worden niet zomaar toegelaten.

Ik zou hiervoor iptables gebruiken met de nftables-backend die je al hebt. Gebruik niet daarnaast een tweede, onafhankelijk beheerde nftables-configuratie. Zo houden we het beheer overzichtelijk.

## ADMIN en USER: containerfirewall

In beide containers gaan we een eigen firewallscript gebruiken.

De belangrijkste logica wordt:

**ADMIN:**

```text
ESTABLISHED,RELATED       ACCEPT
wg0 → LAN 192.168.2.0/24  ACCEPT
wg0 → ADMIN 10.13.13/24   ACCEPT
wg0 → overige             DROP
```

**USER:**

```text
ESTABLISHED,RELATED        ACCEPT
wg0 → toegestane hostpoort ACCEPT
wg0 → overige              DROP
```

Bij USER komt de precieze toegestane hostpoort nog in de configuratie. We moeten ook rekening houden met verkeer dat bestemd is voor de host zelf: dat gaat niet door de FORWARD-keten van de container, maar wordt door de host afgehandeld.

De bestaande LinuxServer-regels vervangen we gecontroleerd. We gaan dus niet zomaar alle iptables-regels wissen: de NAT-regels en Docker DNS-regels moeten behouden blijven.

## Ubuntu-host: geen UFW blindelings activeren

Je hebt ook libvirt-netwerken (virbr0 en virbr1) en Docker-netwerken. Een algemene wijziging van de standaard INPUT- of FORWARD-policy kan daardoor andere diensten verstoren.

Ik wil daarom geen ufw enable of iptables -F gebruiken.

We maken liever een eigen keten voor WireGuard-verkeer en koppelen die aan de bestaande INPUT-keten. De keten controleert specifiek verkeer vanaf:
- 172.20.0.3: ADMIN-container.
- 172.20.0.2: USER-container.
De bestaande Docker-regels laten we intact.

Ook zullen we controleren of IPv6 op de host onbedoeld toegang biedt. Je huidige Docker-configuratie toont vooral IPv4-regels.

## Nog één belangrijke vraag: welke dienst mag USER gebruiken?
Je hebt aangegeven:
- ADMIN mag SSH en Samba gebruiken.
- USER mag geen SSH en Samba gebruiken.
- USER mag wel beperkt toegang hebben tot 192.168.2.34.
Maar welke dienst moet USER dan wél kunnen gebruiken?

Denk bijvoorbeeld aan:
Dienst	Poort
Home Assistant	TCP 8123
Eigen webapplicatie	Afhankelijk van configuratie
Ik wil niet aannemen dat USER bijvoorbeeld toegang tot Home Assistant of openHAB nodig heeft.

## Requirements

### USER
**Beperkte toegang**

TCP 8123
Home Assistant op 192.168.2.34:8123

- Toestaan Home Assistant via TCP 8123.
- Blokkeren SSH TCP 22.
- Blokkeren Samba TCP 139 en 445.
- Blokkeren Node-RED TCP 1880, ESPHome TCP 6052 en alle overige diensten.
- Blokkeren Alle andere LAN-apparaten en ADMIN-clients.

**Beoogde verkeersregels**

| Verkeer	                    | Resultaat |
|-------------------------------|-----------|
| USER → uranus TCP 8123	    | Toestaan  |
| USER → uranus overige poorten	| Blokkeren |
| USER → andere LAN-apparaten	| Blokkeren |
| USER → ADMIN-clients	        | Blokkeren | 
| ADMIN → LAN	                | Toestaan  | 
| ADMIN → ADMIN-clients         | Toestaan  |

De Docker-IP-adressen zijn bekend

| Container	        | IP-adres   |
|-------------------|------------|
| wireguard-admin	| 172.20.0.3 |
| wireguard-user	| 172.20.0.2 |
| Docker gateway	| 172.20.0.1 |

## Trouble shouting

### Tonen activatie wireguard

#### Admin
```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker compose logs wireguard-admin
wireguard-admin  | [migrations] started
wireguard-admin  | [migrations] no migrations found
wireguard-admin  | ───────────────────────────────────────
wireguard-admin  | 
wireguard-admin  |       ██╗     ███████╗██╗ ██████╗
wireguard-admin  |       ██║     ██╔════╝██║██╔═══██╗
wireguard-admin  |       ██║     ███████╗██║██║   ██║
wireguard-admin  |       ██║     ╚════██║██║██║   ██║
wireguard-admin  |       ███████╗███████║██║╚██████╔╝
wireguard-admin  |       ╚══════╝╚══════╝╚═╝ ╚═════╝
wireguard-admin  | 
wireguard-admin  |    Brought to you by linuxserver.io
wireguard-admin  | ───────────────────────────────────────
wireguard-admin  | 
wireguard-admin  | To support the app dev(s) visit:
wireguard-admin  | WireGuard: https://www.wireguard.com/donations/
wireguard-admin  | 
wireguard-admin  | To support LSIO projects visit:
wireguard-admin  | https://www.linuxserver.io/donate/
wireguard-admin  | 
wireguard-admin  | ───────────────────────────────────────
wireguard-admin  | GID/UID
wireguard-admin  | ───────────────────────────────────────
wireguard-admin  | 
wireguard-admin  | User UID:    1000
wireguard-admin  | User GID:    1000
wireguard-admin  | ───────────────────────────────────────
wireguard-admin  | Linuxserver.io version: 1.0.20260223-r0-ls133
wireguard-admin  | Build-date: 2026-12-11T04:21:40+00:00
wireguard-admin  | ───────────────────────────────────────
wireguard-admin  |     
wireguard-admin  | Uname info: Linux wireguard-admin 7.0.0-44-generic #44~24.04.1-Ubuntu SMP PREEMPT_DYNAMIC Tue Nov 10 20:33:11 UTC 2 x86_64 GNU/Linux
wireguard-admin  | **** As the wireguard module is already active you can remove the SYS_MODULE capability from your container run/compose. ****
wireguard-admin  | ****     If your host does not automatically load the iptables module, you may still need the SYS_MODULE capability.     ****
wireguard-admin  | **** Server mode is selected ****
wireguard-admin  | **** External server address is set to home6.ddns.net ****
wireguard-admin  | **** External server port is set to 51820. Make sure that port is properly forwarded to port 51820 inside this container ****
wireguard-admin  | **** Internal subnet is set to 10.13.13.0 ****
wireguard-admin  | **** AllowedIPs for peers 192.168.2.0/24,10.13.13.0/24 ****
wireguard-admin  | **** Peer DNS servers will be set to 192.168.2.254 ****
wireguard-admin  | **** Server mode is selected ****
wireguard-admin  | **** No changes to parameters. Existing configs are used. ****
wireguard-admin  | [custom-init] No custom files found, skipping...
wireguard-admin  | maxprocs: Leaving GOMAXPROCS=14: CPU quota undefined
wireguard-admin  | .:53
wireguard-admin  | CoreDNS-1.13.2
wireguard-admin  | linux/amd64, go1.26.9, 
wireguard-admin  | **** Found WG conf /config/wg_confs/wg0.conf, adding to list ****
wireguard-admin  | **** Activating tunnel /config/wg_confs/wg0.conf ****
wireguard-admin  | [#] ip link add dev wg0 type wireguard
wireguard-admin  | [#] wg addconf wg0 /dev/fd/63
wireguard-admin  | [#] ip -4 address add 10.13.13.1 dev wg0
wireguard-admin  | [#] ip link set mtu 1420 up dev wg0
wireguard-admin  | [#] ip -4 route add 10.13.13.4/32 dev wg0
wireguard-admin  | [#] ip -4 route add 10.13.13.3/32 dev wg0
wireguard-admin  | [#] ip -4 route add 10.13.13.2/32 dev wg0
wireguard-admin  | [#] /config/admin-iptable.bash up
wireguard-admin  | ADMIN firewall geactiveerd
wireguard-admin  | **** All tunnels are now active ****
wireguard-admin  | [ls.io-init] done.

```
#### User

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker compose logs wireguard-user
wireguard-user  | [migrations] started
wireguard-user  | [migrations] no migrations found
wireguard-user  | ───────────────────────────────────────
wireguard-user  | 
wireguard-user  |       ██╗     ███████╗██╗ ██████╗
wireguard-user  |       ██║     ██╔════╝██║██╔═══██╗
wireguard-user  |       ██║     ███████╗██║██║   ██║
wireguard-user  |       ██║     ╚════██║██║██║   ██║
wireguard-user  |       ███████╗███████║██║╚██████╔╝
wireguard-user  |       ╚══════╝╚══════╝╚═╝ ╚═════╝
wireguard-user  | 
wireguard-user  |    Brought to you by linuxserver.io
wireguard-user  | ───────────────────────────────────────
wireguard-user  | 
wireguard-user  | To support the app dev(s) visit:
wireguard-user  | WireGuard: https://www.wireguard.com/donations/
wireguard-user  | 
wireguard-user  | To support LSIO projects visit:
wireguard-user  | https://www.linuxserver.io/donate/
wireguard-user  | 
wireguard-user  | ───────────────────────────────────────
wireguard-user  | GID/UID
wireguard-user  | ───────────────────────────────────────
wireguard-user  | 
wireguard-user  | User UID:    1000
wireguard-user  | User GID:    1000
wireguard-user  | ───────────────────────────────────────
wireguard-user  | Linuxserver.io version: 1.0.20260223-r0-ls133
wireguard-user  | Build-date: 2026-12-11T04:21:40+00:00
wireguard-user  | ───────────────────────────────────────
wireguard-user  |     
wireguard-user  | Uname info: Linux wireguard-user 7.0.0-44-generic #44~24.04.1-Ubuntu SMP PREEMPT_DYNAMIC Tue Nov 10 20:33:11 UTC 2 x86_64 GNU/Linux
wireguard-user  | **** As the wireguard module is already active you can remove the SYS_MODULE capability from your container run/compose. ****
wireguard-user  | ****     If your host does not automatically load the iptables module, you may still need the SYS_MODULE capability.     ****
wireguard-user  | **** Server mode is selected ****
wireguard-user  | **** External server address is set to home6.ddns.net ****
wireguard-user  | **** External server port is set to 51821. Make sure that port is properly forwarded to port 51820 inside this container ****
wireguard-user  | **** Internal subnet is set to 10.13.14.0 ****
wireguard-user  | **** AllowedIPs for peers 192.168.2.0/24,10.13.14.0/24 ****
wireguard-user  | **** Peer DNS servers will be set to 192.168.2.254 ****
wireguard-user  | **** Server mode is selected ****
wireguard-user  | **** No changes to parameters. Existing configs are used. ****
wireguard-user  | [custom-init] No custom files found, skipping...
wireguard-user  | maxprocs: Leaving GOMAXPROCS=14: CPU quota undefined
wireguard-user  | .:53
wireguard-user  | CoreDNS-1.13.2
wireguard-user  | linux/amd64, go1.26.9, 
wireguard-user  | **** Found WG conf /config/wg_confs/wg0.conf, adding to list ****
wireguard-user  | **** Activating tunnel /config/wg_confs/wg0.conf ****
wireguard-user  | [#] ip link add dev wg0 type wireguard
wireguard-user  | [#] wg addconf wg0 /dev/fd/63
wireguard-user  | [#] ip -4 address add 10.13.14.1 dev wg0
wireguard-user  | [#] ip link set mtu 1420 up dev wg0
wireguard-user  | [#] ip -4 route add 10.13.14.2/32 dev wg0
wireguard-user  | [#] /config/user-iptable.bash up
wireguard-user  | USER firewall geactiveerd
wireguard-user  | **** All tunnels are now active ****
wireguard-user  | [ls.io-init] done.

```

### Tonen routing gegevens

#### Admin
```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-admin ip route show
default via 172.20.0.1 dev eth0 
10.13.13.2 dev wg0 scope link 
10.13.13.3 dev wg0 scope link 
10.13.13.4 dev wg0 scope link 
172.20.0.0/16 dev eth0 proto kernel scope link src 172.20.0.3 
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-admin ip rule show
0:	from all lookup local
32766:	from all lookup main
32767:	from all lookup default
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-admin ip route show table all
default via 172.20.0.1 dev eth0 
10.13.13.2 dev wg0 scope link 
10.13.13.3 dev wg0 scope link 
10.13.13.4 dev wg0 scope link 
172.20.0.0/16 dev eth0 proto kernel scope link src 172.20.0.3 
local 10.13.13.1 dev wg0 table local proto kernel scope host src 10.13.13.1 
local 127.0.0.0/8 dev lo table local proto kernel scope host src 127.0.0.1 
local 127.0.0.1 dev lo table local proto kernel scope host src 127.0.0.1 
broadcast 127.255.255.255 dev lo table local proto kernel scope link src 127.0.0.1 
local 172.20.0.3 dev eth0 table local proto kernel scope host src 172.20.0.3 
broadcast 172.20.255.255 dev eth0 table local proto kernel scope link src 172.20.0.3 
local ::1 dev lo table local proto kernel metric 0 pref medium
multicast ff00::/8 dev wg0 table local proto kernel metric 256 pref medium

bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-admin iptables -L FORWARD -n -v --line-numbers
Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination         
1        0     0 VPN-ACL    all  --  wg0    *       0.0.0.0/0            0.0.0.0/0           
2        0     0 VPN-ACL    all  --  *      wg0     0.0.0.0/0            0.0.0.0/0           
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-admin iptables -L VPN-ACL -n -v
Chain VPN-ACL (2 references)
 pkts bytes target     prot opt in     out     source               destination         
    0     0 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
    0     0 ACCEPT     all  --  wg0    *       10.13.13.0/24        192.168.2.0/24      
    0     0 ACCEPT     all  --  wg0    *       10.13.13.0/24        10.13.13.0/24       
    0     0 DROP       all  --  *      *       0.0.0.0/0            0.0.0.0/0           
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 

vpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-admin iptables -L  -n -v
Chain INPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         

Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         
    0     0 VPN-ACL    all  --  wg0    *       0.0.0.0/0            0.0.0.0/0           
    0     0 VPN-ACL    all  --  *      wg0     0.0.0.0/0            0.0.0.0/0           

Chain OUTPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         

Chain VPN-ACL (2 references)
 pkts bytes target     prot opt in     out     source               destination         
    0     0 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
    0     0 ACCEPT     all  --  wg0    *       10.13.13.0/24        192.168.2.0/24      
    0     0 ACCEPT     all  --  wg0    *       10.13.13.0/24        10.13.13.0/24       
    0     0 DROP       all  --  *      *       0.0.0.0/0            0.0.0.0/0  

bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-admin iptables -L  -n -v
Chain INPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         

Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         
    0     0 VPN-ACL    all  --  wg0    *       0.0.0.0/0            0.0.0.0/0           
    0     0 VPN-ACL    all  --  *      wg0     0.0.0.0/0            0.0.0.0/0           

Chain OUTPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         

Chain VPN-ACL (2 references)
 pkts bytes target     prot opt in     out     source               destination         
    0     0 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
    0     0 ACCEPT     all  --  wg0    *       10.13.13.0/24        192.168.2.0/24      
    0     0 ACCEPT     all  --  wg0    *       10.13.13.0/24        10.13.13.0/24       
    0     0 DROP       all  --  *      *       0.0.0.0/0            0.0.0.0/0          
```

#### User

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-user ip route show
default via 172.20.0.1 dev eth0 
10.13.14.2 dev wg0 scope link 
172.20.0.0/16 dev eth0 proto kernel scope link src 172.20.0.2 
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-user ip rule show
0:	from all lookup local
32766:	from all lookup main
32767:	from all lookup default
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-user ip route show table all
default via 172.20.0.1 dev eth0 
10.13.14.2 dev wg0 scope link 
172.20.0.0/16 dev eth0 proto kernel scope link src 172.20.0.2 
local 10.13.14.1 dev wg0 table local proto kernel scope host src 10.13.14.1 
local 127.0.0.0/8 dev lo table local proto kernel scope host src 127.0.0.1 
local 127.0.0.1 dev lo table local proto kernel scope host src 127.0.0.1 
broadcast 127.255.255.255 dev lo table local proto kernel scope link src 127.0.0.1 
local 172.20.0.2 dev eth0 table local proto kernel scope host src 172.20.0.2 
broadcast 172.20.255.255 dev eth0 table local proto kernel scope link src 172.20.0.2 
local ::1 dev lo table local proto kernel metric 0 pref medium
multicast ff00::/8 dev wg0 table local proto kernel metric 256 pref medium
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 

bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-user iptables -L FORWARD -n -v --line-numbers
Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination         
1        0     0 VPN-ACL    all  --  wg0    *       0.0.0.0/0            0.0.0.0/0           
2        0     0 VPN-ACL    all  --  *      wg0     0.0.0.0/0            0.0.0.0/0           
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-user iptables -L VPN-ACL -n -v
Chain VPN-ACL (2 references)
 pkts bytes target     prot opt in     out     source               destination         
    0     0 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
    0     0 ACCEPT     tcp  --  wg0    *       10.13.14.0/24        192.168.2.34         tcp dpt:8123
    0     0 DROP       all  --  *      *       0.0.0.0/0            0.0.0.0/0           
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 

bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-user iptables -L  -n -v
Chain INPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         

Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         
    0     0 VPN-ACL    all  --  wg0    *       0.0.0.0/0            0.0.0.0/0           
    0     0 VPN-ACL    all  --  *      wg0     0.0.0.0/0            0.0.0.0/0           

Chain OUTPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         

Chain VPN-ACL (2 references)
 pkts bytes target     prot opt in     out     source               destination         
    0     0 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
    0     0 ACCEPT     tcp  --  wg0    *       10.13.14.0/24        192.168.2.34         tcp dpt:8123
    0     0 DROP       all  --  *      *       0.0.0.0/0            0.0.0.0/0        

bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-user iptables -L  -n -v
Chain INPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         

Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         
    0     0 VPN-ACL    all  --  wg0    *       0.0.0.0/0            0.0.0.0/0           
    0     0 VPN-ACL    all  --  *      wg0     0.0.0.0/0            0.0.0.0/0           

Chain OUTPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         

Chain VPN-ACL (2 references)
 pkts bytes target     prot opt in     out     source               destination         
    0     0 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
    0     0 ACCEPT     tcp  --  wg0    *       10.13.14.0/24        192.168.2.34         tcp dpt:8123
    0     0 DROP       all  --  *      *       0.0.0.0/0            0.0.0.0/0           
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 

```

### Configuratie controleren

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker compose config
name: wireguard
services:
  wireguard-admin:
    restart: unless-stopped
    container_name: wireguard-admin
    cap_add:
      - NET_ADMIN
      - SYS_MODULE
    environment:
      ALLOWEDIPS: 192.168.2.0/24,10.13.13.0/24
      INTERNAL_SUBNET: 10.13.13.0
      LOG_CONFS: "false"
      PEERDNS: auto
      PEERS: adminubuntu,adminwindows,adminandroid
      PGID: "1000"
      PUID: "1000"
      SERVERPORT: "51820"
      SERVERURL: home6.ddns.net
      TZ: Europe/Amsterdam
    hostname: wireguard-admin
    image: lscr.io/linuxserver/wireguard:latest
    networks:
      default: null
    sysctls:
      net.ipv4.conf.all.src_valid_mark: "1"
    volumes:
      - type: bind
        source: /home/bvpelt/Develop/openhab-deploy/wireguard/admin/config
        target: /config
        bind: {}
      - type: bind
        source: /lib/modules
        target: /lib/modules
        read_only: true
        bind: {}
    ports:
      - mode: ingress
        target: 51820
        published: "51820"
        protocol: udp
  wireguard-user:
    restart: unless-stopped
    container_name: wireguard-user
    cap_add:
      - NET_ADMIN
      - SYS_MODULE
    environment:
      ALLOWEDIPS: 192.168.2.34/32
      INTERNAL_SUBNET: 10.13.14.0
      LOG_CONFS: "false"
      PEERDNS: auto
      PEERS: userandroid
      PGID: "1000"
      PUID: "1000"
      SERVERPORT: "51821"
      SERVERURL: home6.ddns.net
      TZ: Europe/Amsterdam
    hostname: wireguard-user
    image: lscr.io/linuxserver/wireguard:latest
    networks:
      default: null
    sysctls:
      net.ipv4.conf.all.src_valid_mark: "1"
    volumes:
      - type: bind
        source: /home/bvpelt/Develop/openhab-deploy/wireguard/user/config
        target: /config
        bind: {}
      - type: bind
        source: /lib/modules
        target: /lib/modules
        read_only: true
        bind: {}
    ports:
      - mode: ingress
        target: 51820
        published: "51821"
        protocol: udp
networks:
  default:
    name: wireguard_default
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 

```

### Netwerk verbindingen

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-admin ss -tunap
Netid State     Recv-Q Send-Q Local Address:Port  Peer Address:PortProcess
udp   UNCONN    0      0         127.0.0.11:39265      0.0.0.0:*   
udp   ESTAB     0      0          127.0.0.1:42596   127.0.0.11:53   users:(("coredns",pid=270,fd=9))
udp   UNCONN    0      0            0.0.0.0:51820      0.0.0.0:*   
udp   ESTAB     0      0          127.0.0.1:55769   127.0.0.11:53   users:(("coredns",pid=270,fd=8))
udp   UNCONN    0      0                  *:53               *:*    users:(("coredns",pid=270,fd=7))
udp   UNCONN    0      0               [::]:51820         [::]:*   
tcp   LISTEN    0      4096      127.0.0.11:46389      0.0.0.0:*   
tcp   TIME-WAIT 0      0          127.0.0.1:37990    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42216    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42240    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42260    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42266    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42286    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42306    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42324    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42342    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42356    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42386    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42448    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42468    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42480    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42500    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42524    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42544    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42564    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42578    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42594    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:42620    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:43350    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:43378    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:43402    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:43424    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:43428    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:43440    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:43452    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:43464    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:43478    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:48130    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:48148    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:48168    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:48184    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:48204    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:48226    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:48256    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:48286    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:48304    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:48322    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:53490    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:53512    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:53524    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:53542    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:53556    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:53572    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:53600    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:53606    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:53634    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:53654    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:57386    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:57406    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:57418    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:57442    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:57470    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:57476    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:57498    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:57510    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:57534    127.0.0.1:8080
tcp   TIME-WAIT 0      0          127.0.0.1:57562    127.0.0.1:8080
tcp   LISTEN    0      4096               *:8080             *:*    users:(("coredns",pid=270,fd=3))
tcp   LISTEN    0      4096               *:53               *:*    users:(("coredns",pid=270,fd=6))
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 

```

### Support

Support Info

#### Shell access whilst the container is running:

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec -it wireguard-admin /bin/bash
root@wireguard-admin:/# ifconfig
eth0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet 172.20.0.2  netmask 255.255.0.0  broadcast 172.20.255.255
        ether 6e:0b:d7:94:46:c0  txqueuelen 0  (Ethernet)
        RX packets 3892  bytes 2912977 (2.7 MiB)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 4649  bytes 2991127 (2.8 MiB)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0

lo: flags=73<UP,LOOPBACK,RUNNING>  mtu 65536
        inet 127.0.0.1  netmask 255.0.0.0
        inet6 ::1  prefixlen 128  scopeid 0x10<host>
        loop  txqueuelen 1000  (Local Loopback)
        RX packets 32316  bytes 2423278 (2.3 MiB)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 32316  bytes 2423278 (2.3 MiB)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0

wg0: flags=209<UP,POINTOPOINT,RUNNING,NOARP>  mtu 1420
        inet 10.13.13.1  netmask 255.255.255.255  destination 10.13.13.1
        unspec 00-00-00-00-00-00-00-00-00-00-00-00-00-00-00-00  txqueuelen 1000  (UNSPEC)
        RX packets 2186  bytes 289284 (282.5 KiB)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 2689  bytes 2671196 (2.5 MiB)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0

root@wireguard-admin:/# ip route list
default via 172.20.0.1 dev eth0 
10.13.13.2 dev wg0 scope link 
10.13.13.3 dev wg0 scope link 
10.13.13.4 dev wg0 scope link 
172.20.0.0/16 dev eth0 proto kernel scope link src 172.20.0.2 
root@wireguard-admin:/# 
exit

```

#### Monitor the logs of the container in realtime:


```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker logs -f wireguard-admin
[migrations] started
[migrations] no migrations found
───────────────────────────────────────

      ██╗     ███████╗██╗ ██████╗
      ██║     ██╔════╝██║██╔═══██╗
      ██║     ███████╗██║██║   ██║
      ██║     ╚════██║██║██║   ██║
      ███████╗███████║██║╚██████╔╝
      ╚══════╝╚══════╝╚═╝ ╚═════╝

   Brought to you by linuxserver.io
───────────────────────────────────────

To support the app dev(s) visit:
WireGuard: https://www.wireguard.com/donations/

To support LSIO projects visit:
https://www.linuxserver.io/donate/

───────────────────────────────────────
GID/UID
───────────────────────────────────────

User UID:    1000
User GID:    1000
───────────────────────────────────────
Linuxserver.io version: 1.0.20260223-r0-ls133
Build-date: 2026-12-11T04:21:40+00:00
───────────────────────────────────────
    
Uname info: Linux wireguard-admin 7.0.0-44-generic #44~24.04.1-Ubuntu SMP PREEMPT_DYNAMIC Tue Nov 10 20:33:11 UTC 2 x86_64 GNU/Linux
**** As the wireguard module is already active you can remove the SYS_MODULE capability from your container run/compose. ****
****     If your host does not automatically load the iptables module, you may still need the SYS_MODULE capability.     ****
**** Server mode is selected ****
**** External server address is set to home6.ddns.net ****
**** External server port is set to 51820. Make sure that port is properly forwarded to port 51820 inside this container ****
**** Internal subnet is set to 10.13.13.0 ****
**** AllowedIPs for peers 192.168.2.0/24,10.13.13.0/24 ****
**** PEERDNS var is either not set or is set to "auto", setting peer DNS to 10.13.13.1 to use wireguard docker host's DNS. ****
**** Server mode is selected ****
**** No changes to parameters. Existing configs are used. ****
[custom-init] No custom files found, skipping...
maxprocs: Leaving GOMAXPROCS=14: CPU quota undefined
.:53
CoreDNS-1.13.2
linux/amd64, go1.26.9, 
**** Found WG conf /config/wg_confs/wg0.conf, adding to list ****
**** Activating tunnel /config/wg_confs/wg0.conf ****
[#] ip link add dev wg0 type wireguard
[#] wg addconf wg0 /dev/fd/63
[#] ip -4 address add 10.13.13.1 dev wg0
[#] ip link set mtu 1420 up dev wg0
[#] ip -4 route add 10.13.13.4/32 dev wg0
[#] ip -4 route add 10.13.13.3/32 dev wg0
[#] ip -4 route add 10.13.13.2/32 dev wg0
[#] iptables -A FORWARD -i wg0 -j ACCEPT; iptables -A FORWARD -o wg0 -j ACCEPT; iptables -t nat -A POSTROUTING -o eth+ -j MASQUERADE
**** All tunnels are now active ****
[ls.io-init] done.

```

#### Container version number:


```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker inspect -f '{{ index .Config.Labels "build_version" }}' wireguard-admin
Linuxserver.io version:- 1.0.20260223-r0-ls133 Build-date:- 2026-12-11T04:21:40+00:00
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 
```

#### Image version number:


```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker inspect -f '{{ index .Config.Labels "build_version" }}' lscr.io/linuxserver/wireguard:latest
Linuxserver.io version:- 1.0.20260223-r0-ls133 Build-date:- 2026-12-11T04:21:40+00:00
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 
```


## Config

When peer is active

```bash
docker exec -it wireguard-admin /app/show-peer adminandroid
```

shows the qr code for that peer.

### Updates

Most of our images are static, versioned, and require an image update and container recreation to update the app inside. With some exceptions (noted in the relevant readme.md), we do not recommend or support updating apps inside the container. Please consult the Application Setup section above to see if it is recommended for the image.

Below are the instructions for updating containers:

Via Docker Compose¶

#### Updates 

- Update images
  - All images
    > ```docker-compose pull```
  - Single image
    > ```docker-compose pull wireguard-admin```
- Update containers
  - All containers
    > ```docker-compose up -d```
  - Single container
    > ```docker-compose up -d wireguard-admin```
- Remove the old dangling images
  > ```docker image prune```
