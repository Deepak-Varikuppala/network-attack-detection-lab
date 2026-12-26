# TLS 1.3 handshake

[evidence/tls13_handshake.pcap](../evidence/tls13_handshake.pcap) is a TLS 1.3 handshake
captured against a local server started with [capture_tls13.sh](capture_tls13.sh), using the
certificate authority from [build_pki.sh](build_pki.sh).

## What the handshake shows

| Step | Message | Detail |
|---|---|---|
| ClientHello | offered cipher suites | TLS_AES_256_GCM_SHA384, TLS_CHACHA20_POLY1305_SHA256, TLS_AES_128_GCM_SHA256 |
| ServerHello | chosen cipher suite | TLS_AES_256_GCM_SHA384 |
| ServerHello | supported_versions extension | TLS 1.3 (0x0304) |

The record layer reads TLS 1.2 (0x0303). TLS 1.3 keeps that value so middleboxes that only
understand older versions let the handshake through, and carries the real version in the
supported_versions extension. Reading the version off the record layer alone would be wrong;
the extension is where the negotiation happens.

After the ServerHello the rest of the handshake, the certificate and the server's Finished,
is encrypted, which is the main change from TLS 1.2 where those were in the clear.

## The PKI

[build_pki.sh](build_pki.sh) builds a small certificate authority and uses it to sign a
server certificate:

1. a self signed CA (`Northwind Lab CA`)
2. a server key and certificate signing request for `labserver.northwind.internal`
3. the CA signs the server certificate with that name in subjectAltName
4. the key and certificate are bundled into `server.pem` for the TLS server

The keys are written to `tls/pki`, which is git ignored, so no private key is committed.
