#!/usr/bin/env bash
# Generates ordinary traffic to the victim's SSH port: a handful of normal TCP connections
# that complete the handshake and close. Captured as the baseline, it shows the Snort rule
# does not fire on normal use. Run on the attacker VM.
set -u
VICTIM="${1:-192.168.64.11}"
for i in $(seq 1 8); do
    # A normal TCP connect and close: full handshake, no flood.
    (exec 3<>"/dev/tcp/$VICTIM/22") 2>/dev/null && exec 3>&- 3<&-
    sleep 0.3
done
echo "sent 8 normal connections to $VICTIM:22"
