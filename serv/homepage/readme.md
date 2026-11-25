# homepage

Dashboard aggregating widgets/links for other services, reads the Docker
socket read-only to show container status.

## Security

homepage has no login of its own configured here. Optionally put it
behind Tinyauth instead, set `HOMEPAGE_TINYAUTH` in
this host's `.env` (Override section) to `true`, e.g. `HOMEPAGE_TINYAUTH=true`, then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
