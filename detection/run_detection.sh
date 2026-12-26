#!/usr/bin/env bash
# Run the Snort rule over a capture and print the alerts. Snort reads the pcap the same way
# it inspects live traffic, so the rule that would run on the wire is what is tested here.
#
#   bash detection/run_detection.sh evidence/syn_flood.pcap
set -euo pipefail
PCAP="${1:?usage: run_detection.sh <pcap>}"
HERE="$(cd "$(dirname "$0")" && pwd)"
printf 'var HOME_NET any\nvar EXTERNAL_NET any\ninclude %s/local.rules\n' "$HERE" > /tmp/snort_run.conf
snort -q -N -A console -k none -c /tmp/snort_run.conf -r "$PCAP"
