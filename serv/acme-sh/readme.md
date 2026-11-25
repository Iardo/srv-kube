# acme.sh

ACME client (Let's Encrypt), issues and renews TLS certificates as
files on disk, for software that doesn't speak ACME itself, a mail
server, or any other non-HTTP service that still needs a real
certificate.

Not a replacement for Caddy's own automatic HTTPS, that only covers
what Caddy itself reverse-proxies. This is for everything outside
that.

Uses the DNS-01 challenge against Cloudflare, so it works even for a
service with no port open to the internet. `ACME_SH_CF_TOKEN` just
needs an API token scoped to `Zone:DNS:Edit` on the zone being
validated.

## First-run setup

No certificate is issued automatically, `daemon` mode only renews
certs that already exist. Issue the first one by hand, on the host,
once the stack is up:

```
docker exec acme-sh --issue --dns dns_cf -d <domain>
```

The resulting cert/key end up under `/acme.sh/<domain>_ecc/` inside
the container (the `acme-sh-data` volume). Mount that path, or a
specific file from it, into whatever service needs the certificate.

## Notes

- `--reloadcmd '<command>'` can be added to the `--issue` command
  above, to restart or signal the consuming service automatically on
  renewal.
- A wildcard cert (`-d '*.<domain>'`) needs this same `--dns dns_cf`
  challenge, DNS-01 is the only challenge type that supports
  wildcards.
