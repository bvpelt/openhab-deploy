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
Je leert hoe Linux meerdere routingtabellen kan gebruiken, hoe je verkeer op basis van kenmerken naar verschillende gateways stuurt en hoe je voorkomt dat verkeer onbedoeld via de verkeerde netwerkverbinding loopt.

We bouwen de kennis geleidelijk op richting jouw WireGuard-project, waarin je onderscheid wilt maken tussen admin- en user-verkeer.

**Leerdoelen**

Na deze module kun je:
1. Meerdere routingtabellen ontwerpen en beheren.
2. Policy-based routing toepassen met ip rule.
3. Verkeer selecteren op basis van bronadres, firewallmarkering en gebruikers-ID.
4. De volgorde en werking van routingregels analyseren.
5. Voorkomen dat verkeer via een ongewenste route ontsnapt.
6. Routingproblemen systematisch onderzoeken.

## De klassieke routing versus policy-based routing

Tot nu toe hebben we vooral gewerkt met de standaard routingtabel main.

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip -4 route show table main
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

Bij klassieke routing kijkt Linux hoofdzakelijk naar het bestemmingsadres.

Bijvoorbeeld

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip route get 8.8.8.8
8.8.8.8 via 192.168.2.254 dev wlp0s20f3 src 192.168.2.34 uid 1000 
    cache 
bvpelt@uranus:~/Develop/openhab-deploy$ 
```

Linux zoekt de best passende route en kiest de standaardgateway.

Maar stel dat we twee soorten verkeer hebben:
- Admin-verkeer: moet via een VPN-tunnel.
- User-verkeer: moet via een andere VPN-route.
- Overig verkeer: mag de normale internetverbinding gebruiken.

Dan is alleen kijken naar het bestemmingsadres onvoldoende.

We willen ook rekening houden met de **herkomst of kenmerken van het pakket**.

Dat noemen we Policy-Based Routing (PBR).

## Meerdere routingtabellen

Linux ondersteunt meerdere routingtabellen. Iedere tabel kan een eigen verzameling routes bevatten.

De standaardtabellen zijn:

| Tabel	   | Betekenis                                           |
|----------|-----------------------------------------------------|
| local	   | Lokale adressen en lokale bestemmingen              |
| main	   | Normale systeemroutes                               |
| default  | Standaard lege tabel, beschikbaar voor aanvullingen |

Daarnaast kun je zelf tabellen definiëren.

Je hebt eerder al deze tabel aangemaakt door ```100 vpn_test``` toe te voegen aan /etc/iproute2/rt_tables

Huidige inhoud:

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ cat /etc/iproute2/rt_tables
#
# reserved values
#
255	local
254	main
253	default
0	unspec
#
# local
#
#1	inr.ruhep

```

Gewijzigde inhoud

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ cat /etc/iproute2/rt_tables
#
# reserved values
#
255	local
254	main
253	default
0	unspec
#
# local
#
#1	inr.ruhep
100     vpn_test
bvpelt@uranus:~/Develop/openhab-deploy$
```

Bekijk de routes

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip route show table vpn_test
Error: ipv4: FIB table does not exist.
Dump terminated
bvpelt@uranus:~/Develop/openhab-deploy$ 
```

De tabel is nog leeg!

Voeg route toe aan tabel 100. We gebruiken lo (loopback) uitsluitend om de routekeuze zichtbaar te maken. Dit is geen echte VPN-route.

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ sudo ip route add 203.0.113.0/24 \
    dev lo \
    scope link \
    table vpn_test
