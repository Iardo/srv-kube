# Netdata

Real-time system and infrastructure monitoring dashboard.

## Security

Netdata has no login of its own. Optionally put it behind Caddy's own
basic auth instead, set `NETDATA_CADDY_AUTH_USER` in this host's `.env`
(Override section) to a username of your choice, e.g.
`NETDATA_CADDY_AUTH_USER=admin`, then redeploy.

The password ends up generated in `.env-secrets.local` as
`NETDATA_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.
