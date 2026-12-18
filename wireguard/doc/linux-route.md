# Routing in linux

Op linux wordt iproute2 gebruikt.
iproute2 is de verzameling Linux-hulpprogramma's waarmee je de netwerkconfiguratie van de Linux-kernel beheert.

Het belangrijkste programma is: ```ip```.
Hiermee kun je beheren:

| Onderdeel	 | Betekenis                  |
|------------|----------------------------|
| ip link	 | Netwerkinterfaces          |
| ip addr	 | IP-adressen                |
| ip route	 | Routingtabellen            |
| ip rule	 | Policy-based routing       |
| ip neigh	 | ARP- en NDP-buurinformatie |
| ip netns	 | Netwerknaamruimtes         |
| ip tunnel	 | IP-tunnels                 |

Examples:

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip
Usage: ip [ OPTIONS ] OBJECT { COMMAND | help }
       ip [ -force ] -batch filename
where  OBJECT := { address | addrlabel | amt | fou | help | ila | ioam | l2tp |
                   link | macsec | maddress | monitor | mptcp | mroute | mrule |
                   neighbor | neighbour | netconf | netns | nexthop | ntable |
                   ntbl | route | rule | sr | tap | tcpmetrics |
                   token | tunnel | tuntap | vrf | xfrm }
       OPTIONS := { -V[ersion] | -s[tatistics] | -d[etails] | -r[esolve] |
                    -h[uman-readable] | -iec | -j[son] | -p[retty] |
                    -f[amily] { inet | inet6 | mpls | bridge | link } |
                    -4 | -6 | -M | -B | -0 |
                    -l[oops] { maximum-addr-flush-attempts } | -br[ief] |
                    -o[neline] | -t[imestamp] | -ts[hort] | -b[atch] [filename] |
                    -rc[vbuf] [size] | -n[etns] name | -N[umeric] | -a[ll] |
                    -c[olor]}
bvpelt@uranus:~/Develop/openhab-deploy$ ip link
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN mode DEFAULT group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
2: enp0s31f6: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc fq_codel state DOWN mode DEFAULT group default qlen 1000
    link/ether 84:ba:59:a4:1b:db brd ff:ff:ff:ff:ff:ff
3: wlp0s20f3: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP mode DORMANT group default qlen 1000
    link/ether d0:57:7e:44:5b:c4 brd ff:ff:ff:ff:ff:ff
4: virbr0: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN mode DEFAULT group default qlen 1000
    link/ether 52:54:00:5c:ad:81 brd ff:ff:ff:ff:ff:ff
5: virbr1: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN mode DEFAULT group default qlen 1000
    link/ether 52:54:00:cd:ff:53 brd ff:ff:ff:ff:ff:ff
6: br-90631bbc70c3: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN mode DEFAULT group default 
    link/ether f2:b3:1c:fb:58:50 brd ff:ff:ff:ff:ff:ff
7: docker0: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN mode DEFAULT group default 
    link/ether 22:38:f6:15:fe:e5 brd ff:ff:ff:ff:ff:ff
8: br-547508297e19: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP mode DEFAULT group default 
    link/ether ba:b5:15:80:88:67 brd ff:ff:ff:ff:ff:ff
9: br-5f29a48ddd5d: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN mode DEFAULT group default 
    link/ether 96:da:74:65:72:84 brd ff:ff:ff:ff:ff:ff
41: veth8f792f7@if2: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue master br-547508297e19 state UP mode DEFAULT group default 
    link/ether 3e:d3:38:8e:d4:5b brd ff:ff:ff:ff:ff:ff link-netnsid 0
42: veth234adee@if2: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue master br-547508297e19 state UP mode DEFAULT group default 
    link/ether a6:bf:52:76:f4:0a brd ff:ff:ff:ff:ff:ff link-netnsid 1
bvpelt@uranus:~/Develop/openhab-deploy$ ip addr
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host noprefixroute 
       valid_lft forever preferred_lft forever
2: enp0s31f6: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc fq_codel state DOWN group default qlen 1000
    link/ether 84:ba:59:a4:1b:db brd ff:ff:ff:ff:ff:ff
3: wlp0s20f3: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP group default qlen 1000
    link/ether d0:57:7e:44:5b:c4 brd ff:ff:ff:ff:ff:ff
    inet 192.168.2.34/24 brd 192.168.2.255 scope global dynamic noprefixroute wlp0s20f3
       valid_lft 85717sec preferred_lft 85717sec
    inet6 2a02:a470:a11a:0:65b5:be5b:cbb8:8bb9/64 scope global temporary dynamic 
       valid_lft 86352sec preferred_lft 552sec
    inet6 2a02:a470:a11a:0:2524:9f49:def4:ea7a/64 scope global dynamic mngtmpaddr noprefixroute 
       valid_lft 86352sec preferred_lft 552sec
    inet6 fe80::8eea:a372:f8d2:bd17/64 scope link noprefixroute 
       valid_lft forever preferred_lft forever
4: virbr0: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN group default qlen 1000
    link/ether 52:54:00:5c:ad:81 brd ff:ff:ff:ff:ff:ff
    inet 192.168.122.1/24 brd 192.168.122.255 scope global virbr0
       valid_lft forever preferred_lft forever
5: virbr1: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN group default qlen 1000
    link/ether 52:54:00:cd:ff:53 brd ff:ff:ff:ff:ff:ff
    inet 192.168.39.1/24 brd 192.168.39.255 scope global virbr1
       valid_lft forever preferred_lft forever
6: br-90631bbc70c3: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN group default 
    link/ether f2:b3:1c:fb:58:50 brd ff:ff:ff:ff:ff:ff
    inet 172.18.0.1/16 brd 172.18.255.255 scope global br-90631bbc70c3
       valid_lft forever preferred_lft forever
7: docker0: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN group default 
    link/ether 22:38:f6:15:fe:e5 brd ff:ff:ff:ff:ff:ff
    inet 172.17.0.1/16 brd 172.17.255.255 scope global docker0
       valid_lft forever preferred_lft forever
8: br-547508297e19: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP group default 
    link/ether ba:b5:15:80:88:67 brd ff:ff:ff:ff:ff:ff
    inet 172.20.0.1/16 brd 172.20.255.255 scope global br-547508297e19
       valid_lft forever preferred_lft forever
    inet6 fe80::b8b5:15ff:fe80:8867/64 scope link 
       valid_lft forever preferred_lft forever
9: br-5f29a48ddd5d: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN group default 
    link/ether 96:da:74:65:72:84 brd ff:ff:ff:ff:ff:ff
    inet 172.19.0.1/16 brd 172.19.255.255 scope global br-5f29a48ddd5d
       valid_lft forever preferred_lft forever
41: veth8f792f7@if2: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue master br-547508297e19 state UP group default 
    link/ether 3e:d3:38:8e:d4:5b brd ff:ff:ff:ff:ff:ff link-netnsid 0
    inet6 fe80::3cd3:38ff:fe8e:d45b/64 scope link 
       valid_lft forever preferred_lft forever
42: veth234adee@if2: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue master br-547508297e19 state UP group default 
    link/ether a6:bf:52:76:f4:0a brd ff:ff:ff:ff:ff:ff link-netnsid 1
    inet6 fe80::a4bf:52ff:fe76:f40a/64 scope link 
       valid_lft forever preferred_lft forever