bvpelt@uranus:~/Develop/openhab-deploy$ ip route show table 100
203.0.113.0/24 dev lo scope link 
bvpelt@uranus:~/Develop/openhab-deploy$ ip route show table vpn_test
203.0.113.0/24 dev lo scope link 
bvpelt@uranus:~/Develop/openhab-deploy$    
```

Belangrijk onderscheid:
- ip route bepaalt welke routes in een tabel staan.
- ip rule bepaalt wanneer een tabel wordt geraadpleegd.

Een tabel wordt dus niet automatisch gebruikt omdat hij bestaat.

## Hoe Linux bepaalt welke routingtabel wordt gebruikt

Linux doorloopt de regels in de RPDB op volgorde van prioriteit. Een lager getal betekent een hogere prioriteit.

Bijvoorbeeld:

| 0:      | from all lookup local               |
|---------|-------------------------------------|
| 1000:   | from 10.13.13.0/24 lookup vpn_admin |
| 1100:   | from 10.13.13.0/24 lookup vpn_user  |
| 32766:  | from all lookup main                |
| 32767:  | from all lookup default             |

Stel dat een pakket afkomstig is van 10.13.13.25.

Linux doet dan het volgende:
1. Regel 0: is de bestemming lokaal? Zo niet, dan gaat Linux verder.
2. Regel 1000: valt het bronadres binnen 10.13.13.0/24? Ja, dus tabel vpn_admin wordt geraadpleegd.
3. Als die tabel een bruikbare route oplevert, wordt die route gebruikt.
4. Als de tabel geen bruikbare route oplevert, kan Linux doorgaan met de volgende regel.

Dat vierde punt is belangrijk: een lookup-regel betekent niet automatisch dat verkeer geblokkeerd wordt wanneer de tabel geen route bevat.

Wanneer stopt Linux met zoeken?

Niet iedere regel is een lookup-regel. Je kunt ook regels gebruiken die het verkeer expliciet afwijzen.

| Actie	      | Betekenis                                                            |
|-------------|----------------------------------------------------------------------|
| lookup	  | Zoek een route in een tabel                                          |
| blackhole	  | Verwerp het pakket stilzwijgend                                      |
| unreachable | Verwerp het pakket met een melding dat de bestemming onbereikbaar is |
| prohibit	  | Verwerp het pakket met een administratieve blokkademelding           |

Dit verschil is belangrijk bij het beveiligen van VPN-verkeer. Daar komen we straks op terug.

## Routing op basis van firewallmarkeringen (fwmark)

Tot nu toe hebben we vooral gekeken naar bronadressen.

Voorbeeld

```text
ip rule add from 10.13.13.0/24 lookup vpn_admin
```

Maar soms wil je niet op basis van het IP-adres beslissen, maar op basis van een kenmerk dat een firewall aan een pakket heeft toegekend.

Dat kan met een firewallmarkering, oftewel fwmark.

Een markering is een getal dat Linux intern aan een pakket koppelt. Het is geen onderdeel van het IP-pakket dat over het netwerk wordt verzonden.

Bijvoorbeeld:
| Markering	| Betekenis                          |
|-----------|------------------------------------|
| 0x1	    | Admin-verkeer                      |
| 0x2	    | User-verkeer                       |
| 0x3	    | Speciaal beheer- of servicetraffic |

Je kunt vervolgens regels maken (voorbeeld):

```text
sudo ip rule add priority 1000 fwmark 0x1/0xff lookup vpn_admin
sudo ip rule add priority 1100 fwmark 0x2/0xff lookup vpn_user
```

De mask 0xff betekent dat Linux alleen de laagste acht bits van de markering vergelijkt.

Als je de regels aanmaakt en controleert, dan zie je

```text
1000: from all fwmark 0x1/0xff lookup vpn_admin
1100: from all fwmark 0x2/0xff lookup vpn_user
```

Testen kan als volgt

```text
ip route get 8.8.8.8 mark 0x1
ip route get 8.8.8.8 mark 0x2
```

De uitkomst is afhankelijk van de routes die in vpn_admin en vpn_user staan.

Op dit moment hoef je deze regels nog niet uit te voeren. We gaan eerst begrijpen hoe de markering wordt toegekend.

Een firewall zoals nftables kan bijvoorbeeld een markering instellen

```text
meta mark set 0x1
```

Daarna kan de RPDB die markering gebruiken om een routingtabel te selecteren.

In een echte configuratie moet je ook nadenken over het behouden van markeringen voor alle pakketten van een verbinding. Daarvoor worden onder andere connection marks (ct mark) gebruikt.

## Een eigen standaardroute per routingtabel

Een belangrijk voordeel van meerdere routingtabellen is dat iedere tabel een eigen standaardroute kan hebben.

Stel dat je twee VPN-tunnels hebt

![linux-routing-04](./images/linux-routing-04.png)

De bijbehorende routes zouden bijvoorbeeld zijn

```text
sudo ip route add default dev wg-admin table vpn_admin
sudo ip route add default dev wg-user table vpn_user
```

Dit zijn voorbeelden voor een systeem waarop die interfaces daadwerkelijk bestaan. Voer ze dus niet uit op je huidige machine als je deze interfaces niet hebt.

Het resultaat:
- Admin-verkeer dat bij vpn_admin terechtkomt, gaat via wg-admin.
- User-verkeer dat bij vpn_user terechtkomt, gaat via wg-user.
- Verkeer dat niet door een eerdere policy rule wordt opgevangen, kan via tabel main worden afgehandeld.

## Een VPN-lek voorkomen

Hier zit een belangrijk beveiligingsrisico.

Stel dat je deze regel hebt

```text
ip rule add priority 1000 from 10.13.13.0/24 lookup vpn_admin
```
En in vpn_admin staat

```text
default dev wg-admin
```

Wat gebeurt er als de VPN-interface wegvalt en de route verdwijnt?

Dan kan de lookup mislukken. Linux gaat verder met de volgende regel, bijvoorbeeld

```text
32766: from all lookup main
```

En tabel main bevat mogelijk

```text
default via 192.168.2.254 dev wlp0s20f3
```

Het verkeer kan dan buiten de VPN om via je normale internetverbinding worden verstuurd.

**Oplossing: een expliciete blokkaderegel**

Je kunt na de VPN-lookup een regel plaatsen die het verkeer blokkeert als de VPN-route niet beschikbaar is:

```text
sudo ip rule add priority 1000 from 10.13.13.0/24 lookup vpn_admin
sudo ip rule add priority 1001 from 10.13.13.0/24 prohibit
```

De logica is:
1. Linux probeert eerst vpn_admin.
2. Is daar een bruikbare route, dan wordt die gebruikt.
3. Is er geen bruikbare route, dan volgt de prohibit-regel.
4. Linux komt dus niet meer bij de standaardroute van main.

Dit principe noemen we een fail-closed-configuratie: bij een probleem wordt verkeer geblokkeerd in plaats van ongemerkt via een andere verbinding verstuurd.

In een echte WireGuard-configuratie moet je daarnaast rekening houden met DNS, IPv6, firewallregels en eventueel verkeer dat al in bestaande verbindingen zit.

## Andere selectors van ip rule

Naast from en fwmark kun je meer eigenschappen gebruiken om verkeer te selecteren.

| Selector	| Betekenis                                            | Voorbeeld          |
| from	    | Bronadres	                                           | from 10.13.13.0/24 |
| to	    | Bestemmingsadres	                                   | to 192.168.2.0/24  |
| iif	    | Inkomende interface	                               | iif wg0            |
| oif	    | Uitgaande interface voor lokaal gegenereerd verkeer  | oif wlp0s20f3      |
| fwmark	| Firewallmarkering                                    | fwmark 0x1         |
| uidrange	| Linux-gebruikers-ID	                               | uidrange 1000-1000 |
| ipproto	| IP-protocol	                                       | ipproto tcp        |
| dport	    | TCP/UDP-bestemmingspoort                             | dport 443          |

Voorbeelden

```text
# Verkeer naar een bepaald netwerk
ip rule add priority 1200 to 192.168.2.0/24 lookup main

