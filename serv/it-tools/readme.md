# it-tools

Collection of handy developer tools, a static Vue SPA with no backend or
database, all state lives in the browser's own localStorage.

## Security

it-tools has no login of its own configured here. Optionally put it
behind Caddy's own basic auth instead, set `IT_TOOLS_CADDY_AUTH_USER` in
this host's `.env` (Override section) to a username of your choice, e.g.
`IT_TOOLS_CADDY_AUTH_USER=admin`, then redeploy.

The password ends up generated in `.env-secrets.local` as
`IT_TOOLS_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.
