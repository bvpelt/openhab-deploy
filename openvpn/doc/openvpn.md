# Openvpn

## Routering regels

### Openvpn-admin
```sh
bvpelt@uranus:~/Develop/openhab-deploy/openvpn$ docker compose exec openvpn-admin sh
/ # iptables -L -v -n --line-numbers        # filterregels (INPUT, FORWARD, OUTPUT)
Chain INPUT (policy ACCEPT 1079 packets, 147K bytes)
num   pkts bytes target     prot opt in     out     source               destination         
1        3   252 ACCEPT     icmp --  tun0   *       0.0.0.0/0            0.0.0.0/0           
2       18  1083 DROP       all  --  tun0   *       0.0.0.0/0            0.0.0.0/0           

Chain FORWARD (policy DROP 758 packets, 63672 bytes)
num   pkts bytes target     prot opt in     out     source               destination         
1      236  145K ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
2        5   300 ACCEPT     all  --  tun0   eth0    10.13.13.0/24        192.168.2.0/24      

Chain OUTPUT (policy ACCEPT 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination         
/ # iptables -t nat -L -v -n --line-numbers # NAT (MASQUERADE)
Chain PREROUTING (policy ACCEPT 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination         

Chain INPUT (policy ACCEPT 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination         

Chain OUTPUT (policy ACCEPT 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination         
1        0     0 DOCKER_OUTPUT  all  --  *      *       0.0.0.0/0            127.0.0.11          

Chain POSTROUTING (policy ACCEPT 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination         
1        5   300 MASQUERADE  all  --  *      eth0    10.13.13.0/24        0.0.0.0/0           

Chain DOCKER_OUTPUT (1 references)
num   pkts bytes target     prot opt in     out     source               destination         
1        0     0 DNAT       tcp  --  *      *       0.0.0.0/0            127.0.0.11           tcp dpt:53 to:127.0.0.11:33129
2        0     0 DNAT       udp  --  *      *       0.0.0.0/0            127.0.0.11           udp dpt:53 to:127.0.0.11:58458

Chain DOCKER_POSTROUTING (0 references)
num   pkts bytes target     prot opt in     out     source               destination         
1        0     0 SNAT       tcp  --  *      *       127.0.0.11           0.0.0.0/0            tcp spt:33129 to::53
2        0     0 SNAT       udp  --  *      *       127.0.0.11           0.0.0.0/0            udp spt:58458 to::53
/ # iptables -S                             # regels in opdrachtvorm
-P INPUT ACCEPT
-P FORWARD DROP
-P OUTPUT ACCEPT
-A INPUT -i tun0 -p icmp -j ACCEPT
-A INPUT -i tun0 -j DROP
-A FORWARD -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A FORWARD -s 10.13.13.0/24 -d 192.168.2.0/24 -i tun0 -o eth0 -j ACCEPT
/ # iptables -t nat -S
-P PREROUTING ACCEPT
-P INPUT ACCEPT
-P OUTPUT ACCEPT
-P POSTROUTING ACCEPT
-N DOCKER_OUTPUT
-N DOCKER_POSTROUTING
-A OUTPUT -d 127.0.0.11/32 -j DOCKER_OUTPUT
-A POSTROUTING -s 10.13.13.0/24 -o eth0 -j MASQUERADE
-A DOCKER_OUTPUT -d 127.0.0.11/32 -p tcp -m tcp --dport 53 -j DNAT --to-destination 127.0.0.11:33129
-A DOCKER_OUTPUT -d 127.0.0.11/32 -p udp -m udp --dport 53 -j DNAT --to-destination 127.0.0.11:58458
-A DOCKER_POSTROUTING -s 127.0.0.11/32 -p tcp -m tcp --sport 33129 -j SNAT --to-source :53
-A DOCKER_POSTROUTING -s 127.0.0.11/32 -p udp -m udp --sport 58458 -j SNAT --to-source :53
/ # ip addr                                 # interfaces (eth0, tun0)
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host proto kernel_lo 
       valid_lft forever preferred_lft forever
2: eth0@if49: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP group default 
    link/ether ca:b4:15:41:fd:bb brd ff:ff:ff:ff:ff:ff link-netnsid 0
    inet 172.30.0.2/24 brd 172.30.0.255 scope global eth0
       valid_lft forever preferred_lft forever
3: tun0: <POINTOPOINT,MULTICAST,NOARP,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UNKNOWN group default qlen 500
    link/none 
    inet 10.13.13.1/24 brd 10.13.13.255 scope global tun0
       valid_lft forever preferred_lft forever
    inet6 fe80::e9:ba92:386d:e95d/64 scope link stable-privacy proto kernel_ll 
       valid_lft forever preferred_lft forever
/ # ip route                                # routeringstabel
default via 172.30.0.1 dev eth0 
10.13.13.0/24 dev tun0 proto kernel scope link src 10.13.13.1 
172.30.0.0/24 dev eth0 proto kernel scope link src 172.30.0.2 
/ # ip rule                                 # policy routing
0:	from all lookup local
32766:	from all lookup main
32767:	from all lookup default
/ # cat /proc/sys/net/ipv4/ip_forward       # hoort 1 te zijn
1
/ # grep -E 'push|client-to-client' /run/server.conf   # wat naar clients gaat
push "route 192.168.2.0 255.255.255.0"
client-to-client
/ # 

```

