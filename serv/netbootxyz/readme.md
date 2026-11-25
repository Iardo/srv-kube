# netbootxyz

PXE network boot menu, web UI for managing boot entries plus the asset
server and TFTP server PXE clients actually boot from.

## Security

netbootxyz's web UI has no login of its own configured here. Optionally
put it behind Tinyauth instead, set
`NETBOOTXYZ_TINYAUTH` in this host's `.env` (Override section) to
`true`, e.g. `NETBOOTXYZ_TINYAUTH=true`, then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
