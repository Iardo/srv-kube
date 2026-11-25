# Jackett

Torrent/usenet indexer proxy, used by the *arr apps (Radarr, Sonarr) to
search indexers through one common API.

## Security

Jackett has no login of its own. Optionally put it behind Caddy's own
basic auth instead, set `JACKETT_CADDY_AUTH_USER` in this host's `.env`
(Override section) to a username of your choice, e.g.
`JACKETT_CADDY_AUTH_USER=admin`, then redeploy.

This protects the whole route, including its API, so any *arr app that
queries Jackett over this same public domain needs that username and
password added to its own indexer connection settings too. Querying it
over the internal `host.docker.internal` address from another service on
the same host stays unaffected either way.

The password ends up generated in `.env-secrets.local` as
`JACKETT_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.