bvpelt@uranus:~/Develop/openhab-deploy$ ip route
default via 192.168.2.254 dev wlp0s20f3 proto dhcp src 192.168.2.34 metric 600 
172.17.0.0/16 dev docker0 proto kernel scope link src 172.17.0.1 linkdown 
172.18.0.0/16 dev br-90631bbc70c3 proto kernel scope link src 172.18.0.1 linkdown 
172.19.0.0/16 dev br-5f29a48ddd5d proto kernel scope link src 172.19.0.1 linkdown 
172.20.0.0/16 dev br-547508297e19 proto kernel scope link src 172.20.0.1 
192.168.2.0/24 dev wlp0s20f3 proto kernel scope link src 192.168.2.34 metric 600 
192.168.39.0/24 dev virbr1 proto kernel scope link src 192.168.39.1 linkdown 
192.168.122.0/24 dev virbr0 proto kernel scope link src 192.168.122.1 linkdown 
bvpelt@uranus:~/Develop/openhab-deploy$ ip rule
0:	from all lookup local
32766:	from all lookup main
32767:	from all lookup default
bvpelt@uranus:~/Develop/openhab-deploy$ ip neigh
192.168.2.17 dev wlp0s20f3 FAILED 
192.168.2.10 dev wlp0s20f3 lladdr 50:3d:d1:ff:7f:d3 REACHABLE 
192.168.2.6 dev wlp0s20f3 lladdr d8:10:68:95:b1:10 STALE 
192.168.2.15 dev wlp0s20f3 FAILED 
192.168.2.9 dev wlp0s20f3 lladdr 50:26:ef:b1:24:ae STALE 
192.168.2.5 dev wlp0s20f3 lladdr 88:57:1d:4f:82:00 STALE 
192.168.2.2 dev wlp0s20f3 lladdr 00:1d:c0:65:c5:22 REACHABLE 
192.168.2.254 dev wlp0s20f3 lladdr 74:a7:8e:cc:6c:2e REACHABLE 
192.168.2.11 dev wlp0s20f3 lladdr 42:3b:47:e1:e3:89 STALE 
192.168.2.7 dev wlp0s20f3 lladdr 00:06:78:57:a0:f6 REACHABLE 
192.168.2.12 dev wlp0s20f3 lladdr 70:ee:50:37:ff:20 STALE 
192.168.2.21 dev wlp0s20f3 FAILED 
192.168.2.1 dev wlp0s20f3 lladdr 00:02:9b:e2:90:43 STALE 
192.168.2.14 dev wlp0s20f3 lladdr 30:83:d2:de:09:b1 STALE 
192.168.2.8 dev wlp0s20f3 lladdr 10:0d:7f:50:50:6a STALE 
192.168.2.4 dev wlp0s20f3 lladdr 50:3d:d1:c4:92:82 STALE 
fe80::76a7:8eff:fecc:6c2e dev wlp0s20f3 lladdr 74:a7:8e:cc:6c:2e router REACHABLE 
bvpelt@uranus:~/Develop/openhab-deploy$ ip netns
bvpelt@uranus:~/Develop/openhab-deploy$ ip tunnel
bvpelt@uranus:~/Develop/openhab-deploy$ 

```

Een IP-adres, een routingregel en een firewallregel zijn drie verschillende zaken.
- Een IP-adres bepaalt onder andere welke adressen lokaal bij een interface horen.
- Een routingregel bepaalt via welke interface en gateway een pakket wordt verstuurd.
- Een firewallregel bepaalt of een pakket wordt toegestaan of geblokkeerd.

Deze mechanismen werken samen, maar hebben ieder hun eigen functie.

Verder komen aan de orde:

1. Module 1 – Netwerkconcepten
   > IP-adressen, subnetten, interfaces, gateways, routing en de Linux-netwerkstack.
   Fundament
2. Module 2 – Netwerkinterfaces met ip link
   > Interfaces bekijken, activeren, deactiveren en configureren.
3. Module 3 – IP-adressen met ip addr
   > IPv4, IPv6, prefixen, meerdere adressen en configuratie.
4. Module 4 – Routingtabellen met ip route
   >Direct verbonden netwerken, statische routes, default routes, gateways en routeprioriteiten.
5. Module 5 – Policy-based routing met ip rule
   > Meerdere routingtabellen, bronadresselectie, prioriteiten en routing policies.
6. Module 6 – Geavanceerde routing
   > fwmark, TOS, routing vanuit meerdere netwerkverbindingen en VPN-routing.
7. Module 7 – Diagnostiek en testen
   > ip route get, ip monitor, ping, tracepath, tcpdump en foutanalyse.
8. Module 8 – Persistentie en automatisering
   > Configuratie bewaren met Netplan, systemd-networkd en scripts.
9. Module 9 – Praktijkproject
   > Een compleet netwerk configureren met LAN, WireGuard, verschillende gebruikersgroepen, routing policies en firewallregels.

# Module 1 – Netwerkconcepten 

## Hoe werkt routing?

Stel dat je computer een netwerkpakket wil versturen naar 8.8.8.8.

De Linux-kernel moet een aantal vragen beantwoorden:
1. Is het bestemmingsadres van mijzelf?
2. Bevindt de bestemming zich in een rechtstreeks aangesloten netwerk?
3. Zo niet, via welke gateway moet het pakket worden verstuurd?
4. Welke netwerkinterface moet worden gebruikt?
5. Is er een specifieke routing policy van toepassing?
De kernel gebruikt hiervoor twee belangrijke mechanismen:
- FIB (Forwarding Information Base): de feitelijke routingtabellen.
- RPDB (Routing Policy Database): bepaalt welke routingtabel(len) geraadpleegd worden.
De RPDB wordt beheerd met ```ip rule```; de FIB met ```ip route```. 

Stel onderstaande figuur geeft netwerk weer

![linux-routing-01](./images/linux-routing-01.png)

De Linux-computer heeft:

| Eigenschap	| Waarde         |
|---------------|----------------|
| IP-adres	    | 192.168.2.10   |
| Netmask	    | 255.255.255.0  |
| Prefix	    | /24            |
| Netwerk	    | 192.168.2.0/24 |
| Gateway	    | 192.168.2.254  |
| Interface	    | eth0           |

Als de computer een pakket naar 192.168.2.50 wil versturen, kan dat rechtstreeks via eth0. Want 192.168.2.50 is onderdeel van zelfde netwerk als de linux computer.

Wil hij een pakket naar 8.8.8.8 versturen, dan gebruikt hij de gateway.

## Belangrijkste routingbegrippen
- Directly connected route

   Een netwerk dat rechtstreeks op een interface is aangesloten. In voorbeeld eth0.

   Bijvoorbeeld:
   192.168.2.0/24 dev eth0

- Statische route

   Een route die je zelf toevoegt:
   10.20.0.0/16 via 192.168.2.253

   Dit betekent: stuur verkeer naar netwerk 10.20.0.0/16 via gateway 192.168.2.253.

- Default route

   De route die wordt gebruikt als geen specifiekere route van toepassing is.
   default via 192.168.2.254 dev eth0


   Dit is feitelijk de route voor 0.0.0.0/0.

## Hoe kiest Linux een route?
Een belangrijk principe is Longest Prefix Match.

Stel dat je deze routes hebt:

| Bestemming	| Gateway       |
|---------------|---------------|
| 0.0.0.0/0	    | 192.168.2.254 |
| 10.0.0.0/8	| 192.168.2.253 |
| 10.20.0.0/16	| 192.168.2.252 |
| 10.20.30.0/24	| rechtstreeks  |

Voor bestemming 10.20.30.45 kiest Linux de route /24, omdat deze het meest specifiek is.

De algemene volgorde is:
1. Langste passende prefix.
2. Bij gelijkwaardige prefixes spelen onder andere metrics en nexthop-selectie een rol.

**Let op: dit is de selectie binnen een routingtabel. Bij policy-based routing bepaalt de RPDB eerst welke tabel wordt geraadpleegd.**

## Je eerste inspectiecommando's
Voordat je iets wijzigt, moet je de bestaande configuratie begrijpen.

Voer op Ubuntu de volgende commando's uit.

Bepaal Netwerkinterfaces

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip link show
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN mode DEFAULT group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
2: enp0s31f6: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc fq_codel state DOWN mode DEFAULT group default qlen 1000
    link/ether 84:ba:59:a4:1b:db brd ff:ff:ff:ff:ff:ff
3: wlp0s20f3: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP mode DORMANT group default qlen 1000
    link/ether d0:57:7e:44:5b:c4 brd ff:ff:ff:ff:ff:ff
4: virbr0: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN mode DEFAULT group default qlen 1000
    link/ether 52:54:00:5c:ad:81 brd ff:ff:ff:ff:ff:ff
5: virbr1: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN mode DEFAULT group default qlen 1000
    link/ether 52:54:00:cd:ff:53 brd ff:ff:ff:ff:ff:ff
6: br-90631bbc70c3: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN mode DEFAULT group default 
    link/ether f2:b3:1c:fb:58:50 brd ff:ff:ff:ff:ff:ff
7: docker0: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN mode DEFAULT group default 
    link/ether 22:38:f6:15:fe:e5 brd ff:ff:ff:ff:ff:ff
8: br-547508297e19: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP mode DEFAULT group default 
    link/ether ba:b5:15:80:88:67 brd ff:ff:ff:ff:ff:ff
9: br-5f29a48ddd5d: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN mode DEFAULT group default 
    link/ether 96:da:74:65:72:84 brd ff:ff:ff:ff:ff:ff
41: veth8f792f7@if2: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue master br-547508297e19 state UP mode DEFAULT group default 
    link/ether 3e:d3:38:8e:d4:5b brd ff:ff:ff:ff:ff:ff link-netnsid 0
42: veth234adee@if2: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue master br-547508297e19 state UP mode DEFAULT group default 
    link/ether a6:bf:52:76:f4:0a brd ff:ff:ff:ff:ff:ff link-netnsid 1
bvpelt@uranus:~/Develop/openhab-deploy$ 
```

