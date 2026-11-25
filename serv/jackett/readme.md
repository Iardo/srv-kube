# Jackett

Torrent/usenet indexer proxy, used by the *arr apps (Radarr, Sonarr) to
search indexers through one common API.

## Security

Jackett has no login of its own. Optionally put it behind Tinyauth instead, set `JACKETT_TINYAUTH` in this host's `.env`
(Override section) to `true`, e.g. `JACKETT_TINYAUTH=true`, then redeploy.

This protects the whole route, including its API, and Tinyauth is a login page with a cookie.
An *arr app cannot pass it, so it must not query Jackett over the public domain.
- On the same host, point it at `host.docker.internal:<JACKETT_WEB_HTTP>`, that address skips Caddy and Tinyauth.
- From another machine, use a VPN, or leave `JACKETT_TINYAUTH` off, the API still asks for Jackett's own API key.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
