#!/usr/bin/env bash
# Stand up a local TLS 1.3 server with the lab PKI and capture one handshake with tcpdump,
# the way the COMM068 TLS exercise did with openssl s_server and Wireshark. Produces
# tls13-handshake.pcap, which the analysis in tls/tls13-handshake.md reads.
#
#   sudo bash tls/capture_tls13.sh
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
[ -f "$HERE/pki/server.pem" ] || bash "$HERE/build_pki.sh" "$HERE/pki"
PORT=4433
tcpdump -i lo -w "$HERE/tls13-handshake.pcap" "tcp port $PORT" 2>/dev/null &
TD=$!
sleep 1
openssl s_server -accept $PORT -cert "$HERE/pki/server.pem" -tls1_3 -www >/dev/null 2>&1 &
SV=$!
sleep 1
echo | openssl s_client -connect 127.0.0.1:$PORT -tls1_3 -servername labserver.northwind.internal >/dev/null 2>&1 || true
sleep 1
kill $SV 2>/dev/null || true
sleep 1
kill $TD 2>/dev/null || true
wait 2>/dev/null || true
echo "captured $HERE/tls13-handshake.pcap"
