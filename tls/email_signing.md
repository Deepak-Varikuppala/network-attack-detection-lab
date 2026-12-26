# S/MIME signed email

[build_pki.sh](build_pki.sh) issues an email certificate from the Northwind Lab CA, and
[sign_email.sh](sign_email.sh) uses it to sign a message and verify the signature. The signed
message and the public certificates are in [email/](email), so anyone can check the signature
without needing the private keys.

## How it works

1. the CA signs an email certificate for `deepak@northwind.internal`, with the
   emailProtection extended key usage so it is valid for signing mail
2. `openssl smime -sign` wraps the message and the signature together as
   [email/message_signed.eml](email/message_signed.eml)
3. `openssl smime -verify` checks that signature against the CA in
   [email/ca.crt](email/ca.crt)

## What the signature gives

A reader who trusts the CA can confirm two things: the message came from the address in the
certificate, and it was not changed after it was signed. Editing one character of the signed
message makes the check fail, which is the point of signing. The private key never leaves
`tls/pki`, so only the holder of that key can produce a signature the CA will vouch for.

## Verifying it yourself

```bash
openssl smime -verify -in tls/email/message_signed.eml -CAfile tls/email/ca.crt
```