In compacte weergave

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip -br link
lo               UNKNOWN        00:00:00:00:00:00 <LOOPBACK,UP,LOWER_UP> 
enp0s31f6        DOWN           84:ba:59:a4:1b:db <NO-CARRIER,BROADCAST,MULTICAST,UP> 
wlp0s20f3        UP             d0:57:7e:44:5b:c4 <BROADCAST,MULTICAST,UP,LOWER_UP> 
virbr0           DOWN           52:54:00:5c:ad:81 <NO-CARRIER,BROADCAST,MULTICAST,UP> 
virbr1           DOWN           52:54:00:cd:ff:53 <NO-CARRIER,BROADCAST,MULTICAST,UP> 
br-90631bbc70c3  DOWN           f2:b3:1c:fb:58:50 <NO-CARRIER,BROADCAST,MULTICAST,UP> 
docker0          DOWN           22:38:f6:15:fe:e5 <NO-CARRIER,BROADCAST,MULTICAST,UP> 
br-547508297e19  UP             ba:b5:15:80:88:67 <BROADCAST,MULTICAST,UP,LOWER_UP> 
br-5f29a48ddd5d  DOWN           96:da:74:65:72:84 <NO-CARRIER,BROADCAST,MULTICAST,UP> 
veth8f792f7@if2  UP             3e:d3:38:8e:d4:5b <BROADCAST,MULTICAST,UP,LOWER_UP> 
veth234adee@if2  UP             a6:bf:52:76:f4:0a <BROADCAST,MULTICAST,UP,LOWER_UP> 
bvpelt@uranus:~/Develop/openhab-deploy$ 
```

De netwerk adressen

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip addr show
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host noprefixroute 
       valid_lft forever preferred_lft forever
2: enp0s31f6: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc fq_codel state DOWN group default qlen 1000
    link/ether 84:ba:59:a4:1b:db brd ff:ff:ff:ff:ff:ff
3: wlp0s20f3: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP group default qlen 1000
    link/ether d0:57:7e:44:5b:c4 brd ff:ff:ff:ff:ff:ff
    inet 192.168.2.34/24 brd 192.168.2.255 scope global dynamic noprefixroute wlp0s20f3
       valid_lft 83715sec preferred_lft 83715sec
    inet6 2a02:a470:a11a:0:65b5:be5b:cbb8:8bb9/64 scope global temporary dynamic 
       valid_lft 86372sec preferred_lft 572sec
    inet6 2a02:a470:a11a:0:2524:9f49:def4:ea7a/64 scope global dynamic mngtmpaddr noprefixroute 
       valid_lft 86372sec preferred_lft 572sec
    inet6 fe80::8eea:a372:f8d2:bd17/64 scope link noprefixroute 
       valid_lft forever preferred_lft forever
4: virbr0: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN group default qlen 1000
    link/ether 52:54:00:5c:ad:81 brd ff:ff:ff:ff:ff:ff
    inet 192.168.122.1/24 brd 192.168.122.255 scope global virbr0
       valid_lft forever preferred_lft forever
5: virbr1: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN group default qlen 1000
    link/ether 52:54:00:cd:ff:53 brd ff:ff:ff:ff:ff:ff
    inet 192.168.39.1/24 brd 192.168.39.255 scope global virbr1
       valid_lft forever preferred_lft forever
6: br-90631bbc70c3: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN group default 
    link/ether f2:b3:1c:fb:58:50 brd ff:ff:ff:ff:ff:ff
    inet 172.18.0.1/16 brd 172.18.255.255 scope global br-90631bbc70c3
       valid_lft forever preferred_lft forever
7: docker0: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN group default 
    link/ether 22:38:f6:15:fe:e5 brd ff:ff:ff:ff:ff:ff
    inet 172.17.0.1/16 brd 172.17.255.255 scope global docker0
       valid_lft forever preferred_lft forever
8: br-547508297e19: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP group default 
    link/ether ba:b5:15:80:88:67 brd ff:ff:ff:ff:ff:ff
    inet 172.20.0.1/16 brd 172.20.255.255 scope global br-547508297e19
       valid_lft forever preferred_lft forever
    inet6 fe80::b8b5:15ff:fe80:8867/64 scope link 
       valid_lft forever preferred_lft forever
9: br-5f29a48ddd5d: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN group default 
    link/ether 96:da:74:65:72:84 brd ff:ff:ff:ff:ff:ff
    inet 172.19.0.1/16 brd 172.19.255.255 scope global br-5f29a48ddd5d
       valid_lft forever preferred_lft forever
41: veth8f792f7@if2: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue master br-547508297e19 state UP group default 
    link/ether 3e:d3:38:8e:d4:5b brd ff:ff:ff:ff:ff:ff link-netnsid 0
    inet6 fe80::3cd3:38ff:fe8e:d45b/64 scope link 
       valid_lft forever preferred_lft forever
42: veth234adee@if2: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue master br-547508297e19 state UP group default 
    link/ether a6:bf:52:76:f4:0a brd ff:ff:ff:ff:ff:ff link-netnsid 1
    inet6 fe80::a4bf:52ff:fe76:f40a/64 scope link 
       valid_lft forever preferred_lft forever
bvpelt@uranus:~/Develop/openhab-deploy$
```

