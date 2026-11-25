# Caddy

Reverse proxy. `source/caddy.py` auto-generates one route per included
service that has a `web-http`/`web-https` port, see the root readme's
"Wildcard Domains (Caddy)" section for the basics.

## Optional: basic auth in front of a service

Some services have no real login of their own. For those, this host can put
Caddy's own `basic_auth` in front of the route, on top of whatever auth (if
any) the service itself has.

Set `<SERVICE>_CADDY_AUTH_USER` in this host's `.env` (Override section),
e.g. `COMFYUI_CADDY_AUTH_USER=admin`. Re-run `init.py` (or redeploy through
Komodo) to regenerate `caddyfile`, which then wraps that route in
`basic_auth`.

The password is a generated secret, `<SERVICE>_CADDY_AUTH_PASSWORD` in
`.env-secrets.local`, same as any other secret in this repo. A second,
related secret, `<SERVICE>_CADDY_AUTH_HASH`, holds a bcrypt hash of that
same password, computed once by `utils/task/task-fill-secrets.sh` (it
shells out to `caddy hash-password` for this, needs Docker on the host
running that script). Only the service's own `readme.md` needs to mention
which services actually have this wired, this file just documents the
mechanism.

Only `<SERVICE>_CADDY_AUTH_HASH` (the hash, not the plaintext password) ends
up written into `caddyfile`, which is committed to git. A bcrypt hash resists
offline cracking well enough that committing it is an accepted tradeoff
here, same spirit as this repo already pinning images by digest instead of
floating tags, a deliberate, reviewed choice, not an afterthought.

### Why this is safe from `caddy-ui`

`caddy-ui` (`caddy-ui-backend`/`caddy-ui-frontend`) can only reconstruct a
route from its own simplified form (domain, upstream) for a route it
created itself through its own API, tracked by a Caddy `@id` it assigns at
creation time. Every route here comes from `source/caddy.py` instead, with
no `@id`, so `caddy-ui` only ever offers a raw-text edit for it, never a
reconstruction that could silently drop the `basic_auth` block. Deleting a
route through `caddy-ui` still removes the whole block cleanly, `basic_auth`
included, that's expected.
