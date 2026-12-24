# Wireguard

After startup of the docker compose file, look in the docker image

## Look into container

```bash
docker exec -it wireguard-admin /bin/bash
```

## Networking

```bash
bvpelt@uranus:~/Develop/openhab-deploy$ docker exec -it wireguard-admin /bin/bash

root@wireguard-admin:/# ip link
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN mode DEFAULT group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
2: eth0@if35: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP mode DEFAULT group default 
    link/ether 56:84:4b:df:89:5a brd ff:ff:ff:ff:ff:ff link-netnsid 0
4: wg0: <POINTOPOINT,NOARP,UP,LOWER_UP> mtu 1420 qdisc noqueue state UNKNOWN mode DEFAULT group default qlen 1000
    link/none 

root@wireguard-admin:/# ip addr
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host proto kernel_lo 
       valid_lft forever preferred_lft forever
2: eth0@if35: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP group default 
    link/ether 56:84:4b:df:89:5a brd ff:ff:ff:ff:ff:ff link-netnsid 0
    inet 172.20.0.2/24 brd 172.20.0.255 scope global eth0
       valid_lft forever preferred_lft forever
4: wg0: <POINTOPOINT,NOARP,UP,LOWER_UP> mtu 1420 qdisc noqueue state UNKNOWN group default qlen 1000
    link/none 
    inet 10.13.13.1/32 scope global wg0
       valid_lft forever preferred_lft forever

root@wireguard-admin:/# ip route
default via 172.20.0.1 dev eth0 
10.13.13.2 dev wg0 scope link 
10.13.13.3 dev wg0 scope link 
10.13.13.4 dev wg0 scope link 
172.20.0.0/24 dev eth0 proto kernel scope link src 172.20.0.2 

root@wireguard-admin:/# ip rule
0:	from all lookup local
32766:	from all lookup main
32767:	from all lookup default

root@wireguard-admin:/# ip neigh
172.20.0.1 dev eth0 lladdr 66:22:10:d0:63:22 STALE 

root@wireguard-admin:/# ip netns

root@wireguard-admin:/# ip tunnel
root@wireguard-admin:/# 

exit
bvpelt@uranus:~/Develop/openhab-deploy$ 


bvpelt@uranus:~/Develop/openhab-deploy$ docker exec -it wireguard-admin /bin/bash

root@wireguard-admin:/# ip -br link
lo               UNKNOWN        00:00:00:00:00:00 <LOOPBACK,UP,LOWER_UP> 
eth0@if35        UP             56:84:4b:df:89:5a <BROADCAST,MULTICAST,UP,LOWER_UP> 
wg0              UNKNOWN        <POINTOPOINT,NOARP,UP,LOWER_UP> 
root@wireguard-admin:/#  ip -br addr
lo               UNKNOWN        127.0.0.1/8 ::1/128 
eth0@if35        UP             172.20.0.2/24 
wg0              UNKNOWN        10.13.13.1/32 

root@wireguard-admin:/# ip route show
default via 172.20.0.1 dev eth0 
10.13.13.2 dev wg0 scope link 
10.13.13.3 dev wg0 scope link 
10.13.13.4 dev wg0 scope link 
172.20.0.0/24 dev eth0 proto kernel scope link src 172.20.0.2 

root@wireguard-admin:/# ip route show table all
default via 172.20.0.1 dev eth0 
10.13.13.2 dev wg0 scope link 
10.13.13.3 dev wg0 scope link 
10.13.13.4 dev wg0 scope link 
172.20.0.0/24 dev eth0 proto kernel scope link src 172.20.0.2 
local 10.13.13.1 dev wg0 table local proto kernel scope host src 10.13.13.1 
local 127.0.0.0/8 dev lo table local proto kernel scope host src 127.0.0.1 
local 127.0.0.1 dev lo table local proto kernel scope host src 127.0.0.1 
broadcast 127.255.255.255 dev lo table local proto kernel scope link src 127.0.0.1 
local 172.20.0.2 dev eth0 table local proto kernel scope host src 172.20.0.2 
broadcast 172.20.0.255 dev eth0 table local proto kernel scope link src 172.20.0.2 
local ::1 dev lo table local proto kernel metric 0 pref medium
multicast ff00::/8 dev wg0 table local proto kernel metric 256 pref medium

root@wireguard-admin:/# ip -Version
ip utility, iproute2-v7.0.0
root@wireguard-admin:/# 

root@wireguard-admin:/# ip route get 8.8.8.8 from 172.20.0.2
8.8.8.8 from 172.20.0.2 via 172.20.0.1 dev eth0 uid 0 
    cache 

root@wireguard-admin:/# ip route get 8.8.8.8 from 10.13.13.1
8.8.8.8 from 10.13.13.1 via 172.20.0.1 dev eth0 uid 0 
    cache 

root@wireguard-admin:/# ip route get 8.8.8.8 from 172.20.0.2
8.8.8.8 from 172.20.0.2 via 172.20.0.1 dev eth0 uid 0 
    cache 
root@wireguard-admin:/# ip -details route show table main
unicast default via 172.20.0.1 dev eth0 proto boot scope global 
unicast 10.13.13.2 dev wg0 proto boot scope link 
unicast 10.13.13.3 dev wg0 proto boot scope link 
unicast 10.13.13.4 dev wg0 proto boot scope link 
unicast 172.20.0.0/24 dev eth0 proto kernel scope link src 172.20.0.2 

root@wireguard-admin:/# ip -details route show table local
local 10.13.13.1 dev wg0 proto kernel scope host src 10.13.13.1 
local 127.0.0.0/8 dev lo proto kernel scope host src 127.0.0.1 
local 127.0.0.1 dev lo proto kernel scope host src 127.0.0.1 
broadcast 127.255.255.255 dev lo proto kernel scope link src 127.0.0.1 
local 172.20.0.2 dev eth0 proto kernel scope host src 172.20.0.2 
broadcast 172.20.0.255 dev eth0 proto kernel scope link src 172.20.0.2 

root@wireguard-admin:/# ip -details route show table default
Error: ipv4: FIB table does not exist.
Dump terminated
root@wireguard-admin:/# 

root@wireguard-admin:/# ip -details link show wg0
4: wg0: <POINTOPOINT,NOARP,UP,LOWER_UP> mtu 1420 qdisc noqueue state UNKNOWN mode DEFAULT group default qlen 1000
    link/none  promiscuity 0 allmulti 0 minmtu 0 maxmtu 2147483552 
    wireguard addrgenmode none numtxqueues 1 numrxqueues 1 gso_max_size 65536 gso_max_segs 65535 tso_max_size 524280 tso_max_segs 65535 gro_max_size 65536 gso_ipv4_max_size 65536 gro_ipv4_max_size 65536 

root@wireguard-admin:/# ip -details link show eth0
2: eth0@if18: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP mode DEFAULT group default 
    link/ether fe:5f:f8:2a:4a:03 brd ff:ff:ff:ff:ff:ff link-netnsid 0 promiscuity 0 allmulti 0 minmtu 68 maxmtu 65535 
    veth addrgenmode eui64 numtxqueues 14 numrxqueues 14 gso_max_size 65536 gso_max_segs 65535 tso_max_size 524280 tso_max_segs 65535 gro_max_size 65536 gso_ipv4_max_size 65536 gro_ipv4_max_size 65536 

root@wireguard-admin:/# ip -details link show lo
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN mode DEFAULT group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00 promiscuity 0 allmulti 0 minmtu 0 maxmtu 0 netns-immutable addrgenmode eui64 numtxqueues 1 numrxqueues 1 gso_max_size 65536 gso_max_segs 65535 tso_max_size 524280 tso_max_segs 65535 gro_max_size 65536 gso_ipv4_max_size 65536 gro_ipv4_max_size 65536 
root@wireguard-admin:/# 

```

