# Kerberos message flow

The lab domain controller is a Samba Active Directory domain controller for
`northwind.internal`, which makes it a Kerberos key distribution centre (KDC). This maps the
messages a client exchanges to reach a service, which is the flow behind a domain logon.

## The three exchanges

1. **Authentication service (AS)**
   * AS-REQ: the client asks the KDC for a ticket granting ticket, proving who it is with
     data encrypted under a key derived from the user's password.
   * AS-REP: the KDC returns the ticket granting ticket (TGT) and a session key, encrypted so
     only the client can read it.

2. **Ticket granting service (TGS)**
   * TGS-REQ: the client presents the TGT and asks for a ticket to a named service.
   * TGS-REP: the KDC returns a service ticket and a new session key for that service.

3. **Application (AP)**
   * AP-REQ: the client presents the service ticket to the service.
   * AP-REP: the service optionally proves itself back to the client for mutual
     authentication.

## Why it is built this way

The password is used only in the first exchange. After that the client holds tickets, so the
password is not sent again and the service never sees it. Clocks matter: tickets carry
timestamps and the KDC rejects a request from a client whose clock is more than five minutes
off, which is why time synchronisation is part of a working domain. That five minute limit is
the same one that broke the domain join in the ITGC lab when a server clock drifted.
