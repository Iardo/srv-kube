# it-tools

Collection of handy developer tools, a static Vue SPA with no backend or
database, all state lives in the browser's own localStorage.

## Security

it-tools has no login of its own configured here. Optionally put it
behind Tinyauth instead, set `IT_TOOLS_TINYAUTH` in
this host's `.env` (Override section) to `true`, e.g. `IT_TOOLS_TINYAUTH=true`, then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
