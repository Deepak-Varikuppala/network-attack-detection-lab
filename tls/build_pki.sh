#!/usr/bin/env bash
# Build a small PKI with OpenSSL: a certificate authority that signs a server certificate
# for TLS and an email certificate for S/MIME signing. This is the method from the COMM068
# lab, rewritten so anyone can reproduce it. It writes keys into tls/pki, which is git
# ignored: private keys are never committed.
#
#   bash tls/build_pki.sh
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="${1:-$HERE/pki}"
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

# 5. Email key and certificate signing request for S/MIME
openssl req -newkey rsa:2048 -sha256 -nodes \
    -keyout email.key -out email.csr \
    -subj "/CN=Deepak Varikuppala/emailAddress=deepak@northwind.internal"

# 6. The CA signs the email certificate for message signing
openssl x509 -req -in email.csr -CA ca.crt -CAkey ca.key -CAcreateserial \
    -days 825 -sha256 -out email.crt \
    -extfile <(printf "keyUsage=digitalSignature,nonRepudiation\nextendedKeyUsage=emailProtection\nsubjectAltName=email:deepak@northwind.internal")

echo "PKI built in $OUT/:"
openssl x509 -in server.crt -noout -subject -issuer -dates
openssl x509 -in email.crt -noout -subject -issuer -dates
