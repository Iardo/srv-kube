# nut-web-ui

Web GUI for an existing NUT (Network UPS Tools) server elsewhere on the
network, `NUT_WEB_UI_UPSD_PASS` must match that server's `upsd.users`
password.

## Security

nut-web-ui has no login of its own configured here, only the `UPSD_PASS`
used to talk to the NUT server itself. Optionally put the web UI behind
Caddy's own basic auth instead, set `NUT_WEB_UI_CADDY_AUTH_USER` in this
host's `.env` (Override section) to a username of your choice, e.g.
`NUT_WEB_UI_CADDY_AUTH_USER=admin`, then redeploy.

The password ends up generated in `.env-secrets.local` as
`NUT_WEB_UI_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.
