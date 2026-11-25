# netbootxyz

PXE network boot menu, web UI for managing boot entries plus the asset
server and TFTP server PXE clients actually boot from.

## Security

netbootxyz's web UI has no login of its own configured here. Optionally
put it behind Caddy's own basic auth instead, set
`NETBOOTXYZ_CADDY_AUTH_USER` in this host's `.env` (Override section) to a
username of your choice, e.g. `NETBOOTXYZ_CADDY_AUTH_USER=admin`, then
redeploy.

The password ends up generated in `.env-secrets.local` as
`NETBOOTXYZ_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.
