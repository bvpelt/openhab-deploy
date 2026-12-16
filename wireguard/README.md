# Wireguard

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

| Variabele	      | ADMIN	                    | USER                         |
|-----------------|-----------------------------|------------------------------|
| SERVERURL	      | Jouw publieke IP/DNS	    | Idem                         |
| SERVERPORT	  | 51820	                    | 51821                        |
| PEERS	          | admin-laptop, admin-android | user-android                 |
| PEERDNS	      | 192.168.2.254	            | 192.168.2.254                |
| INTERNAL_SUBNET | 10.13.13.0	                | 10.13.14.0                   |
| ALLOWEDIPS	  | 192.168.2.0/24	            | Voorlopig nader in te vullen |
| PUID	          | 1000	                    | 1000                         |
| PGID	          | 1000	                    | 1000                         |
| TZ	          | Europe/Amsterdam	        | Europe/Amsterdam             | 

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
| UFW	             | Uitgeschakeld                                   |
| Firewallbackend    | iptables v1.8.10 met nftables-backend           |
| Docker-netwerk     | wireguard_default, subnet 172.20.0.0/16         |
| ADMIN-container    | 172.20.0.3                                      |
| USER-container     | 172.20.0.2                                      |
| Docker DOCKER-USER | Nog leeg                                        |
| Containerfirewall  | ADMIN	Staat al het doorgestuurde verkeer toe |
| Containerfirewall  | USER	Staat al het doorgestuurde verkeer toe     |
| NAT	             | Masquerading actief in beide containers         |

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