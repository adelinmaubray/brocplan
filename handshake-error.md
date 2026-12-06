# Handshake error at startup: analysis, fix, and verification

## 1. Symptom

On some Android devices, mostly Xiaomi phones, the app did not start. Instead of the map,
the first screen showed:

```
HandshakeException: Handshake error in client
(OS Error: CERTIFICATE_VERIFY_FAILED: Hostname mismatch (handshake.cc:298))
```

The error comes from the very first network call the app makes: a GET request to fetch
the point-of-interest categories from the backend. On most devices the same call works.

An early hypothesis was that Xiaomi builds enforce the Subject Alternative Name extension
strictly and ignore the certificate's Common Name. This turned out to be wrong, see 3.1.

## 2. Architecture involved

What the investigation established about that host:

- It resolves to a single IPv4 address on a residential Proximus line. There is no IPv6.
  The address is dynamic and may change over time, so nothing should hardcode it.
- The server is a Windows machine named `WINSRV.LAM.lan` running IIS with Application
  Request Routing (ARR 3.0), acting as a reverse proxy in front of the Java API, the tile
  server, and OSRM.
- The DNS zone `is-very-good.org` is hosted on Oracle Cloud DNS.
- The TLS certificate for the public name is issued by Let's Encrypt and is valid from
  26 August 2026 to 24 November 2026. It must therefore be renewed every 90 days.

## 3. Root cause

### 3.1. The SAN hypothesis is ruled out

The certificate served when the client announces the right name is correct in every
respect:

```
subject=CN=event.is-very-good.org
issuer=C=US, O=Let's Encrypt, CN=YR1
X509v3 Subject Alternative Name: DNS:event.is-very-good.org
Verify return code: 0 (ok)
```

CN and SAN both contain the hostname, the chain validates up to ISRG Root X1 which is
trusted by Android 7.1 and later (the app requires Android 8, API 26), and both TLS 1.2 and
TLS 1.3 negotiate correctly. Upper-case SNI is also matched. Nothing on the certificate
itself explains the error.

### 3.2. The server has a self-signed fallback certificate

The decisive observation is what the server returns when the client does **not** announce
the expected name, or announces an unknown one:

```
subject=CN=WINSRV.LAM.lan
issuer=CN=WINSRV.LAM.lan
No extensions in certificate
```

This is a self-signed certificate for the machine's internal name. Any client that reaches
the server without a matching Server Name Indication receives it, checks its name against
`event.is-very-good.org`, and fails. Dart checks the hostname before the issuer, which is
why the app reports "Hostname mismatch" rather than "self-signed certificate".

### 3.3. Why only some devices are affected

A normal Android phone running the Flutter app always sends SNI. Dart's HTTP stack fills it
in from the URL. The phrase "connects without SNI" is therefore a shortcut for one of these
situations, all of which end with the phone receiving a certificate that does not name
`event.is-very-good.org`:

1. **A middlebox re-opens the connection.** Mobile security features, carrier "safe
   browsing" services, parental controls, and ad blockers running as a local VPN all
   terminate the phone's connection and open their own to the server. Whether they forward
   the original SNI depends on the product. If they do not, the server serves the fallback
   certificate. If they classify the domain as dangerous and answer with their own block
   page, the phone receives a certificate for the block page's hostname instead.
2. **The phone is on the same local network as the server.** If the venue's router
   resolves the public name to the server's private address, and the Let's Encrypt binding
   is attached only to the public-facing address or to a proxy in front of it, the phone
   lands on a binding that only has the self-signed certificate.
3. **Manufacturer network tweaks.** Some Xiaomi and Huawei builds route app traffic through
   proprietary acceleration features. How they handle SNI could not be verified.

The domain's reputation makes scenario 1 the most likely trigger, see 3.4.

### 3.4. The domain is on threat filter lists

Querying the name through several public resolvers gave the same address everywhere,
except Quad9:

```
$ dig A event.is-very-good.org @9.9.9.9
;; ->>HEADER<<- opcode: QUERY, status: NXDOMAIN
; EDE: 17 (Filtered)
```

Quad9's unfiltered address (9.9.9.10) returns the address normally, and Quad9 also filters
the parent domain `is-very-good.org`. Quad9 does not build its own blocklist. It reflects
threat feeds from about twenty security vendors, and those same feeds are consumed by
antivirus apps, carrier security services, corporate and school firewalls, parental control
apps, and built-in phone security features. Each product decides how to react: some drop
the DNS answer, others intercept the connection and show a warning page. The latter
produces exactly the "Hostname mismatch" error.