# Verkeer dat binnenkomt via WireGuard
ip rule add priority 1300 iif wg0 lookup vpn_admin

# Verkeer van een bepaalde Linux-gebruiker
ip rule add priority 1400 uidrange 1000-1000 lookup vpn_user
```

Let op: iif en oif zijn niet hetzelfde. iif kijkt naar de interface waarop een pakket binnenkomt; oif kan bij lokaal gegenereerd verkeer worden gebruikt om te selecteren op de gebonden uitgaande interface.

## Praktijkopdracht: analyseer je huidige routingconfiguratie

We gaan nog niets wijzigen. Eerst bekijken we hoe je huidige systeem ervoor staat.

Voer op je huidige machine deze opdrachten uit

```bash
# Alle IPv4-routingregels
bvpelt@uranus:~/Develop/openhab-deploy$ ip -4 rule show
0:	from all lookup local
32766:	from all lookup main
32767:	from all lookup default

# Alle IPv4-routingtabellen
bvpelt@uranus:~/Develop/openhab-deploy$ ip -4 route show table all
203.0.113.0/24 dev lo table vpn_test scope link 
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

# De route naar internet
bvpelt@uranus:~/Develop/openhab-deploy$ ip -4 route get 8.8.8.8
8.8.8.8 via 192.168.2.254 dev wlp0s20f3 src 192.168.2.34 uid 1000 
    cache 

# Een gesimuleerde lookup met een firewallmarkering    
bvpelt@uranus:~/Develop/openhab-deploy$ ip -4 route get 8.8.8.8 mark 0x1
8.8.8.8 via 192.168.2.254 dev wlp0s20f3 src 192.168.2.34 mark 1 uid 1000 
    cache 

# Een gesimuleerde lookup met een andere markering    
bvpelt@uranus:~/Develop/openhab-deploy$ ip -4 route get 8.8.8.8 mark 0x2
8.8.8.8 via 192.168.2.254 dev wlp0s20f3 src 192.168.2.34 mark 2 uid 1000 
    cache 