Netwerkadressen verkorte weergave

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip -br addr
lo               UNKNOWN        127.0.0.1/8 ::1/128 
enp0s31f6        DOWN           
wlp0s20f3        UP             192.168.2.34/24 2a02:a470:a11a:0:65b5:be5b:cbb8:8bb9/64 2a02:a470:a11a:0:2524:9f49:def4:ea7a/64 fe80::8eea:a372:f8d2:bd17/64 
virbr0           DOWN           192.168.122.1/24 
virbr1           DOWN           192.168.39.1/24 
br-90631bbc70c3  DOWN           172.18.0.1/16 
docker0          DOWN           172.17.0.1/16 
br-547508297e19  UP             172.20.0.1/16 fe80::b8b5:15ff:fe80:8867/64 
br-5f29a48ddd5d  DOWN           172.19.0.1/16 
veth8f792f7@if2  UP             fe80::3cd3:38ff:fe8e:d45b/64 
veth234adee@if2  UP             fe80::a4bf:52ff:fe76:f40a/64 
bvpelt@uranus:~/Develop/openhab-deploy$
```

IP4 Routing tabel

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip -4 route show
default via 192.168.2.254 dev wlp0s20f3 proto dhcp src 192.168.2.34 metric 600 
172.17.0.0/16 dev docker0 proto kernel scope link src 172.17.0.1 linkdown 
172.18.0.0/16 dev br-90631bbc70c3 proto kernel scope link src 172.18.0.1 linkdown 
172.19.0.0/16 dev br-5f29a48ddd5d proto kernel scope link src 172.19.0.1 linkdown 
172.20.0.0/16 dev br-547508297e19 proto kernel scope link src 172.20.0.1 
192.168.2.0/24 dev wlp0s20f3 proto kernel scope link src 192.168.2.34 metric 600 
192.168.39.0/24 dev virbr1 proto kernel scope link src 192.168.39.1 linkdown 
192.168.122.0/24 dev virbr0 proto kernel scope link src 192.168.122.1 linkdown 
bvpelt@uranus:~/Develop/openhab-deploy$
```

IP6 Routing tabel

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip -6 route show
2a02:a470:a11a::/64 dev wlp0s20f3 proto ra metric 600 pref medium
fe80::/64 dev br-547508297e19 proto kernel metric 256 pref medium
fe80::/64 dev veth8f792f7 proto kernel metric 256 pref medium
fe80::/64 dev veth234adee proto kernel metric 256 pref medium
fe80::/64 dev wlp0s20f3 proto kernel metric 1024 pref medium
default via fe80::76a7:8eff:fecc:6c2e dev wlp0s20f3 proto ra metric 600 pref high
bvpelt@uranus:~/Develop/openhab-deploy$ 
```

Routing policies

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip rule show
0:	from all lookup local
32766:	from all lookup main
32767:	from all lookup default
bvpelt@uranus:~/Develop/openhab-deploy$ 
```

Alle IPv4-routingtabellen

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip -4 route show table all
default via 192.168.2.254 dev wlp0s20f3 proto dhcp src 192.168.2.34 metric 600 
172.17.0.0/16 dev docker0 proto kernel scope link src 172.17.0.1 linkdown 
172.18.0.0/16 dev br-90631bbc70c3 proto kernel scope link src 172.18.0.1 linkdown 
172.19.0.0/16 dev br-5f29a48ddd5d proto kernel scope link src 172.19.0.1 linkdown 
172.20.0.0/16 dev br-547508297e19 proto kernel scope link src 172.20.0.1 
192.168.2.0/24 dev wlp0s20f3 proto kernel scope link src 192.168.2.34 metric 600 
192.168.39.0/24 dev virbr1 proto kernel scope link src 192.168.39.1 linkdown 
192.168.122.0/24 dev virbr0 proto kernel scope link src 192.168.122.1 linkdown 
local 127.0.0.0/8 dev lo table local proto kernel scope host src 127.0.0.1 
local 127.0.0.1 dev lo table local proto kernel scope host src 127.0.0.1 
broadcast 127.255.255.255 dev lo table local proto kernel scope link src 127.0.0.1 
local 172.17.0.1 dev docker0 table local proto kernel scope host src 172.17.0.1 
broadcast 172.17.255.255 dev docker0 table local proto kernel scope link src 172.17.0.1 linkdown 
local 172.18.0.1 dev br-90631bbc70c3 table local proto kernel scope host src 172.18.0.1 
broadcast 172.18.255.255 dev br-90631bbc70c3 table local proto kernel scope link src 172.18.0.1 linkdown 
local 172.19.0.1 dev br-5f29a48ddd5d table local proto kernel scope host src 172.19.0.1 
broadcast 172.19.255.255 dev br-5f29a48ddd5d table local proto kernel scope link src 172.19.0.1 linkdown 
local 172.20.0.1 dev br-547508297e19 table local proto kernel scope host src 172.20.0.1 
broadcast 172.20.255.255 dev br-547508297e19 table local proto kernel scope link src 172.20.0.1 
local 192.168.2.34 dev wlp0s20f3 table local proto kernel scope host src 192.168.2.34 
broadcast 192.168.2.255 dev wlp0s20f3 table local proto kernel scope link src 192.168.2.34 
local 192.168.39.1 dev virbr1 table local proto kernel scope host src 192.168.39.1 
broadcast 192.168.39.255 dev virbr1 table local proto kernel scope link src 192.168.39.1 linkdown 
local 192.168.122.1 dev virbr0 table local proto kernel scope host src 192.168.122.1 
broadcast 192.168.122.255 dev virbr0 table local proto kernel scope link src 192.168.122.1 linkdown 
bvpelt@uranus:~/Develop/openhab-deploy$
```

Buurinformatie (ARP/NDP)

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip neigh show
192.168.2.17 dev wlp0s20f3 FAILED 
192.168.2.10 dev wlp0s20f3 lladdr 50:3d:d1:ff:7f:d3 DELAY 
192.168.2.6 dev wlp0s20f3 lladdr d8:10:68:95:b1:10 STALE 
192.168.2.15 dev wlp0s20f3 FAILED 
192.168.2.9 dev wlp0s20f3 lladdr 50:26:ef:b1:24:ae STALE 
192.168.2.5 dev wlp0s20f3 lladdr 88:57:1d:4f:82:00 STALE 
192.168.2.2 dev wlp0s20f3 lladdr 00:1d:c0:65:c5:22 REACHABLE 
192.168.2.254 dev wlp0s20f3 lladdr 74:a7:8e:cc:6c:2e REACHABLE 
192.168.2.11 dev wlp0s20f3 lladdr 42:3b:47:e1:e3:89 STALE 
192.168.2.7 dev wlp0s20f3 lladdr 00:06:78:57:a0:f6 REACHABLE 
192.168.2.12 dev wlp0s20f3 lladdr 70:ee:50:37:ff:20 STALE 
192.168.2.21 dev wlp0s20f3 FAILED 
192.168.2.1 dev wlp0s20f3 lladdr 00:02:9b:e2:90:43 STALE 
192.168.2.14 dev wlp0s20f3 lladdr 30:83:d2:de:09:b1 STALE 
192.168.2.8 dev wlp0s20f3 lladdr 10:0d:7f:50:50:6a STALE 
192.168.2.4 dev wlp0s20f3 lladdr 50:3d:d1:c4:92:82 STALE 
fe80::76a7:8eff:fecc:6c2e dev wlp0s20f3 lladdr 74:a7:8e:cc:6c:2e router REACHABLE 
bvpelt@uranus:~/Develop/openhab-deploy$ 
```