The likely reasons the domain is listed, none of which implies a compromise:

- the hostname looks like a free dynamic-DNS name of the kind favoured by malware,
- the server sits on a residential ISP address rather than a hosting provider,
- the server exposes a self-signed certificate for an internal name on its default binding.

## 4. Background concepts

### 4.1. TLS handshake and Server Name Indication (SNI)

When a phone opens an HTTPS connection, the first exchange is the TLS handshake: the phone
says hello, the server hands over its certificate, the phone checks that the certificate is
trusted and that its name matches the host the app asked for. This happens before any HTTP
request, so the server does not yet know which URL or `Host` header the client wants.

A server that hosts several names on one IP address must nevertheless choose a certificate
at that moment. SNI solves this: it is a plain-text field in the client's opening message
that says "I intend to talk to event.is-very-good.org". The server reads it, finds the
matching binding, and presents the right certificate. If the field is missing or names
something unknown, IIS falls back to its default binding.

### 4.2. Self-signed certificates

A certificate is a signed statement that the holder of a key may speak for a name. Normally
the signature comes from a certificate authority whose roots are pre-installed on every
device. A self-signed certificate is signed by the server itself: it encrypts the connection
but proves nothing, and every device rejects it unless it has been manually trusted.

When HTTPS is enabled on a Windows server, a certificate for the machine's own name is
typically generated so that HTTPS works before a real certificate exists. `WINSRV.LAM.lan`
is such a certificate: internal name with the non-public `.lan` suffix, no SAN, no chain.
It is still exposed because the Let's Encrypt binding was added next to the default binding
instead of replacing it. Beyond causing the failure, it leaks the internal machine name and
is a negative reputation signal.

### 4.3. DNS, Quad9, and NXDOMAIN

Before connecting, a phone asks a DNS resolver to turn the name into an IP address. The
resolver is chosen by the network or by the phone's settings.

Quad9 is a public resolver run by a Swiss non-profit at 9.9.9.9. It refuses to resolve
domains that appear on the threat feeds it aggregates. Instead of an address it returns
NXDOMAIN, the status code meaning "this name does not exist", which is the same answer a
typo would get. It chooses NXDOMAIN rather than a fake address because a fake address would
break DNSSEC and require Quad9 to receive the blocked traffic, and rather than silence or a
server error because those make clients retry or switch resolver.

To distinguish a block from a genuinely missing name, Quad9 attaches Extended DNS Error
code 17, "Filtered". Most software ignores it, so users just see "host not found", but
`dig` displays it and it is the proof that the response is a policy decision.

A user behind Quad9 or a similar DNS filter sees a host lookup failure rather than a
handshake error. Both are symptoms of the same cause, the domain's reputation.

## 5. Impact on the app

All four endpoints share the host, the IP and port, the IIS binding, and the domain
reputation, so all of them fail together on an affected device. The tile layer uses
flutter_map's NetworkTileProvider, which relies on the same Dart HTTP stack.

| Endpoint     | Before the app fix                                  | After the app fix                          |
|--------------|-----------------------------------------------------|--------------------------------------------|
| Categories   | Uncaught exception, app stuck on an error screen    | Cached or embedded categories are used     |
| Spot lookup  | Uncaught exception                                  | Treated as "no connection"                 |
| Map tiles    | Grey tiles                                          | Grey tiles (unchanged)                     |
| Routing      | Error already caught, no route drawn                | Unchanged                                  |

## 6. Fixes

### Before you start

On the Windows server, in an elevated PowerShell, record the current state:

```powershell
netsh http show sslcert
Get-ChildItem Cert:\LocalMachine\My | Format-Table Subject, NotAfter, Thumbprint, FriendlyName
```

The first command lists every HTTPS binding. Expect an entry `IP:port : 0.0.0.0:443`, the
catch-all currently carrying `WINSRV.LAM.lan`, and an entry
`Hostname:port : event.is-very-good.org:443` carrying Let's Encrypt. Each shows a
40-character certificate hash.

The second command lists installed certificates. Find `CN=event.is-very-good.org` with the
latest expiry (24 November 2026 at the time of writing), note its thumbprint, and confirm it
matches the hostname binding. If several Let's Encrypt certificates exist, use only the
newest. Keep the whole output: it is the rollback information.

### IIS Manager

1. Open IIS Manager (`inetmgr`).
2. Expand the server node, then Sites.
3. Select a site and click Bindings in the Actions pane.
4. Find the row of type `https`, port 443, with an **empty** Host Name. It may be on
   Default Web Site rather than on the application's site; check every site.
