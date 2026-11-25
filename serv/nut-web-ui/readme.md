# nut-web-ui

Web GUI for an existing NUT (Network UPS Tools) server elsewhere on the
network, `NUT_WEB_UI_UPSD_PASS` must match that server's `upsd.users`
password.

## Security

nut-web-ui has no login of its own configured here, only the `UPSD_PASS`
used to talk to the NUT server itself. Optionally put the web UI behind
Tinyauth instead, set `NUT_WEB_UI_TINYAUTH` in this
host's `.env` (Override section) to `true`, e.g. `NUT_WEB_UI_TINYAUTH=true`, then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
