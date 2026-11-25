# Transmission

BitTorrent client with a web UI and RPC API.

## Security

Transmission has no login configured here, anyone who reaches it can add
or remove torrents. Optionally put it behind Caddy's own basic auth
instead, set `TRANSMISSION_CADDY_AUTH_USER` in this host's `.env`
(Override section) to a username of your choice, e.g.
`TRANSMISSION_CADDY_AUTH_USER=admin`, then redeploy.

This protects the whole route, including its RPC API, so a remote-control
app (phone, another script) needs that same username and password set on
its own connection settings too, not just a browser session.

The password ends up generated in `.env-secrets.local` as
`TRANSMISSION_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.