5. Select it and click Edit.
6. Keep IP address on All Unassigned, port 443, Host name empty, and leave
   "Require Server Name Indication" **unchecked**. A catch-all must not require SNI.
7. In the SSL certificate dropdown, pick the Let's Encrypt certificate. It is listed by
   friendly name and contains `event.is-very-good.org`, often prefixed by the renewal
   tool's tag such as `[Manual]` or `[Certify]`. Use View to compare the thumbprint.
8. Click OK. If IIS warns that the certificate is already used by another binding, answer
   Yes.
9. Close the dialog. No restart is needed; new connections use the new certificate at once.

Do **not** delete the catch-all binding instead of editing it. Without it, a client whose
SNI does not match receives a TLS alert and a reset connection, which is still a failure.

### Making it survive renewal

Let's Encrypt certificates last 90 days. The renewal tool installs a new certificate with
a new thumbprint and updates bindings, but whether it updates the catch-all depends on the
tool:

- **win-acme** updates every binding that used the previous thumbprint, so the catch-all
  follows renewals once it points at the Let's Encrypt certificate.
- **Certify The Web** by default updates bindings whose hostname matches. In the managed
  certificate's Deployment settings, choose the mode that updates all bindings using the
  previous certificate, or add the blank hostname explicitly.
- **A custom script** must re-run the `netsh http add sslcert` line with the new
  thumbprint.

Force a renewal test right after the change (`wacs.exe --renew --force` for win-acme, the
Test / Request Certificate buttons in Certify The Web) and check with
`netsh http show sslcert` that both bindings show the same new hash. If they diverge, the
catch-all would silently revert to an expired certificate around 24 November 2026 and the
error would come back.

### Server side: domain reputation

Quad9 and most vendors accept delisting requests, but each list is separate and a domain
that keeps the same characteristics tends to be re-listed. The durable fix is to serve the
backend from a domain that does not trip the heuristics, ideally on a hosting-provider IP.
Fixing the default binding (6.3) removes one of the signals in any case.

## 7. Verification

### 7.1. Reproducing the failure from a Linux machine

Ordinary clients always send SNI, so `curl` or a browser cannot reproduce the problem.
`openssl s_client` lets the SNI and the verified hostname be controlled separately. The
script `sni-test.sh` at the project root runs three cases. It resolves the address at run
time because the residential IP is dynamic:

```bash
bash sni-test.sh
```

| Test | SNI sent            | Simulates                              | Before fix | After fix |
|------|---------------------|----------------------------------------|------------|-----------|
| 1    | none                | phone reaching the catch-all binding   | fails      | passes    |
| 2    | `foo.example.com`   | middlebox forwarding another name      | fails      | passes    |
| 3    | correct hostname    | control                                | passes     | passes    |

Output observed before the fix on 13 September 2026:

```
=== 1. no SNI ===
verify error:num=18:self-signed certificate
Verify return code: 18 (self-signed certificate)
exit=1

=== 2. wrong SNI ===
verify error:num=18:self-signed certificate
Verify return code: 18 (self-signed certificate)
exit=1

=== 3. correct SNI ===
subject=CN=event.is-very-good.org
Verify return code: 0 (ok)
exit=0
```

OpenSSL reports the self-signed issuer first, whereas Dart reports the hostname first. Same
certificate, same cause, different message.

Expected output after the fix: all three tests print `subject=CN=event.is-very-good.org`,
`Verify return code: 0 (ok)` and `exit=0`. If test 1 passes but test 2 fails, another
binding with an explicit IP still exists; re-run `netsh http show sslcert`.

If the script aborts with "DNS lookup returned nothing", the machine's resolver filters the
domain. Force a resolver with `dig +short A event.is-very-good.org @8.8.8.8` to obtain the
address.

### 7.2. Checking from an affected phone

1. Look up the current address: `dig +short A event.is-very-good.org`.
2. In Chrome on the phone, open `https://<that address>/`. Chrome sends no SNI for an IP,
   so it receives whatever the catch-all binding serves.
3. Chrome shows a certificate warning in both cases because no certificate names the IP.
   Tap the warning and view the certificate. Before the fix it reads `WINSRV.LAM.lan`;
   after the fix it reads `event.is-very-good.org`.
4. Also open `https://event.is-very-good.org/brocvation/api/brocplan/point-of-interests`.
   If it still fails and the certificate shown is neither of the two names above, the
   connection is being intercepted and the domain reputation (6.4) is the remaining cause.

If the venue network can be reached, repeat test 1 from a machine on that LAN against the
server's private address to cover scenario 2 of section 3.3.
