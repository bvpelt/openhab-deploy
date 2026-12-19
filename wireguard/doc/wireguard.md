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
2: eth0@if10: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP mode DEFAULT group default 
    link/ether ca:ce:de:98:3c:4f brd ff:ff:ff:ff:ff:ff link-netnsid 0
4: wg0: <POINTOPOINT,NOARP,UP,LOWER_UP> mtu 1420 qdisc noqueue state UNKNOWN mode DEFAULT group default qlen 1000
    link/none 
root@wireguard-admin:/# ip addr
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host proto kernel_lo 
       valid_lft forever preferred_lft forever
2: eth0@if10: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP group default 
    link/ether ca:ce:de:98:3c:4f brd ff:ff:ff:ff:ff:ff link-netnsid 0
    inet 172.20.0.2/16 brd 172.20.255.255 scope global eth0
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
172.20.0.0/16 dev eth0 proto kernel scope link src 172.20.0.2 

root@wireguard-admin:/# ip rule
0:	from all lookup local
32766:	from all lookup main
32767:	from all lookup default

root@wireguard-admin:/# ip neigh

root@wireguard-admin:/# ip netns

root@wireguard-admin:/# ip tunnel

root@wireguard-admin:/# 
exit
bvpelt@uranus:~/Develop/openhab-deploy$ 


bvpelt@uranus:~/Develop/openhab-deploy$ docker exec -it wireguard-admin /bin/bash
root@wireguard-admin:/# ip -br link
lo               UNKNOWN        00:00:00:00:00:00 <LOOPBACK,UP,LOWER_UP> 
eth0@if10        UP             ca:ce:de:98:3c:4f <BROADCAST,MULTICAST,UP,LOWER_UP> 
wg0              UNKNOWN        <POINTOPOINT,NOARP,UP,LOWER_UP> 
root@wireguard-admin:/# 
root@wireguard-admin:/# ip -br addr
lo               UNKNOWN        127.0.0.1/8 ::1/128 
eth0@if10        UP             172.20.0.2/16 
wg0              UNKNOWN        10.13.13.1/32 
root@wireguard-admin:/# 

root@wireguard-admin:/# ip route show
default via 172.20.0.1 dev eth0 
10.13.13.2 dev wg0 scope link 
10.13.13.3 dev wg0 scope link 
10.13.13.4 dev wg0 scope link 
172.20.0.0/16 dev eth0 proto kernel scope link src 172.20.0.2 
root@wireguard-admin:/# 

root@wireguard-admin:/# ip route show table all
default via 172.20.0.1 dev eth0 
10.13.13.2 dev wg0 scope link 
10.13.13.3 dev wg0 scope link 
10.13.13.4 dev wg0 scope link 
172.20.0.0/16 dev eth0 proto kernel scope link src 172.20.0.2 
local 10.13.13.1 dev wg0 table local proto kernel scope host src 10.13.13.1 
local 127.0.0.0/8 dev lo table local proto kernel scope host src 127.0.0.1 
local 127.0.0.1 dev lo table local proto kernel scope host src 127.0.0.1 
broadcast 127.255.255.255 dev lo table local proto kernel scope link src 127.0.0.1 
local 172.20.0.2 dev eth0 table local proto kernel scope host src 172.20.0.2 
broadcast 172.20.255.255 dev eth0 table local proto kernel scope link src 172.20.0.2 
local ::1 dev lo table local proto kernel metric 0 pref medium
multicast ff00::/8 dev wg0 table local proto kernel metric 256 pref medium
root@wireguard-admin:/# 

root@wireguard-admin:/# ip -Version
ip utility, iproute2-v7.0.0
root@wireguard-admin:/# 

root@wireguard-admin:/# ip route get 8.8.8.8 from 172.20.0.2
8.8.8.8 from 172.20.0.2 via 172.20.0.1 dev eth0 uid 0 
    cache 
root@wireguard-admin:/# 

root@wireguard-admin:/# ip route get 8.8.8.8 from 10.13.13.1
8.8.8.8 from 10.13.13.1 via 172.20.0.1 dev eth0 uid 0 
    cache 
root@wireguard-admin:/# 

root@wireguard-admin:/#  ip -details route show table main
unicast default via 172.20.0.1 dev eth0 proto boot scope global 
unicast 10.13.13.2 dev wg0 proto boot scope link 
unicast 10.13.13.3 dev wg0 proto boot scope link 
unicast 10.13.13.4 dev wg0 proto boot scope link 
unicast 172.20.0.0/16 dev eth0 proto kernel scope link src 172.20.0.2 
root@wireguard-admin:/#  ip -details route show table local
local 10.13.13.1 dev wg0 proto kernel scope host src 10.13.13.1 
local 127.0.0.0/8 dev lo proto kernel scope host src 127.0.0.1 
local 127.0.0.1 dev lo proto kernel scope host src 127.0.0.1 
broadcast 127.255.255.255 dev lo proto kernel scope link src 127.0.0.1 
local 172.20.0.2 dev eth0 proto kernel scope host src 172.20.0.2 
broadcast 172.20.255.255 dev eth0 proto kernel scope link src 172.20.0.2 
root@wireguard-admin:/#  ip -details route show table default
Error: ipv4: FIB table does not exist.
Dump terminated
root@wireguard-admin:/# 

root@wireguard-admin:/# ip -details link show wg0
4: wg0: <POINTOPOINT,NOARP,UP,LOWER_UP> mtu 1420 qdisc noqueue state UNKNOWN mode DEFAULT group default qlen 1000
    link/none  promiscuity 0 allmulti 0 minmtu 0 maxmtu 2147483552 
    wireguard addrgenmode none numtxqueues 1 numrxqueues 1 gso_max_size 65536 gso_max_segs 65535 tso_max_size 524280 tso_max_segs 65535 gro_max_size 65536 gso_ipv4_max_size 65536 gro_ipv4_max_size 65536 
root@wireguard-admin:/# ip -details link show eth0
2: eth0@if10: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP mode DEFAULT group default 
    link/ether ca:ce:de:98:3c:4f brd ff:ff:ff:ff:ff:ff link-netnsid 0 promiscuity 0 allmulti 0 minmtu 68 maxmtu 65535 
    veth addrgenmode eui64 numtxqueues 14 numrxqueues 14 gso_max_size 65536 gso_max_segs 65535 tso_max_size 524280 tso_max_segs 65535 gro_max_size 65536 gso_ipv4_max_size 65536 gro_ipv4_max_size 65536 
root@wireguard-admin:/# ip -details link show lo
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN mode DEFAULT group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00 promiscuity 0 allmulti 0 minmtu 0 maxmtu 0 netns-immutable addrgenmode eui64 numtxqueues 1 numrxqueues 1 gso_max_size 65536 gso_max_segs 65535 tso_max_size 524280 tso_max_segs 65535 gro_max_size 65536 gso_ipv4_max_size 65536 gro_ipv4_max_size 65536 
root@wireguard-admin:/# 

```
