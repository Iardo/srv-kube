# Scrutiny: No Login

Scrutiny has no authentication mechanism at all, confirmed against its own
upstream docs and example compose file, neither carries any credential
or auth setting. A stale comment in this repo's `docker-compose.yml`
used to claim a fixed `admin`/`password12345` login, that was never real.

Anyone who reaches this service's URL gets full access, including the
drive data it collects. Keep it off the public internet, don't give it
a Caddy domain, reach it over a VPN or an SSH tunnel instead.