IP Version

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip -Version
ip utility, iproute2-6.1.0, libbpf 1.3.0
bvpelt@uranus:~/Develop/openhab-deploy$
```

Route informatie in JSON

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip -j route show | jq
[
  {
    "dst": "default",
    "gateway": "192.168.2.254",
    "dev": "wlp0s20f3",
    "protocol": "dhcp",
    "prefsrc": "192.168.2.34",
    "metric": 600,
    "flags": []
  },
  {
    "dst": "172.17.0.0/16",
    "dev": "docker0",
    "protocol": "kernel",
    "scope": "link",
    "prefsrc": "172.17.0.1",
    "flags": [
      "linkdown"
    ]
  },
  {
    "dst": "172.18.0.0/16",
    "dev": "br-90631bbc70c3",
    "protocol": "kernel",
    "scope": "link",
    "prefsrc": "172.18.0.1",
    "flags": [
      "linkdown"
    ]
  },
  {
    "dst": "172.19.0.0/16",
    "dev": "br-5f29a48ddd5d",
    "protocol": "kernel",
    "scope": "link",
    "prefsrc": "172.19.0.1",
    "flags": [
      "linkdown"
    ]
  },
  {
    "dst": "172.20.0.0/16",
    "dev": "br-547508297e19",
    "protocol": "kernel",
    "scope": "link",
    "prefsrc": "172.20.0.1",
    "flags": []
  },
  {
    "dst": "192.168.2.0/24",
    "dev": "wlp0s20f3",
    "protocol": "kernel",
    "scope": "link",
    "prefsrc": "192.168.2.34",
    "metric": 600,
    "flags": []
  },
  {
    "dst": "192.168.39.0/24",
    "dev": "virbr1",
    "protocol": "kernel",
    "scope": "link",
    "prefsrc": "192.168.39.1",
    "flags": [
      "linkdown"
    ]
  },
  {
    "dst": "192.168.122.0/24",
    "dev": "virbr0",
    "protocol": "kernel",
    "scope": "link",
    "prefsrc": "192.168.122.1",
    "flags": [
      "linkdown"
    ]
  }
]
bvpelt@uranus:~/Develop/openhab-deploy$ 

```

## Wijzigen routingconfiguraties
Een belangrijk onderscheid: de meeste ip-wijzigingen zijn direct actief in de kernel, maar niet automatisch persistent na een reboot.

### Een route toevoegen

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ sudo ip route add 10.20.0.0/16     via 192.168.2.253     dev wlp0s20f3
bvpelt@uranus:~/Develop/openhab-deploy$ ip route show
default via 192.168.2.254 dev wlp0s20f3 proto dhcp src 192.168.2.34 metric 600 
10.20.0.0/16 via 192.168.2.253 dev wlp0s20f3 
172.17.0.0/16 dev docker0 proto kernel scope link src 172.17.0.1 linkdown 
172.18.0.0/16 dev br-90631bbc70c3 proto kernel scope link src 172.18.0.1 linkdown 
172.19.0.0/16 dev br-5f29a48ddd5d proto kernel scope link src 172.19.0.1 linkdown 
172.20.0.0/16 dev br-547508297e19 proto kernel scope link src 172.20.0.1 
192.168.2.0/24 dev wlp0s20f3 proto kernel scope link src 192.168.2.34 metric 600 
192.168.39.0/24 dev virbr1 proto kernel scope link src 192.168.39.1 linkdown 
192.168.122.0/24 dev virbr0 proto kernel scope link src 192.168.122.1 linkdown 
bvpelt@uranus:~/Develop/openhab-deploy$ 
```

### Een route verwijderen

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ sudo ip route del 10.20.0.0/16
bvpelt@uranus:~/Develop/openhab-deploy$ ip route show
default via 192.168.2.254 dev wlp0s20f3 proto dhcp src 192.168.2.34 metric 600 
172.17.0.0/16 dev docker0 proto kernel scope link src 172.17.0.1 linkdown 
172.18.0.0/16 dev br-90631bbc70c3 proto kernel scope link src 172.18.0.1 linkdown 
172.19.0.0/16 dev br-5f29a48ddd5d proto kernel scope link src 172.19.0.1 linkdown 
172.20.0.0/16 dev br-547508297e19 proto kernel scope link src 172.20.0.1 
192.168.2.0/24 dev wlp0s20f3 proto kernel scope link src 192.168.2.34 metric 600 
192.168.39.0/24 dev virbr1 proto kernel scope link src 192.168.39.1 linkdown 
192.168.122.0/24 dev virbr0 proto kernel scope link src 192.168.122.1 linkdown 
bvpelt@uranus:~/Develop/openhab-deploy$ 
```

### Een bestaande route vervangen

```bash
sudo ip route replace default \
    via 192.168.2.253 \
    dev eth0
```

Replace is bijzonder handig in scripts: de route wordt toegevoegd als deze nog niet bestaat, of vervangen als deze al bestaat.

### Een route met metric toevoegen

```bash
sudo ip route add default \
    via 192.168.2.254 \
    dev eth0 \
    metric 100
```

Een alternative route

```bash
sudo ip route add default \
    via 192.168.2.253 \
    dev eth1 \
    metric 200
```
### Een route controleren

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip route show
default via 192.168.2.254 dev wlp0s20f3 proto dhcp src 192.168.2.34 metric 600 
172.17.0.0/16 dev docker0 proto kernel scope link src 172.17.0.1 linkdown 
172.18.0.0/16 dev br-90631bbc70c3 proto kernel scope link src 172.18.0.1 linkdown 
172.19.0.0/16 dev br-5f29a48ddd5d proto kernel scope link src 172.19.0.1 linkdown 
172.20.0.0/16 dev br-547508297e19 proto kernel scope link src 172.20.0.1 
192.168.2.0/24 dev wlp0s20f3 proto kernel scope link src 192.168.2.34 metric 600 
192.168.39.0/24 dev virbr1 proto kernel scope link src 192.168.39.1 linkdown 
192.168.122.0/24 dev virbr0 proto kernel scope link src 192.168.122.1 linkdown 
bvpelt@uranus:~/Develop/openhab-deploy$ ip route get 8.8.8.8
8.8.8.8 via 192.168.2.254 dev wlp0s20f3 src 192.168.2.34 uid 1000 
    cache 
bvpelt@uranus:~/Develop/openhab-deploy$ 
```

Met het laatste commando vraag je aan de kernel: Welke route zou jij gebruiken om dit adres te bereiken?

Daarbij kun je ook een bronadres meegeven

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip route get 8.8.8.8 from 192.168.2.34
8.8.8.8 from 192.168.2.34 via 192.168.2.254 dev wlp0s20f3 uid 1000 
    cache 
bvpelt@uranus:~/Develop/openhab-deploy$ 

bvpelt@uranus:~/Develop/openhab-deploy$ ip route get 8.8.8.8 from 172.20.0.1
8.8.8.8 from 172.20.0.1 via 192.168.2.254 dev wlp0s20f3 uid 1000 
    cache 
bvpelt@uranus:~/Develop/openhab-deploy$

# via interface
bvpelt@uranus:~/Develop/openhab-deploy$ ip route get 8.8.8.8 oif wlp0s20f3
8.8.8.8 via 192.168.2.254 dev wlp0s20f3 src 192.168.2.34 uid 1000 
    cache 
bvpelt@uranus:~/Develop/openhab-deploy$
```

Het device moet wel benaderbaar en up zijn vanaf de machine waar je die opdracht geeft.

## Hoe test je wijzigingen veilig?
Ik raad aan om niet meteen met je actieve netwerkconfiguratie te experimenteren.

Gebruik deze werkwijze:
1. Bekijk de bestaande configuratie.
2. Noteer de huidige default route.
3. Voeg één route toe.
4. Controleer met ip route show.
5. Test met ip route get.
6. Test de daadwerkelijke bereikbaarheid met ping of tracepath.
7. Verwijder de route als de test niet goed gaat.

Bijvoorbeeld:
- Huidige configuratie
   ```ip route show```
- Testroute toevoegen
   ```sudo ip route add 10.20.0.0/16 via 192.168.2.253```
- Controleren
   ```ip route show```
- Routebeslissing testen
   ```ip route get 10.20.1.10```
- Opruimen
   ```sudo ip route del 10.20.0.0/16```


**Belangrijk: wijzig niet zomaar je actieve default route via een SSH-sessie. Je kunt daarmee je eigen verbinding verbreken.**

## Belangrijk: routebeslissing versus daadwerkelijke communicatie
Er zijn drie verschillende niveaus van testen:

| Test	        | Wat controleer je?                    |
|---------------|---------------------------------------|
| ip route get	| Welke route kiest de kernel?          |
| ping	        | Is de bestemming via ICMP bereikbaar? |
| tracepath	    | Hoe verloopt het netwerkpad?          |

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip route get 8.8.8.8
8.8.8.8 via 192.168.2.254 dev wlp0s20f3 src 192.168.2.34 uid 1000 
    cache 
bvpelt@uranus:~/Develop/openhab-deploy$ ping -c 4 8.8.8.8
PING 8.8.8.8 (8.8.8.8) 56(84) bytes of data.
64 bytes from 8.8.8.8: icmp_seq=1 ttl=120 time=7.02 ms
64 bytes from 8.8.8.8: icmp_seq=2 ttl=120 time=5.79 ms
64 bytes from 8.8.8.8: icmp_seq=3 ttl=120 time=13.2 ms
64 bytes from 8.8.8.8: icmp_seq=4 ttl=120 time=5.49 ms

--- 8.8.8.8 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3004ms
rtt min/avg/max/mdev = 5.487/7.870/13.193/3.125 ms
bvpelt@uranus:~/Develop/openhab-deploy$ tracepath 8.8.8.8
 1?: [LOCALHOST]                      pmtu 1500
 1:  mijnmodem.kpn                                         2.207ms 
 1:  mijnmodem.kpn                                         1.521ms 
 2:  195-190-228-134.fixed.kpn.net                         4.388ms 
 3:  no reply
 4:  no reply
 5:  no reply
 6:  no reply
 7:  no reply
 8:  no reply
 9:  no reply
10:  no reply
11:  no reply
12:  no reply
13:  no reply
14:  no reply
15:  no reply
16:  no reply
17:  no reply
18:  no reply
19:  no reply
20:  no reply
21:  no reply
22:  no reply
23:  no reply
24:  no reply
25:  no reply
26:  no reply
27:  no reply
28:  no reply
29:  no reply
30:  no reply
     Too many hops: pmtu 1500
     Resume: pmtu 1500 
bvpelt@uranus:~/Develop/openhab-deploy$ 

```

Een geslaagde ip route get betekent dus niet automatisch dat de bestemming bereikbaar is. Het controleert de routebeslissing, niet de volledige netwerkverbinding.

## Policy-based routing
Dit wordt waarschijnlijk het interessantste onderdeel van de cursus.

Tot nu toe hebben we gesproken over gewone routing: de bestemming bepaalt welke route wordt gekozen.

Maar Linux kan veel meer.

Je kunt bijvoorbeeld bepalen:
- Verkeer afkomstig van een bepaald IP-adres gebruikt een specifieke gateway.
- Verkeer afkomstig van een VPN-interface gebruikt een aparte routingtabel.
- Verkeer met een bepaalde firewallmark gebruikt een andere route.
- Verkeer afkomstig van een bepaalde gebruikersgroep krijgt een afwijkende route.
- Verkeer naar een specifiek netwerk wordt via een VPN gestuurd, terwijl overig verkeer rechtstreeks via het LAN gaat.
Daarvoor gebruiken we ip rule en meerdere routingtabellen.

Een klein voorbeeld:

```bash
# Eigen routingtabel met nummer 100 definiëren
sudo ip route add 192.168.2.0/24 \
    dev eth0 table 100

sudo ip route add default \
    via 192.168.2.254 \
    dev eth0 table 100

# Policy toevoegen
sudo ip rule add \
    from 10.13.13.0/24 \
    table 100 priority 1000

# Controleren
ip rule show
ip route show table 100
```

Dit is een eerste kennismaking; voor een correcte VPN-configuratie moeten we ook rekening houden met retourverkeer, bestaande routes, firewallregels en eventueel NAT.

De officiële documentatie is te vinden in de Linux-manuals: [ip-rule(8)](https://www.man7.org/linux/man-pages/man8/ip-rule.8.html) en [ip-route(8)](https://www.man7.org/linux/man-pages/man8/ip-route.8.html).

Active netwerk interfaces
```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip -br link
lo               UNKNOWN        00:00:00:00:00:00 <LOOPBACK,UP,LOWER_UP> 
enp0s31f6        DOWN           84:ba:59:a4:1b:db <NO-CARRIER,BROADCAST,MULTICAST,UP> 
wlp0s20f3        UP             d0:57:7e:44:5b:c4 <BROADCAST,MULTICAST,UP,LOWER_UP> 
virbr0           DOWN           52:54:00:5c:ad:81 <NO-CARRIER,BROADCAST,MULTICAST,UP> 
virbr1           DOWN           52:54:00:cd:ff:53 <NO-CARRIER,BROADCAST,MULTICAST,UP> 
br-90631bbc70c3  DOWN           f2:b3:1c:fb:58:50 <NO-CARRIER,BROADCAST,MULTICAST,UP> 
docker0          DOWN           22:38:f6:15:fe:e5 <NO-CARRIER,BROADCAST,MULTICAST,UP> 
br-547508297e19  UP             ba:b5:15:80:88:67 <BROADCAST,MULTICAST,UP,LOWER_UP> 
br-5f29a48ddd5d  DOWN           96:da:74:65:72:84 <NO-CARRIER,BROADCAST,MULTICAST,UP> 
veth8f792f7@if2  UP             3e:d3:38:8e:d4:5b <BROADCAST,MULTICAST,UP,LOWER_UP> 
veth234adee@if2  UP             a6:bf:52:76:f4:0a <BROADCAST,MULTICAST,UP,LOWER_UP> 
bvpelt@uranus:~/Develop/openhab-deploy$ 
```

Een rechtstreeks verbonden netwerk herken je aan het ontbreken van via in de output van ```ip route show```.

Huidige netwerk configuratie

![linux-routing](./images/linux-routing-02.png)



# Module 2 – Netwerkinterfaces met ip link

Deze module gaat dieper in op de werking van ip route.

Ik wil daarbij vooral vier onderwerpen behandelen:
1. Route-attributen: via, dev, src, metric, proto, scope, table.
2. Route-selectie: hoe Linux uit meerdere mogelijke routes de juiste kiest.
3. Routes wijzigen: add, del, change, replace.
4. Meerdere routingtabellen: hoe je eigen tabellen maakt en gebruikt.

Detail informatie

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip -details route show table main
unicast default via 192.168.2.254 dev wlp0s20f3 proto dhcp scope global src 192.168.2.34 metric 600 
unicast 172.17.0.0/16 dev docker0 proto kernel scope link src 172.17.0.1 linkdown 
unicast 172.18.0.0/16 dev br-90631bbc70c3 proto kernel scope link src 172.18.0.1 linkdown 
unicast 172.19.0.0/16 dev br-5f29a48ddd5d proto kernel scope link src 172.19.0.1 linkdown 
unicast 172.20.0.0/16 dev br-547508297e19 proto kernel scope link src 172.20.0.1 
unicast 192.168.2.0/24 dev wlp0s20f3 proto kernel scope link src 192.168.2.34 metric 600 
unicast 192.168.39.0/24 dev virbr1 proto kernel scope link src 192.168.39.1 linkdown 
unicast 192.168.122.0/24 dev virbr0 proto kernel scope link src 192.168.122.1 linkdown 
bvpelt@uranus:~/Develop/openhab-deploy$ ip -details link show wlp0s20f3
3: wlp0s20f3: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP mode DORMANT group default qlen 1000
    link/ether d0:57:7e:44:5b:c4 brd ff:ff:ff:ff:ff:ff promiscuity 0  allmulti 0 minmtu 256 maxmtu 2304 addrgenmode none numtxqueues 1 numrxqueues 1 gso_max_size 65536 gso_max_segs 65535 tso_max_size 65536 tso_max_segs 65535 gro_max_size 65536 parentbus pci parentdev 0000:00:14.3 
bvpelt@uranus:~/Develop/openhab-deploy$ 

```