```sh
# watch -n 1 'iptables -L FORWARD -v -n; iptables -t nat -L POSTROUTING -v -n'
Every 1.0s: iptables -L FORWARD -v -n; iptables -t nat -L POSTROUTING -v -n                                                                                         2026-12-23 12:05:43

Chain FORWARD (policy DROP 758 packets, 63672 bytes)
 pkts bytes target     prot opt in     out     source               destination         
  236  145K ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
    5   300 ACCEPT     all  --  tun0   eth0    10.13.13.0/24        192.168.2.0/24      
Chain POSTROUTING (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         
    5   300 MASQUERADE  all  --  *      eth0    10.13.13.0/24        0.0.0.0/0           
^C
/ # 
```

### Openvpn-user
```sh
bvpelt@uranus:~/Develop/openhab-deploy/openvpn$ docker compose exec openvpn-user sh
/ # iptables -L -v -n --line-numbers        # filterregels (INPUT, FORWARD, OUTPUT)
Chain INPUT (policy ACCEPT 4 packets, 986 bytes)
num   pkts bytes target     prot opt in     out     source               destination         
1        0     0 ACCEPT     icmp --  tun0   *       0.0.0.0/0            0.0.0.0/0           
2        0     0 DROP       all  --  tun0   *       0.0.0.0/0            0.0.0.0/0           

Chain FORWARD (policy DROP 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination         
1        0     0 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
2        0     0 ACCEPT     tcp  --  tun0   eth0    10.13.14.0/24        192.168.2.34         tcp dpt:8123

Chain OUTPUT (policy ACCEPT 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination         
/ # iptables -t nat -L -v -n --line-numbers # NAT (MASQUERADE)
Chain PREROUTING (policy ACCEPT 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination         

Chain INPUT (policy ACCEPT 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination         

Chain OUTPUT (policy ACCEPT 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination         
1        0     0 DOCKER_OUTPUT  all  --  *      *       0.0.0.0/0            127.0.0.11          

Chain POSTROUTING (policy ACCEPT 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination         
1        0     0 MASQUERADE  all  --  *      eth0    10.13.14.0/24        0.0.0.0/0           

Chain DOCKER_OUTPUT (1 references)
num   pkts bytes target     prot opt in     out     source               destination         
1        0     0 DNAT       tcp  --  *      *       0.0.0.0/0            127.0.0.11           tcp dpt:53 to:127.0.0.11:37925
2        0     0 DNAT       udp  --  *      *       0.0.0.0/0            127.0.0.11           udp dpt:53 to:127.0.0.11:47402

Chain DOCKER_POSTROUTING (0 references)
num   pkts bytes target     prot opt in     out     source               destination         
1        0     0 SNAT       tcp  --  *      *       127.0.0.11           0.0.0.0/0            tcp spt:37925 to::53
2        0     0 SNAT       udp  --  *      *       127.0.0.11           0.0.0.0/0            udp spt:47402 to::53
/ # iptables -S                             # regels in opdrachtvorm
-P INPUT ACCEPT
-P FORWARD DROP
-P OUTPUT ACCEPT
-A INPUT -i tun0 -p icmp -j ACCEPT
-A INPUT -i tun0 -j DROP
-A FORWARD -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A FORWARD -s 10.13.14.0/24 -d 192.168.2.34/32 -i tun0 -o eth0 -p tcp -m tcp --dport 8123 -j ACCEPT
/ # iptables -t nat -S
-P PREROUTING ACCEPT
-P INPUT ACCEPT
-P OUTPUT ACCEPT
-P POSTROUTING ACCEPT
-N DOCKER_OUTPUT
-N DOCKER_POSTROUTING
-A OUTPUT -d 127.0.0.11/32 -j DOCKER_OUTPUT
-A POSTROUTING -s 10.13.14.0/24 -o eth0 -j MASQUERADE
-A DOCKER_OUTPUT -d 127.0.0.11/32 -p tcp -m tcp --dport 53 -j DNAT --to-destination 127.0.0.11:37925
-A DOCKER_OUTPUT -d 127.0.0.11/32 -p udp -m udp --dport 53 -j DNAT --to-destination 127.0.0.11:47402
-A DOCKER_POSTROUTING -s 127.0.0.11/32 -p tcp -m tcp --sport 37925 -j SNAT --to-source :53
-A DOCKER_POSTROUTING -s 127.0.0.11/32 -p udp -m udp --sport 47402 -j SNAT --to-source :53
/ # ip addr                                 # interfaces (eth0, tun0)
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host proto kernel_lo 
       valid_lft forever preferred_lft forever
2: eth0@if48: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP group default 
    link/ether b6:10:f8:35:60:48 brd ff:ff:ff:ff:ff:ff link-netnsid 0
    inet 172.30.1.3/24 brd 172.30.1.255 scope global eth0
       valid_lft forever preferred_lft forever
3: tun0: <POINTOPOINT,MULTICAST,NOARP,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UNKNOWN group default qlen 500
    link/none 
    inet 10.13.14.1/24 brd 10.13.14.255 scope global tun0
       valid_lft forever preferred_lft forever
    inet6 fe80::e6c0:1e81:edd1:29b6/64 scope link stable-privacy proto kernel_ll 
       valid_lft forever preferred_lft forever
/ # ip route                                # routeringstabel
default via 172.30.1.1 dev eth0 
10.13.14.0/24 dev tun0 proto kernel scope link src 10.13.14.1 
172.30.1.0/24 dev eth0 proto kernel scope link src 172.30.1.3 
/ # ip rule                                 # policy routing
0:	from all lookup local
32766:	from all lookup main
32767:	from all lookup default
/ # cat /proc/sys/net/ipv4/ip_forward       # hoort 1 te zijn
1
/ # grep -E 'push|client-to-client' /run/server.conf   # wat naar clients gaat
push "route 192.168.2.34 255.255.255.255"
push "dhcp-option DNS 1.1.1.1"
/ # 
```