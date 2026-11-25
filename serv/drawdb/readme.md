# drawdb

Database diagram editor and SQL generator, runs entirely in the browser.

## Security

drawdb has no login of its own configured here. Optionally put it behind
Tinyauth instead, set `DRAWDB_TINYAUTH` in this host's
`.env` (Override section) to `true`, e.g. `DRAWDB_TINYAUTH=true`, then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
