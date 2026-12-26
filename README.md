# Network Attack and Detection Lab

[![CI](https://github.com/Deepak-Varikuppala/network-attack-detection-lab/actions/workflows/ci.yml/badge.svg)](https://github.com/Deepak-Varikuppala/network-attack-detection-lab/actions/workflows/ci.yml)

A small network security lab that runs a TCP SYN flood between two Ubuntu virtual machines,
detects it with a Snort rule, and analyses the captured traffic. It also covers a TLS 1.3
handshake and a certificate authority built with OpenSSL that signs a TLS server certificate
and an email certificate for signed mail. I built it to practise the
attack, capture and detection cycle end to end, and the evidence here comes from running it.

The two machines are the Ubuntu servers from my home lab, on `192.168.64.0/24`:

* attacker `192.168.64.10`
* victim `192.168.64.11`, running SSH on port 22

## What the evidence shows

**SYN flood.** The attacker sent TCP SYN packets to the victim's SSH port with a random
source port on each packet. The capture holds 1335 packets, 655 of them SYN, sustained at
about 85 SYNs per second over nine seconds (peak 89). With SYN cookies turned off on the
victim, these half open connections are what a flood uses to exhaust a server.

**Detection.** The Snort rule in [detection/local.rules](detection/local.rules) alerts when
one destination sees more than 50 SYNs in a second. Run over the two captures it raised 584
alerts on the flood and 0 on the baseline of ordinary SSH connections. The first threshold I
tried was 100 per second, just above the attack's own rate, so it missed the flood. Lowering
it to 50 sits well above normal traffic and below the attack. A rule that alerts on
everything is as useless as one that alerts on nothing.

| Capture | Packets | SYNs | Snort alerts |
|---|---|---|---|
| [syn_flood.pcap](evidence/syn_flood.pcap) | 1335 | 655 | 584 |
| [baseline.pcap](evidence/baseline.pcap) | 95 | 8 | 0 |

**TLS 1.3.** [evidence/tls13_handshake.pcap](evidence/tls13_handshake.pcap) is a captured
handshake against a local server built with the lab certificate authority. The client
offered three TLS 1.3 cipher suites and the server chose TLS_AES_256_GCM_SHA384. The record
layer reads TLS 1.2 for middlebox compatibility, and the real version is carried in the
supported_versions extension, which is how TLS 1.3 is negotiated. The analysis is in
[tls/tls13_handshake.md](tls/tls13_handshake.md).

**Signed email.** [tls/email/message_signed.eml](tls/email/message_signed.eml) is a message
signed with an email certificate from the same CA, using `openssl smime`. It verifies against
[tls/email/ca.crt](tls/email/ca.crt), and editing the signed text makes the check fail. The
notes are in [tls/email_signing.md](tls/email_signing.md).

## Layout

```
attack/        the SYN flood (Scapy) and a script that makes ordinary traffic
detection/     the Snort rule and a runner that reads a capture
evidence/      the captures, the Snort alerts, and SHA256SUMS
analysis/      the write up of the flood and its detection
tls/           an OpenSSL PKI, the TLS 1.3 handshake analysis, and S/MIME signed email
docs/          the lab setup and a map of the Kerberos message flow
```

## Reproducing it

On the two VMs, from the attacker:

```bash
sudo python3 attack/syn_flood.py 192.168.64.11        # run the flood
```

Capture `tcp port 22` on either host with tcpdump while it runs, then test the rule:

```bash
bash detection/run_detection.sh evidence/syn_flood.pcap
```

Build the PKI, capture a TLS 1.3 handshake, and sign a message:

```bash
bash tls/build_pki.sh
sudo bash tls/capture_tls13.sh
bash tls/sign_email.sh
```

## Notes

* This is a lab. Only run the flood against machines you own, here the two lab VMs.
* Private keys are never committed. `tls/build_pki.sh` writes them into `tls/pki`, which is
  git ignored, so anyone can rebuild their own.
* SYN cookies were turned off on the victim for the flood, to show the half open connections,
  and turned back on afterwards.
