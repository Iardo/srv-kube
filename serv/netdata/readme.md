# Netdata

Real-time system and infrastructure monitoring dashboard.

## Security

Netdata has no login of its own. Optionally put it behind Tinyauth instead, set `NETDATA_TINYAUTH` in this host's `.env`
(Override section) to `true`, e.g. `NETDATA_TINYAUTH=true`, then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