# Statistiek

```bash
# Compacte variant, ruwe bytes per peer:
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-user wg show wg0 transfer
RRgO0ks19MA1KyWXTzGPlxrDDmDGnTHjRUCBNJL5UC8=	0	0
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-admin wg show wg0 transfer
ra51PCTtmxMGNSi34DOosptKAr2RVpPqU6JJkLNEa34=	0	0
++JnjVw2w4S+nJPN0QgX9eElq3f8VSrMk4/X0/h0W0I=	0	0
yTfZR57zYLU5A5XSPLy5kfWk5qeEQXgTKeKYyC7P0n0=	59224	355832

# Per interface: kernel-tellers
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-admin ip -s link show wg0
4: wg0: <POINTOPOINT,NOARP,UP,LOWER_UP> mtu 1420 qdisc noqueue state UNKNOWN mode DEFAULT group default qlen 1000
    link/none 
    RX:  bytes packets errors dropped  missed   mcast           
         59224     487      0       0       0       0 
    TX:  bytes packets errors dropped carrier collsns           
        355832     470      0       0       0       0 
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-admin cat /sys/class/net/wg0/statistics/rx_bytes
59224
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-admin cat /sys/class/net/wg0/statistics/tx_bytes
355832
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-admin ip -s link show eth0
2: eth0@if18: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP mode DEFAULT group default 
    link/ether fe:5f:f8:2a:4a:03 brd ff:ff:ff:ff:ff:ff link-netnsid 0
    RX:  bytes packets errors dropped  missed   mcast           
        417309     874      0       0       0       0 
    TX:  bytes packets errors dropped carrier collsns           
        412687     859      0       0       0       0 

# Per firewallregel: iptables-tellers        
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-admin iptables -L VPN-ACL -nvx --line-numbers
Chain VPN-ACL (2 references)
num      pkts      bytes target     prot opt in     out     source               destination         
1        4787  3607974 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
2           0        0 ACCEPT     all  --  wg0    *       10.13.13.0/24        192.168.2.0/24      
3           0        0 ACCEPT     all  --  wg0    *       10.13.13.0/24        10.13.13.0/24       
4         160   103233 ACCEPT     all  --  wg0    eth+    10.13.13.0/24        0.0.0.0/0           
5           0        0 LOG        all  --  *      *       0.0.0.0/0            0.0.0.0/0            limit: avg 5/min burst 10 LOG flags 0 level 4 prefix "ADMIN-DROP: "
6           0        0 DROP       all  --  *      *       0.0.0.0/0            0.0.0.0/0           
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 
         
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-user iptables -L VPN-ACL -nvx --line-numbers
Chain VPN-ACL (2 references)
num      pkts      bytes target     prot opt in     out     source               destination         
1        5005  4898993 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
2           0        0 ACCEPT     all  --  wg0    *       10.13.14.0/24        10.13.14.0/24       
3           0        0 ACCEPT     tcp  --  wg0    *       10.13.14.0/24        192.168.2.34         tcp dpt:8123
4          57    32683 ACCEPT     all  --  wg0    eth+    10.13.14.0/24        0.0.0.0/0           
5           0        0 LOG        all  --  *      *       0.0.0.0/0            0.0.0.0/0            limit: avg 5/min burst 10 LOG flags 0 level 4 prefix "USER-DROP: "
6           0        0 DROP       all  --  *      *       0.0.0.0/0            0.0.0.0/0           
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$          

bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-user iptables -L VPN-IN  -nvx --line-numbers
Chain VPN-IN (1 references)
num      pkts      bytes target     prot opt in     out     source               destination         
1       10470   781062 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0           
2        2721   466412 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
3           1      176 ACCEPT     udp  --  *      *       0.0.0.0/0            0.0.0.0/0            udp dpt:51820
4           0        0 ACCEPT     udp  --  wg0    *       10.13.14.0/24        0.0.0.0/0            udp dpt:53
5           0        0 ACCEPT     tcp  --  wg0    *       10.13.14.0/24        0.0.0.0/0            tcp dpt:53
6           0        0 ACCEPT     icmp --  wg0    *       10.13.14.0/24        0.0.0.0/0            icmptype 8 limit: avg 5/sec burst 5
7           0        0 LOG        all  --  wg0    *       0.0.0.0/0            0.0.0.0/0            limit: avg 5/min burst 10 LOG flags 0 level 4 prefix "USER-INPUT-DROP: "
8          23     2539 DROP       all  --  *      *       0.0.0.0/0            0.0.0.0/0           
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 
       
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-admin iptables -L VPN-IN  -nvx --line-numbers
Chain VPN-IN (1 references)
num      pkts      bytes target     prot opt in     out     source               destination         
1       11006   829209 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0           
2        2740   908794 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
3           1      176 ACCEPT     udp  --  *      *       0.0.0.0/0            0.0.0.0/0            udp dpt:51820
4         158    10408 ACCEPT     udp  --  wg0    *       10.13.13.0/24        0.0.0.0/0            udp dpt:53
5           0        0 ACCEPT     tcp  --  wg0    *       10.13.13.0/24        0.0.0.0/0            tcp dpt:53
6           0        0 ACCEPT     icmp --  wg0    *       10.13.13.0/24        0.0.0.0/0            icmptype 8 limit: avg 5/sec burst 5
7           5      304 LOG        all  --  wg0    *       0.0.0.0/0            0.0.0.0/0            limit: avg 5/min burst 10 LOG flags 0 level 4 prefix "ADMIN-INPUT-DROP: "
8          45    14064 DROP       all  --  *      *       0.0.0.0/0            0.0.0.0/0           
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$

bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-admin iptables -L 
Chain INPUT (policy DROP)
target     prot opt source               destination         
VPN-IN     all  --  anywhere             anywhere            

Chain FORWARD (policy DROP)
target     prot opt source               destination         
VPN-ACL    all  --  anywhere             anywhere            
VPN-ACL    all  --  anywhere             anywhere            

Chain OUTPUT (policy ACCEPT)
target     prot opt source               destination         

Chain VPN-ACL (2 references)
target     prot opt source               destination         
ACCEPT     all  --  anywhere             anywhere             ctstate RELATED,ESTABLISHED
ACCEPT     all  --  10.13.13.0/24        192.168.2.0/24      
ACCEPT     all  --  10.13.13.0/24        10.13.13.0/24       
ACCEPT     all  --  10.13.13.0/24        anywhere            
LOG        all  --  anywhere             anywhere             limit: avg 5/min burst 10 LOG level warn prefix "ADMIN-DROP: "
DROP       all  --  anywhere             anywhere            

Chain VPN-IN (1 references)
target     prot opt source               destination         
ACCEPT     all  --  anywhere             anywhere            
ACCEPT     all  --  anywhere             anywhere             ctstate RELATED,ESTABLISHED
ACCEPT     udp  --  anywhere             anywhere             udp dpt:51820
ACCEPT     udp  --  10.13.13.0/24        anywhere             udp dpt:domain
ACCEPT     tcp  --  10.13.13.0/24        anywhere             tcp dpt:domain
ACCEPT     icmp --  10.13.13.0/24        anywhere             icmp echo-request limit: avg 5/sec burst 5
LOG        all  --  anywhere             anywhere             limit: avg 5/min burst 10 LOG level warn prefix "ADMIN-INPUT-DROP: "
DROP       all  --  anywhere             anywhere            
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ 

bvpelt@uranus:~/Develop/openhab-deploy/wireguard$ docker exec wireguard-user iptables -L 
Chain INPUT (policy DROP)
target     prot opt source               destination         
VPN-IN     all  --  anywhere             anywhere            

Chain FORWARD (policy DROP)
target     prot opt source               destination         
VPN-ACL    all  --  anywhere             anywhere            
VPN-ACL    all  --  anywhere             anywhere            

Chain OUTPUT (policy ACCEPT)
target     prot opt source               destination         

Chain VPN-ACL (2 references)
target     prot opt source               destination         
ACCEPT     all  --  anywhere             anywhere             ctstate RELATED,ESTABLISHED
ACCEPT     all  --  10.13.14.0/24        10.13.14.0/24       
ACCEPT     tcp  --  10.13.14.0/24        uranus               tcp dpt:8123
ACCEPT     all  --  10.13.14.0/24        anywhere            
LOG        all  --  anywhere             anywhere             limit: avg 5/min burst 10 LOG level warn prefix "USER-DROP: "
DROP       all  --  anywhere             anywhere            

Chain VPN-IN (1 references)
target     prot opt source               destination         
ACCEPT     all  --  anywhere             anywhere            
ACCEPT     all  --  anywhere             anywhere             ctstate RELATED,ESTABLISHED
ACCEPT     udp  --  anywhere             anywhere             udp dpt:51820
ACCEPT     udp  --  10.13.14.0/24        anywhere             udp dpt:domain
ACCEPT     tcp  --  10.13.14.0/24        anywhere             tcp dpt:domain
ACCEPT     icmp --  10.13.14.0/24        anywhere             icmp echo-request limit: avg 5/sec burst 5
LOG        all  --  anywhere             anywhere             limit: avg 5/min burst 10 LOG level warn prefix "USER-INPUT-DROP: "
DROP       all  --  anywhere             anywhere            
bvpelt@uranus:~/Develop/openhab-deploy/wireguard$

```