## Een route volledig ontleden
Neem deze regel uit jouw uitvoer:

```text
unicast default via 192.168.2.254 dev wlp0s20f3
    proto dhcp scope global src 192.168.2.34 metric 600
```

Hierin staan de volgende attributen


| Attribuut	    | Betekenis                                      |
|---------------|------------------------------------------------| 
| unicast	    | Normale route voor het versturen van pakketten |
| default	    | Bestemming 0.0.0.0/0                           | 
| via	        | Next-hop gateway                               |
| 192.168.2.254	| IP-adres van de gateway                        |
| dev	        | Uitgaande netwerkinterface                     |
| wlp0s20f3	    | Jouw Wi-Fi-interface                           |
| proto	        | Herkomst van de route                          | 
| dhcp	        | Via DHCP verkregen                             | 
| scope	        | Bereik van de route                            |
| global	    | Geen beperking tot alleen link-local bereik    |
| src	        | Voorkeursbronadres                             |
| metric	    | Voorkeur bij routekeuze                        |


Er zijn drie attributen die iextrk a wil benadrukken.

### proto
proto geeft aan waar een route vandaan komt.

Veelvoorkomende waarden:

| Waarde	| Betekenis                        |
|-----------|----------------------------------|
| kernel	| Door de kernel aangemaakt        | 
| dhcp	    | Door DHCP aangeleverd            |
| static	| Statische route                  |
| boot	    | Tijdens het opstarten aangemaakt |
| ra	    | IPv6 Router Advertisement        | 

Bijvoorbeeld:

192.168.2.0/24 dev wlp0s20f3 proto kernel


Deze route is automatisch door Linux aangemaakt toen het IP-adres op de interface werd geconfigureerd.

### scope
scope beschrijft het bereik waarin een route geldig is.

De belangrijkste waarden zijn:

| Scope	  | Betekenis                                    |
|---------|----------------------------------------------|
| host	  | Alleen lokaal op deze machine                |
| link	  | Rechtstreeks bereikbaar via een interface    |
| global  | Geen beperking tot het lokale netwerksegment |

Voorbeeld:

192.168.2.0/24 dev wlp0s20f3 proto kernel scope link


Dit betekent dat Linux denkt dat alle adressen binnen 192.168.2.0/24 rechtstreeks via deze interface bereikbaar zijn.

Daarom probeert Linux voor 192.168.2.10 bijvoorbeeld eerst het MAC-adres via ARP te achterhalen.

### metric
Je default route heeft:
metric 600


Een metric is een voorkeur voor een route.

Als er meerdere routes naar dezelfde bestemming bestaan met dezelfde prefixlengte, kan de metric bepalen welke route de voorkeur krijgt.

Bijvoorbeeld:
```text
default via 192.168.2.254 dev wlp0s20f3 metric 600
default via 192.168.2.253 dev eth0 metric 200
```

Bij verder vergelijkbare routes krijgt de tweede route de voorkeur.

Let op: een lagere metric maakt een minder specifieke route niet beter dan een route met een langere prefix.

## Wi-Fi-interface ontleden

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip -details link show wlp0s20f3
3: wlp0s20f3: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP mode DORMANT group default qlen 1000
    link/ether d0:57:7e:44:5b:c4 brd ff:ff:ff:ff:ff:ff promiscuity 0  allmulti 0 minmtu 256 maxmtu 2304 addrgenmode none numtxqueues 1 numrxqueues 1 gso_max_size 65536 gso_max_segs 65535 tso_max_size 65536 tso_max_segs 65535 gro_max_size 65536 parentbus pci parentdev 0000:00:14.3 
bvpelt@uranus:~/Develop/openhab-deploy$ 

```

De belangrijkste uitvoer is
```text
<BROADCAST,MULTICAST,UP,LOWER_UP>
mtu 1500
qdisc noqueue
state UP
mode DORMANT
```

Betekenis van de attributen

| Attribuut	    | Betekenis |
|---------------|-----------------------|
| BROADCAST	    | Ondersteunt broadcast |
| MULTICAST	    | Ondersteunt multicast |
| UP	        | Interface administratief ingeschakeld |
| LOWER_UP	    | Onderliggende verbinding is actief |
| mtu 1500	    | Maximale pakketgrootte op deze interface |
| qdisc noqueue	| Queueing discipline |
| state UP	    | Operationele status |
| mode DORMANT	| Interface wacht mogelijk op een gebeurtenis voordat zij volledig actief is |

Een interessant onderscheid:

UP en LOWER_UP zijn niet hetzelfde.
- UP: Linux heeft de interface ingeschakeld.
- LOWER_UP: de onderliggende verbinding meldt dat de link beschikbaar is.

Bij Wi-Fi kunnen de draadloze associatiestatus en de operationele status nog wat complexer zijn.

### MAC-adres

Je interface heeft: link/ether d0:57:7e:44:5b:c4

Dit is het MAC-adres van je Wi-Fi-interface.

Je kunt het ook apart opvragen:
```cat /sys/class/net/wlp0s20f3/address```

### MTU
Je interface gebruikt: mtu 1500

MTU staat voor Maximum Transmission Unit.

Dit is de maximale grootte van een netwerkpakket dat op de interface wordt verstuurd zonder fragmentatie op dat niveau.

Dit wordt straks interessant bij WireGuard.

**Een VPN voegt namelijk extra headers toe, waardoor de effectieve MTU kleiner kan moeten zijn dan 1500.**

## Routes beheren

Nu gaan we een aantal commando's oefenen.

We gebruiken een fictief testnetwerk:
```text
10.50.0.0/16
```

We gebruiken daarbij geen bestaande gateway, zodat we de internetverbinding niet beïnvloeden.

### Een route toevoegen

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ sudo ip route add 10.50.0.0/16 \
    dev wlp0s20f3 \
    scope link
```
Wat gebeurt er?

Je vertelt Linux dat het netwerk 10.50.0.0/16 rechtstreeks via Wi-Fi bereikbaar is.

Controle

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ ip route show 10.50.0.0/16
10.50.0.0/16 dev wlp0s20f3 scope link 
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 
```

### Routebeslissing testen

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ ip route get 10.50.1.10
10.50.1.10 dev wlp0s20f3 src 192.168.2.34 uid 1000 
    cache 
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 

```

Je zult zien dat Linux de route via wlp0s20f3 selecteert.

**Let op: dit betekent nog niet dat het apparaat daadwerkelijk bereikbaar is. Linux zal proberen het bestemmingsadres via ARP te vinden.**

### Een tweede route toevoegen

Nu voegen we een specifiekere route toe

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ sudo ip route add 10.50.1.0/24 \
    dev wlp0s20f3 \
    scope link \
    metric 200
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 
```

Er zijn nu twee routes

```text
10.50.0.0/16 dev wlp0s20f3
10.50.1.0/24 dev wlp0s20f3
```

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ ip route get 10.50.1.10
10.50.1.10 dev wlp0s20f3 src 192.168.2.34 uid 1000 
    cache 
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ ip route get 10.50.2.10
10.50.2.10 dev wlp0s20f3 src 192.168.2.34 uid 1000 
    cache 
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 

```

Verwacht
- 10.50.1.10 gebruikt /24.
- 10.50.2.10 gebruikt /16.

Dit demonstreert Longest Prefix Match.

