#!/usr/bin/env bash
# Sign a message with the S/MIME email certificate from build_pki.sh and verify it against
# the lab CA. Writes the signed message and the public certificates into tls/email, which is
# committed; the private keys stay in tls/pki. Run build_pki.sh first.
#
#   bash tls/sign_email.sh
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
PKI="${1:-$HERE/pki}"
OUT="${2:-$HERE/email}"
mkdir -p "$OUT"

[ -f "$PKI/email.crt" ] || bash "$HERE/build_pki.sh" "$PKI"

# 1. The message to sign
printf '%s\n' \
    "From: deepak@northwind.internal" \
    "To: audit@northwind.internal" \
    "Subject: lab access review signed off" \
    "" \
    "This note is signed with an S/MIME certificate issued by the Northwind Lab CA." \
    "The signature lets the reader confirm it came from this address and was not changed." \
    > "$OUT/message.txt"

# 2. Sign it with the email certificate
openssl smime -sign -in "$OUT/message.txt" -text \
    -signer "$PKI/email.crt" -inkey "$PKI/email.key" -certfile "$PKI/ca.crt" \
    -out "$OUT/message_signed.eml"

# 3. Copy the public certificates a reader needs to verify it
cp "$PKI/ca.crt" "$OUT/ca.crt"
cp "$PKI/email.crt" "$OUT/email.crt"

# 4. Verify the signature against the CA
openssl smime -verify -in "$OUT/message_signed.eml" -CAfile "$OUT/ca.crt" -out /dev/null

echo "signed message written to $OUT/message_signed.eml"
