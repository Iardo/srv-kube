# homepage

Dashboard aggregating widgets/links for other services, reads the Docker
socket read-only to show container status.

## Security

homepage has no login of its own configured here. Optionally put it
behind Caddy's own basic auth instead, set `HOMEPAGE_CADDY_AUTH_USER` in
this host's `.env` (Override section) to a username of your choice, e.g.
`HOMEPAGE_CADDY_AUTH_USER=admin`, then redeploy.

The password ends up generated in `.env-secrets.local` as
`HOMEPAGE_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.
