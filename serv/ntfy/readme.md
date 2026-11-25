# ntfy

Push notification service, publish and subscribe to topics over plain HTTP.

## Security

ntfy has no login of its own configured here. Optionally put it behind
Caddy's own basic auth instead, set `NTFY_CADDY_AUTH_USER` in this host's
`.env` (Override section) to a username of your choice, e.g.
`NTFY_CADDY_AUTH_USER=admin`, then redeploy.

This protects the whole route, publishing and subscribing included, so
every client (script, app, `curl`) needs to send that same username and
password on every request from then on, not just whoever opens it in a
browser.

The password ends up generated in `.env-secrets.local` as
`NTFY_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.
