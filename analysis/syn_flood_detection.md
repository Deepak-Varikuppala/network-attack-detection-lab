# SYN flood and its detection

## The attack

A TCP connection starts with a three way handshake: the client sends SYN, the server
replies SYN-ACK and holds the half open connection while it waits for the final ACK. A SYN
flood sends many SYNs and never finishes the handshake, so the server fills its backlog of
half open connections and stops accepting new ones.

[attack/syn_flood.py](../attack/syn_flood.py) uses Scapy to send SYN packets to the victim's
SSH port. Each packet has a fresh random source port, and with `--spoof` a random source
address as well, so the reply SYN-ACKs go to hosts that never answer and the connections stay
half open. SYN cookies were turned off on the victim during the run so the half open
connections build up rather than being absorbed.

## The capture

The run was captured with tcpdump and is in [evidence/syn_flood.pcap](../evidence/syn_flood.pcap).

| | |
|---|---|
| Packets | 1335 |
| SYN packets | 655 |
| SYNs per second | 21, 85, 86, 85, 83, 84, 82, 89, 40 |
| Peak | 89 per second |
| Source | 192.168.64.10, random source port per packet |
| Destination | 192.168.64.11 port 22 |

[evidence/baseline.pcap](../evidence/baseline.pcap) is ordinary traffic for comparison: eight
normal SSH connections that complete the handshake and close, 95 packets in all.

## The rule

```
alert tcp any any -> any 22 (msg:"SYN flood: more than 50 SYNs per second to SSH";
    flags:S,12; detection_filter:track by_dst, count 50, seconds 1; sid:1000001; rev:2;)
```

* `flags:S,12` matches a packet with only the SYN flag set, ignoring the two reserved bits.
* `detection_filter track by_dst, count 50, seconds 1` counts SYNs to each destination and
  alerts once the count passes 50 within a second.

## Tuning

The first version used `count 100, seconds 1`. The flood only reached about 85 SYNs per
second, so the rule never fired. The fix was not a bigger attack but a threshold that matches
reality: normal use was a handful of connections, the attack was eighty odd per second, so 50
per second separates them cleanly. Picking the number meant running the attack and reading the
rate from the capture, not guessing.

## Results

Snort read each capture with the rule:

```bash
bash detection/run_detection.sh evidence/syn_flood.pcap
bash detection/run_detection.sh evidence/baseline.pcap
```

| Capture | Alerts |
|---|---|
| syn_flood.pcap | 584 |
| baseline.pcap | 0 |

The flood raised an alert for every SYN past the threshold, 584 in all. The baseline raised
none. The full alert output is in [evidence/alerts_flood.txt](../evidence/alerts_flood.txt)
and [evidence/alerts_baseline.txt](../evidence/alerts_baseline.txt).
