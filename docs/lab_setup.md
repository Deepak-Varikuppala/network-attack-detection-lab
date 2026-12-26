# Lab setup

Two Ubuntu virtual machines on the same host only network, `192.168.64.0/24`.

| Role | Host | Address |
|---|---|---|
| Attacker | linux | 192.168.64.10 |
| Victim | linux2 | 192.168.64.11, SSH on port 22 |

## Tools

* `python3-scapy` on the attacker, to craft the SYN flood
* `tcpdump` to capture the traffic
* `snort` to run the detection rule over the capture
* `openssl` for the PKI and the TLS 1.3 server

## Running the flood and capturing it

On the victim, turn SYN cookies off, start the capture, and turn them back on after:

```bash
sudo sysctl -w net.ipv4.tcp_syncookies=0
sudo tcpdump -ni enp0s1 -w syn_flood.pcap tcp port 22
sudo sysctl -w net.ipv4.tcp_syncookies=1
```

On the attacker, run the flood for a fixed time:

```bash
sudo timeout 8 python3 attack/syn_flood.py 192.168.64.11
```

The capture can be taken on either host. The one in this repository was taken on the
attacker, where every SYN it sends is seen on the way out.