### Routes verwijderen

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ sudo ip route del 10.50.1.0/24
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ sudo ip route del 10.50.0.0/16
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ ip route show
default via 192.168.2.254 dev wlp0s20f3 proto dhcp src 192.168.2.34 metric 600 
172.17.0.0/16 dev docker0 proto kernel scope link src 172.17.0.1 linkdown 
172.18.0.0/16 dev br-90631bbc70c3 proto kernel scope link src 172.18.0.1 linkdown 
172.19.0.0/16 dev br-5f29a48ddd5d proto kernel scope link src 172.19.0.1 linkdown 
172.20.0.0/16 dev br-547508297e19 proto kernel scope link src 172.20.0.1 
192.168.2.0/24 dev wlp0s20f3 proto kernel scope link src 192.168.2.34 metric 600 
192.168.39.0/24 dev virbr1 proto kernel scope link src 192.168.39.1 linkdown 
192.168.122.0/24 dev virbr0 proto kernel scope link src 192.168.122.1 linkdown 
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 
```

## Routingtabellen zijn geen interfaces

Dit onderscheid wil ik alvast introduceren.

Je hebt momenteel één belangrijke routingtabel:
main (254)


Maar je kunt meerdere routingtabellen aanmaken.

Bijvoorbeeld

| Tabel	| Doel                            |
|-------|---------------------------------|
| main	| Normaal LAN- en internetverkeer |
| 100	| Verkeer via WireGuard           |
| 200	| Verkeer van beheerders          |
| 300	| Verkeer van gebruikers          |   
 
Een interface hoeft niet aan één routingtabel gekoppeld te zijn. Verschillende tabellen kunnen dezelfde interfaces gebruiken, met verschillende routes.

Dat is de basis van policy-based routing.

# Module 3 – IP-adressen met ip addr
# Module 4 – Routingtabellen met ip route
# Module 5 – Policy-based routing (PBR) met ip rule

Nu gaan we een stap verder. Dit is een van de belangrijkste onderdelen van iproute2, vooral wanneer je met VPN's, Docker en gescheiden netwerktoegang werkt.

Het centrale concept is:

**Bij gewone routing bepaalt voornamelijk het bestemmingsadres welke route wordt gekozen. Bij Policy-Based Routing kunnen ook andere eigenschappen van een pakket bepalen welke routingtabel wordt gebruikt.**

## De architectuur: RPDB en FIB

Linux gebruikt twee mechanismen die nauw samenwerken:
- RPDB Routing Policy Database
- FIB Forwarding Information Base

![linux-routing-03](./images/linux-routing-03.png)

De RPDB bepaalt welke routingtabellen worden geraadpleegd. 

De FIB bevat de routes die daadwerkelijk gebruikt kunnen worden.

## De standaard routing policies

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ ip rule show
0:	from all lookup local
32766:	from all lookup main
32767:	from all lookup default
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 
```

De kernel werkt deze regels op volgorde van prioriteit af.

| Prioriteit	| Regel	         | Betekenis |
|---------------|----------------|-----------|
| 0	            | lookup local	 | Controleer lokale bestemmingen |
| 32766	        | lookup main	 | Raadpleeg gewone routingtabel |
| 32767	        | lookup default | Raadpleeg aanvullende standaardtabel |
| 

Een belangrijk detail: een regel die een tabel raadpleegt, beëindigt niet noodzakelijk de volledige RPDB-verwerking.

Als de geraadpleegde tabel geen bruikbare route oplevert, kan Linux doorgaan met de volgende policyregel.

Dat gaan we straks zelf testen.

## Zelf een routing policy definiëren

```text
ip rule add SELECTOR ACTION
```

De belangrijkste selectors zijn
| Selector	| Betekenis                             |
|-----------|---------------------------------------|
| from	    | Bron-IP of bronnetwerk                | 
| to	    | Bestemmings-IP of bestem mingsnetwerk | 
| iif	    | Inkomende interface                   | 
| oif	    | Uitgaande interface ( bij geschikte lokale  routes)  |
| fwmark	| Firewallmark van een  pakket          |
| uidrange	| UID-bereik van de lokale gebruiker    |
| ipproto	| IP-protocol                           |
| sport	    | Bronpoort                             |
| dport	    | Bestemmingspoort                      |

En de belangrijkste acties:

| Actie	      | Betekenis                        |
|-------------|----------------------------------|
| lookup	  | Raadpleeg een routingtabel       |
| blackhole	  | Pakket stilzwijgend laten vallen |
| unreachable | Pakket afwijzen als onbereikbaar |
| prohibit	  | Pakket afwijzen wegens beleid    |

Voorbeelden

```bash
# Verkeer van een bepaald subnet via tabel 100
sudo ip rule add from 10.13.13.0/24 table 100 priority 1000

# Verkeer naar een bepaald netwerk via tabel 200
sudo ip rule add to 192.168.50.0/24 table 200 priority 1100

# Verkeer van een bepaalde Linux-gebruiker via tabel 300
sudo ip rule add uidrange 1000-1000 table 300 priority 1200
```

## Praktijkexperiment: je eigen routing policy

We gaan een geïsoleerd experiment uitvoeren.

We gebruiken hiervoor twee speciaal gereserveerde documentatienetwerken:
- 192.0.2.0/24 als test-bronnetwerk.
- 203.0.113.0/24 als test-bestemmingsnetwerk.

Deze netwerken zijn niet bedoeld voor normaal internetverkeer en zijn niet actief.

We gebruiken routingtabel 100.

### Een naam aan tabel 100 geven

Voeg ```100 vpn_test``` toe aan /etc/iproute2/rt_tables

Dit is alleen een naamgeving voor het gemak. De kernel werkt met tabelnummer 100.

Controleer

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ ip route show table vpn_test
Error: ipv4: FIB table does not exist.
Dump terminated
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$
```

### Een route toevoegen aan tabel 100

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ sudo ip route add 203.0.113.0/24 \
    dev lo \
    scope link \
    table vpn_test
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 

```

We gebruiken lo (loopback) uitsluitend om de routekeuze zichtbaar te maken. Dit is geen echte VPN-route.

Controleer

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ ip route show table 100
203.0.113.0/24 dev lo scope link 
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ ip route show table vpn_test
203.0.113.0/24 dev lo scope link 
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 
```
### Een policy definiëren

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ sudo ip rule add \
    from 192.0.2.0/24 \
    lookup vpn_test \
    priority 1000
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 

bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ ip rule show
0:	from all lookup local
1000:	from 192.0.2.0/24 lookup vpn_test
32766:	from all lookup main
32767:	from all lookup default
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 
```
### Toevoegen tijdelijk ip adres

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ sudo ip addr add 192.0.2.10/32 dev lo
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ ip addr show dev lo
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet 192.0.2.10/32 scope global lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host noprefixroute 
       valid_lft forever preferred_lft forever
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 
```

### De routing policy testen

Nu komt het interessante gedeelte.

Vraag de kernel een routebeslissing te nemen

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ ip route get 203.0.113.10 from 192.0.2.10
203.0.113.10 from 192.0.2.10 dev lo table vpn_test uid 1000 
    cache <local> 
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 

# Geen matchende policy
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ ip route get 203.0.113.10 from 198.51.100.10
RTNETLINK answers: Network is unreachable
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 
```

### Opruimen

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ sudo ip addr del 192.0.2.10/32 dev lo
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ sudo ip rule del priority 1000
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ sudo ip route flush table vpn_test
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 

bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ ip addr show dev lo
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host noprefixroute 
       valid_lft forever preferred_lft forever
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$

bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ ip rule show
0:	from all lookup local
32766:	from all lookup main
32767:	from all lookup default
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$
```

Verwijder de naam vpn_test daarna weer uit /etc/iproute2/rt_tables.

### Wat moet je onthouden?
Er zijn vier belangrijke principes:
1. ip rule bepaalt welke routingtabel wordt geraadpleegd.
2. ip route bepaalt welke routes in die tabel beschikbaar zijn.
3. De laagste rule-prioriteit wordt als eerste verwerkt.
4. Binnen een routingtabel geldt Longest Prefix Match.

# Module 6 – Geavanceerde routing
# Module 7 – Diagnostiek en testen
# Module 8 – Persistentie en automatisering
# Module 9 – Praktijkproject