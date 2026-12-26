#!/usr/bin/env bash
# Build a small PKI with OpenSSL: a certificate authority that signs a server certificate.
# This is the method from the COMM068 lab, rewritten so anyone can reproduce it. It writes
# keys into ./pki, which is git ignored: private keys are never committed.
#
#   bash tls/build_pki.sh
set -euo pipefail
OUT="${1:-pki}"
mkdir -p "$OUT"
cd "$OUT"

# 1. Certificate authority
openssl req -x509 -newkey rsa:4096 -sha256 -days 3650 -nodes \
    -keyout ca.key -out ca.crt -subj "/CN=Northwind Lab CA/O=Northwind Lab"

# 2. Server key and certificate signing request
openssl req -newkey rsa:2048 -sha256 -nodes \
    -keyout server.key -out server.csr -subj "/CN=labserver.northwind.internal"

# 3. The CA signs the server certificate, valid for the server name
openssl x509 -req -in server.csr -CA ca.crt -CAkey ca.key -CAcreateserial \
    -days 825 -sha256 -out server.crt \
    -extfile <(printf "subjectAltName=DNS:labserver.northwind.internal")

# 4. Bundle key and certificate for a TLS server
cat server.key server.crt > server.pem

echo "PKI built in $OUT/:"
openssl x509 -in server.crt -noout -subject -issuer -dates
