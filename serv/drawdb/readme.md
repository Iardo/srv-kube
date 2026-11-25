# drawdb

Database diagram editor and SQL generator, runs entirely in the browser.

## Security

drawdb has no login of its own configured here. Optionally put it behind
Caddy's own basic auth instead, set `DRAWDB_CADDY_AUTH_USER` in this host's
`.env` (Override section) to a username of your choice, e.g.
`DRAWDB_CADDY_AUTH_USER=admin`, then redeploy.

The password ends up generated in `.env-secrets.local` as
`DRAWDB_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.