bvpelt@uranus:~/Develop/openhab-deploy$ 
```

Omdat we nog geen fwmark-regels hebben toegevoegd, zullen de laatste twee opdrachten waarschijnlijk dezelfde route opleveren als de gewone lookup.

## Analyse van jouw routingconfiguratie

Controleer of de testtabellen vrij zijn

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ cat /etc/iproute2/rt_tables
#
# reserved values
#
255	local
254	main
253	default
0	unspec
#
# local
#
#1	inr.ruhep
100     vpn_test
bvpelt@uranus:~/Develop/openhab-deploy$ ip route show table 101
Error: ipv4: FIB table does not exist.
Dump terminated
bvpelt@uranus:~/Develop/openhab-deploy$ ip route show table 102
Error: ipv4: FIB table does not exist.
Dump terminated
bvpelt@uranus:~/Develop/openhab-deploy$ 
```

Maak twee routingtabellen met test-routes. We gebruiken hier bewust numerieke tabel-ID's. Je hoeft hiervoor /etc/iproute2/rt_tables niet aan te passen.

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ sudo ip route add 198.51.100.0/24 dev lo scope link table 101
bvpelt@uranus:~/Develop/openhab-deploy$ sudo ip route add 203.0.113.0/24 dev lo scope link table 102
bvpelt@uranus:~/Develop/openhab-deploy$ 

# Controle
bvpelt@uranus:~/Develop/openhab-deploy$ ip route show table 101
198.51.100.0/24 dev lo scope link 
bvpelt@uranus:~/Develop/openhab-deploy$ ip route show table 102
203.0.113.0/24 dev lo scope link 
bvpelt@uranus:~/Develop/openhab-deploy$ 

```

Maak de policy rules
```bash
bvpelt@uranus:~/Develop/openhab-deploy$ sudo ip rule add priority 1000 fwmark 0x1/0xff lookup 101
bvpelt@uranus:~/Develop/openhab-deploy$ sudo ip rule add priority 1001 fwmark 0x2/0xff lookup 102
bvpelt@uranus:~/Develop/openhab-deploy$ 

# Controle
bvpelt@uranus:~/Develop/openhab-deploy$ ip -4 rule show
0:	from all lookup local
1000:	from all fwmark 0x1/0xff lookup 101
1001:	from all fwmark 0x2/0xff lookup 102
32766:	from all lookup main
32767:	from all lookup default
bvpelt@uranus:~/Develop/openhab-deploy$
```

Test de routekeuze

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ ip -4 route get 198.51.100.10 mark 0x1
198.51.100.10 dev lo table 101 src 192.168.2.34 mark 1 uid 1000 
    cache <local> 
bvpelt@uranus:~/Develop/openhab-deploy$
bvpelt@uranus:~/Develop/openhab-deploy$ ip -4 route get 203.0.113.10 mark 0x2
203.0.113.10 dev lo table 102 src 192.168.2.34 mark 2 uid 1000 
    cache <local> 
bvpelt@uranus:~/Develop/openhab-deploy$ 

# Geen markering - table main
bvpelt@uranus:~/Develop/openhab-deploy$ ip -4 route get 198.51.100.10
198.51.100.10 via 192.168.2.254 dev wlp0s20f3 src 192.168.2.34 uid 1000 
    cache 
bvpelt@uranus:~/Develop/openhab-deploy$

# Verkeerde markering - geen explicite route dus default
bvpelt@uranus:~/Develop/openhab-deploy$ ip -4 route get 198.51.100.10 mark 0x2
198.51.100.10 via 192.168.2.254 dev wlp0s20f3 src 192.168.2.34 mark 2 uid 1000 
    cache 
bvpelt@uranus:~/Develop/openhab-deploy$ 
```

Opruimen

```bash
vpelt@uranus:~/Develop/openhab-deploy$ sudo ip rule del priority 1000
bvpelt@uranus:~/Develop/openhab-deploy$ sudo ip rule del priority 1001
bvpelt@uranus:~/Develop/openhab-deploy$ sudo ip route flush table 101
bvpelt@uranus:~/Develop/openhab-deploy$ sudo ip route flush table 102
bvpelt@uranus:~/Develop/openhab-deploy$ 
```
# Module 7 – nftables, firewallmarkeringen en WireGuard

In deze module verbinden we drie onderdelen van Linux-netwerkbeheer:
1. nftables – herkent en markeert netwerkverkeer.
2. ip rule – bepaalt op basis van die markering welke routingtabel gebruikt wordt.
3. ip route – bepaalt via welke interface of gateway het verkeer wordt verstuurd.

Dit vormt de basis voor een gescheiden netwerktoegang voor jouw WireGuard-admin- en user-clients.

We bouwen het stapsgewijs op. Eerst leer je hoe nftables werkt, daarna maken we de koppeling met policy-based routing.

## De architectuur

In jouw WireGuard-project gebruiken we als uitgangspunt:
- WireGuard-interface: wg0
- VPN-netwerk: 10.13.13.0/24
- Admin- en user-verkeer worden afzonderlijk behandeld.
- Het interne LAN: 192.168.2.0/24

Een belangrijk onderscheid: WireGuard zelf kent peers, publieke sleutels en toegestane IP-adressen (AllowedIPs). Het kent niet automatisch de rollen admin en user. Die rollen moeten we zelf vertalen naar IP-adressen, firewallregels en routingbeleid.

Een mogelijke architectuur:

![linux-routing-05](./images/linux-routing-05.png)

## Nftables
nftables is het moderne Linux-framework voor packet filtering, NAT en classificatie van netwerkverkeer.

Je kunt ermee:
- Verkeer toestaan of blokkeren.
- Verkeer herkennen aan bron- en bestemmingsadres.
- Verkeer herkennen aan TCP/UDP-poorten.
- Pakketten markeren.
- NAT toepassen.
- Verbindingen volgen met connection tracking.

Controleer of nftables aanwezig is:

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ nft --version
nftables v1.0.9 (Old Doc Yak #3)
bvpelt@uranus:~/Develop/openhab-deploy$ 
```

Controleer active ruleset

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ sudo nft list ruleset
[sudo] password for bvpelt: 
# Warning: table ip filter is managed by iptables-nft, do not touch!
table ip filter {
	chain LIBVIRT_INP {
		iifname "virbr1" udp dport 53 counter packets 0 bytes 0 accept
		iifname "virbr1" tcp dport 53 counter packets 0 bytes 0 accept
		iifname "virbr1" udp dport 67 counter packets 0 bytes 0 accept
		iifname "virbr1" tcp dport 67 counter packets 0 bytes 0 accept
		iifname "virbr0" udp dport 53 counter packets 0 bytes 0 accept
		iifname "virbr0" tcp dport 53 counter packets 0 bytes 0 accept
		iifname "virbr0" udp dport 67 counter packets 0 bytes 0 accept
		iifname "virbr0" tcp dport 67 counter packets 0 bytes 0 accept
	}

	chain INPUT {
		type filter hook input priority filter; policy accept;
		counter packets 67108 bytes 45268599 jump LIBVIRT_INP
	}

	chain LIBVIRT_OUT {
		oifname "virbr1" udp dport 53 counter packets 0 bytes 0 accept
		oifname "virbr1" tcp dport 53 counter packets 0 bytes 0 accept
		oifname "virbr1" udp dport 68 counter packets 0 bytes 0 accept
		oifname "virbr1" tcp dport 68 counter packets 0 bytes 0 accept
		oifname "virbr0" udp dport 53 counter packets 0 bytes 0 accept
		oifname "virbr0" tcp dport 53 counter packets 0 bytes 0 accept
		oifname "virbr0" udp dport 68 counter packets 0 bytes 0 accept
		oifname "virbr0" tcp dport 68 counter packets 0 bytes 0 accept
	}

	chain OUTPUT {
		type filter hook output priority filter; policy accept;
		counter packets 67890 bytes 23727903 jump LIBVIRT_OUT
	}

	chain LIBVIRT_FWO {
		iifname "virbr1" counter packets 0 bytes 0 reject
		ip saddr 192.168.122.0/24 iifname "virbr0" counter packets 0 bytes 0 accept
		iifname "virbr0" counter packets 0 bytes 0 reject
	}

	chain FORWARD {
		type filter hook forward priority filter; policy accept;
		counter packets 0 bytes 0 jump DOCKER-USER
		counter packets 0 bytes 0 jump DOCKER-FORWARD
		counter packets 0 bytes 0 jump LIBVIRT_FWX
		counter packets 0 bytes 0 jump LIBVIRT_FWI
		counter packets 0 bytes 0 jump LIBVIRT_FWO
	}

	chain LIBVIRT_FWI {
		oifname "virbr1" counter packets 0 bytes 0 reject
		ip daddr 192.168.122.0/24 oifname "virbr0" ct state related,established counter packets 0 bytes 0 accept
		oifname "virbr0" counter packets 0 bytes 0 reject
	}

	chain LIBVIRT_FWX {
		iifname "virbr1" oifname "virbr1" counter packets 0 bytes 0 accept
		iifname "virbr0" oifname "virbr0" counter packets 0 bytes 0 accept
	}

	chain DOCKER {
		ip daddr 172.20.0.3 iifname != "br-547508297e19" oifname "br-547508297e19" udp dport 51820 counter packets 0 bytes 0 accept
		ip daddr 172.20.0.2 iifname != "br-547508297e19" oifname "br-547508297e19" udp dport 51820 counter packets 0 bytes 0 accept
		iifname != "br-547508297e19" oifname "br-547508297e19" counter packets 0 bytes 0 drop
		iifname != "br-5f29a48ddd5d" oifname "br-5f29a48ddd5d" counter packets 0 bytes 0 drop
		iifname != "br-90631bbc70c3" oifname "br-90631bbc70c3" counter packets 0 bytes 0 drop
		iifname != "docker0" oifname "docker0" counter packets 0 bytes 0 drop
	}

	chain DOCKER-FORWARD {
		counter packets 0 bytes 0 jump DOCKER-CT
		counter packets 0 bytes 0 jump DOCKER-INTERNAL
		counter packets 0 bytes 0 jump DOCKER-BRIDGE
		iifname "br-547508297e19" counter packets 0 bytes 0 accept
		iifname "br-5f29a48ddd5d" counter packets 0 bytes 0 accept
		iifname "br-90631bbc70c3" counter packets 0 bytes 0 accept
		iifname "docker0" counter packets 0 bytes 0 accept
	}

	chain DOCKER-BRIDGE {
		oifname "br-547508297e19" counter packets 0 bytes 0 jump DOCKER
		oifname "br-5f29a48ddd5d" counter packets 0 bytes 0 jump DOCKER
		oifname "br-90631bbc70c3" counter packets 0 bytes 0 jump DOCKER
		oifname "docker0" counter packets 0 bytes 0 jump DOCKER
	}

	chain DOCKER-CT {
		oifname "br-547508297e19" ct state related,established counter packets 0 bytes 0 accept
		oifname "br-5f29a48ddd5d" ct state related,established counter packets 0 bytes 0 accept
		oifname "br-90631bbc70c3" ct state related,established counter packets 0 bytes 0 accept
		oifname "docker0" ct state related,established counter packets 0 bytes 0 accept
	}

	chain DOCKER-INTERNAL {
	}

	chain DOCKER-USER {
	}
}
# Warning: table ip nat is managed by iptables-nft, do not touch!
table ip nat {
	chain LIBVIRT_PRT {
		ip saddr 192.168.122.0/24 ip daddr 224.0.0.0/24 counter packets 10 bytes 752 return
		ip saddr 192.168.122.0/24 ip daddr 255.255.255.255 counter packets 0 bytes 0 return
		ip saddr 192.168.122.0/24 ip daddr != 192.168.122.0/24 ip protocol tcp counter packets 0 bytes 0 masquerade to :1024-65535
		ip saddr 192.168.122.0/24 ip daddr != 192.168.122.0/24 ip protocol udp counter packets 1 bytes 635 masquerade to :1024-65535
		ip saddr 192.168.122.0/24 ip daddr != 192.168.122.0/24 counter packets 0 bytes 0 masquerade
	}

	chain POSTROUTING {
		type nat hook postrouting priority srcnat; policy accept;
		ip saddr 172.17.0.0/16 oifname != "docker0" counter packets 0 bytes 0 masquerade
		ip saddr 172.18.0.0/16 oifname != "br-90631bbc70c3" counter packets 0 bytes 0 masquerade
		ip saddr 172.19.0.0/16 oifname != "br-5f29a48ddd5d" counter packets 0 bytes 0 masquerade
		ip saddr 172.20.0.0/16 oifname != "br-547508297e19" counter packets 0 bytes 0 masquerade
		counter packets 11927 bytes 841808 jump LIBVIRT_PRT
	}

	chain DOCKER {
		iifname != "br-547508297e19" udp dport 51820 counter packets 0 bytes 0 dnat to 172.20.0.2:51820
		iifname != "br-547508297e19" udp dport 51821 counter packets 0 bytes 0 dnat to 172.20.0.3:51820
	}

	chain PREROUTING {
		type nat hook prerouting priority dstnat; policy accept;
		fib daddr type local counter packets 434 bytes 185840 jump DOCKER
	}

	chain OUTPUT {
		type nat hook output priority dstnat; policy accept;
		ip daddr != 127.0.0.0/8 fib daddr type local counter packets 1 bytes 413 jump DOCKER
	}
}
# Warning: table ip mangle is managed by iptables-nft, do not touch!
table ip mangle {
	chain LIBVIRT_PRT {
		oifname "virbr1" udp dport 68 counter packets 0 bytes 0 xt target "CHECKSUM"
		oifname "virbr0" udp dport 68 counter packets 0 bytes 0 xt target "CHECKSUM"
	}

	chain POSTROUTING {
		type filter hook postrouting priority mangle; policy accept;
		counter packets 69146 bytes 23903330 jump LIBVIRT_PRT
	}
}
table ip6 filter {
	chain LIBVIRT_INP {
	}

	chain INPUT {
		type filter hook input priority filter; policy accept;
		counter packets 142612 bytes 375536716 jump LIBVIRT_INP
	}

	chain LIBVIRT_OUT {
	}

	chain OUTPUT {
		type filter hook output priority filter; policy accept;
		counter packets 97177 bytes 34878493 jump LIBVIRT_OUT
	}

	chain LIBVIRT_FWO {
	}

	chain FORWARD {
		type filter hook forward priority filter; policy accept;
		counter packets 0 bytes 0 jump DOCKER-USER
		counter packets 0 bytes 0 jump DOCKER-FORWARD
		counter packets 0 bytes 0 jump LIBVIRT_FWX
		counter packets 0 bytes 0 jump LIBVIRT_FWI
		counter packets 0 bytes 0 jump LIBVIRT_FWO
	}

	chain LIBVIRT_FWI {
	}

	chain LIBVIRT_FWX {
	}

	chain DOCKER {
	}

	chain DOCKER-FORWARD {
		counter packets 0 bytes 0 jump DOCKER-CT
		counter packets 0 bytes 0 jump DOCKER-INTERNAL
		counter packets 0 bytes 0 jump DOCKER-BRIDGE
	}

	chain DOCKER-BRIDGE {
	}

	chain DOCKER-CT {
	}

	chain DOCKER-INTERNAL {
	}

	chain DOCKER-USER {
	}
}
# Warning: table ip6 nat is managed by iptables-nft, do not touch!
table ip6 nat {
	chain LIBVIRT_PRT {
	}

	chain POSTROUTING {
		type nat hook postrouting priority srcnat; policy accept;
		counter packets 0 bytes 0 jump LIBVIRT_PRT
	}

	chain DOCKER {
	}

	chain PREROUTING {
		type nat hook prerouting priority dstnat; policy accept;
		fib daddr type local counter packets 0 bytes 0 jump DOCKER
	}

	chain OUTPUT {
		type nat hook output priority dstnat; policy accept;
		ip6 daddr != ::1 fib daddr type local counter packets 0 bytes 0 jump DOCKER
	}
}
table ip6 mangle {
	chain LIBVIRT_PRT {
	}

	chain POSTROUTING {
		type filter hook postrouting priority mangle; policy accept;
		counter packets 97613 bytes 34946333 jump LIBVIRT_PRT
	}
}
table ip raw {
	chain PREROUTING {
		type filter hook prerouting priority raw; policy accept;
		ip daddr 172.20.0.2 iifname != "br-547508297e19" counter packets 0 bytes 0 drop
		ip daddr 172.20.0.3 iifname != "br-547508297e19" counter packets 0 bytes 0 drop
	}
}
bvpelt@uranus:~/Develop/openhab-deploy$ 

```

Controleer ook of de kernelmodule en service beschikbaar zijn

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ systemctl status nftables
○ nftables.service - nftables
     Loaded: loaded (/usr/lib/systemd/system/nftables.service; disabled; preset: enabled)
     Active: inactive (dead)
       Docs: man:nft(8)
             http://wiki.nftables.org
bvpelt@uranus:~/Develop/openhab-deploy$ 
```

De service hoeft niet actief te zijn om handmatig regels met nft toe te voegen. Het is wel belangrijk om te weten hoe jouw huidige firewall wordt beheerd. We willen geen bestaande Docker-, WireGuard- of andere firewallregels overschrijven.

## De opbouw van nftables

Een nftables-configuratie bestaat uit verschillende niveaus

| Onderdeel	  | Functie                                         |
|-------------|-------------------------------------------------|
| Table       | Groepeert regels                                |
| Chain       | Bevat regels voor een bepaalde verwerkingsfase  | 
| Rule        | Beschrijft een match en een actie               |
| Set	      | Bevat verzamelingen adressen of andere waarden  |

Een eenvoudige voorbeeldstructuur

```text
table inet vpn_policy {
    chain prerouting {
        type filter hook prerouting priority mangle;
        policy accept;

        # Hier komen de markeerregels
    }
}
```

De betekenis:
- inet: geldt voor IPv4 én IPv6.
- vpn_policy: naam van onze tabel.
- prerouting: chain die pakketten behandelt voordat de routebeslissing plaatsvindt.
- hook prerouting: koppelt de chain aan de Linux-netwerkverwerking.
- priority mangle: bepaalt de verwerkingsvolgorde ten opzichte van andere netfilter-hooks.
- policy accept: laat pakketten standaard door deze chain gaan.

Voor policy routing is prerouting belangrijk omdat we de markering moeten zetten voordat Linux de route bepaalt voor pakketten die via een interface binnenkomen.

Ook lokaal gegenereerd verkeer kan markeringen nodig hebben. Daarvoor gebruiken we later een output-chain.

We gaan dit nu toepassen op jouw bestaande WireGuard-ontwerp. Daarbij is één belangrijk punt: jouw ontwerp gebruikt twee afzonderlijke WireGuard-servers in Docker, niet één enkele wg0 met twee soorten clients.

Uit de eerdere configuratiegegevens volgt dit ontwerp

| Onderdeel             | ADMIN	         | USER                  |
|-----------------------|----------------|-----------------------|
| WireGuard-netwerk     | 10.13.13.0/24  | 10.13.14.0/24         |
| WireGuard-serveradres | 10.13.13.1     | 10.13.14.1            |
| Docker-IP             | 172.20.0.3     | 172.20.0.2            |
| UDP-poort             | 51820          | 51821                 |
| Toegang               | Volledig LAN   | Alleen Home Assistant |

De Docker-host uranus heeft LAN-adres 192.168.2.34; het LAN is 192.168.2.0/24.

De toegangsbeperking voor USER is dus heel specifiek: alleen Home Assistant op 192.168.2.34:8123, geen SSH en geen Samba.

Dat betekent dat we de markeringen niet zomaar op basis van één WireGuard-interface kunnen instellen. We moeten rekening houden met de twee afzonderlijke Docker-containers en met de plek waar het verkeer op de host binnenkomt.

## Waar moeten we de markering plaatsen

Bij jouw Docker-opzet zijn er twee mogelijke plaatsen:
1. **Binnen de WireGuard-container**: daar is het oorspronkelijke VPN-clientadres bekend, bijvoorbeeld 10.13.13.2.
2. **Op de Docker-host**: daar komt het verkeer vanuit de container via de Docker-bridge binnen.

Dit onderscheid is belangrijk vanwege NAT.

De WireGuard-container kan het oorspronkelijke clientadres vervangen door zijn eigen Docker-IP-adres. In dat geval ziet de host niet meer 10.13.13.2, maar bijvoorbeeld 172.20.0.3.

Daarom gaan we eerst vaststellen wat de host werkelijk ziet.

![linux-routing-06](./images/linux-routing-06.png)

Controle docker interfaces

```bash
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker compose ps -q | xargs -r docker inspect \
  --format '{{.Name}} | {{range $k, $v := .NetworkSettings.Networks}}{{$k}}={{$v.IPAddress}} {{end}}'
/wireguard-admin | wireguard_default=172.20.0.2 
/wireguard-user | wireguard_default=172.20.0.3 
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 

bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ NET=$(docker inspect -f '{{range $k,$v := .NetworkSettings.Networks}}{{$k}}{{end}}' wireguard-admin)
docker network inspect "$NET" --format '{{.Name}} ({{range .IPAM.Config}}{{.Subnet}}{{end}}){{range $id,$c := .Containers}} - {{.Name}}: {{.IPv4Address}}{{end}}'
wireguard_default (172.20.0.0/16) - wireguard-admin: 172.20.0.2/16 - wireguard-user: 172.20.0.3/16
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 

bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ for c in wireguard-admin wireguard-user; do
  echo "=== $c ==="
  docker exec "$c" ip -br -4 addr show
done
=== wireguard-admin ===
lo               UNKNOWN        127.0.0.1/8 
eth0@if10        UP             172.20.0.2/16 
wg0              UNKNOWN        10.13.13.1/32 
=== wireguard-user ===
lo               UNKNOWN        127.0.0.1/8 
eth0@if11        UP             172.20.0.3/16 
wg0              UNKNOWN        10.13.14.1/32 
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 
```

## nftables: verkeer herkennen en markeren

Stel dat de host het ADMIN-verkeer ziet als afkomstig van 172.20.0.2 en USER-verkeer als afkomstig van 172.20.0.3.

Dan kunnen we op de host markeringen toekennen:

```text
table inet vpn_policy {
    chain prerouting {
        type filter hook prerouting priority mangle;
        policy accept;

        ip saddr 172.20.0.2 meta mark set 0x1
        ip saddr 172.20.0.3 meta mark set 0x2
    }
}
```

# Module 7 – Diagnostiek en testen
# Module 8 – Persistentie en automatisering
# Module 9 – Praktijkproject