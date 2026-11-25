# Caddy

Reverse proxy. `source/caddy.py` auto-generates one route per included
service that has a `web-http`/`web-https` port, see the root readme's
"Wildcard Domains (Caddy)" section for the basics.

## Firewall: services running with `network_mode: host`

Most services publish a port, so Docker routes Caddy's traffic to them and `ufw`
never sees it. A service with `network_mode: host` (e.g. `scrypted`, `netdata`,
`pi-alert`, `upsnap`) binds straight on the host instead, so Caddy reaches it
through `host.docker.internal` as normal incoming traffic, and `ufw`'s
`default deny incoming` drops it. Symptom: a 502 from Cloudflare, while
`curl localhost:<port>` on the host works fine and the container is healthy.

On a host with `ufw` active, allow only Caddy's own network to reach that port.
Caddy's network uses the fixed bridge name `br-caddy`, so the rule matches the interface,
not a subnet that Docker can change:

```bash
sudo ufw allow in on br-caddy to any port 23000 proto tcp # SCRYPTED_WEB_HTTP
```

- Use the port that service resolves to in that host's `.env`, one rule per service.
- Services that only publish a port (the usual case) need no rule.

## Optional: tinyauth in front of a service

Some services have no real login of their own. For those, this host can put
a login page (`serv/tinyauth`) in front of the route, on top of whatever
auth (if any) the service itself has.

Set `<SERVICE>_TINYAUTH=true` in this host's `.env` (Override section),
e.g. `COMFYUI_TINYAUTH=true`. Re-run `init.py` (or redeploy through
Komodo) to regenerate `caddyfile`, which then wraps that route in
`forward_auth`, pointing at this host's own `tinyauth` container. That
container has to be included on this host too (see `serv/tinyauth/readme.md`
for its own setup), `Caddy.build()` aborts instead of writing a route with
no protection at all if it isn't.

Only `<SERVICE>_TINYAUTH=true` protects a route, any other value or no
variable leaves it open. `tinyauth` itself
holds the one real, shared login (set up once in `serv/tinyauth`), not a
separate account per service. Only the service's own `readme.md` needs to
mention which services actually have this wired, this file just documents
the mechanism.

Unlike `basic_auth`'s own bcrypt hash, `tinyauth`'s port is the only thing
`caddyfile` needs to know, no secret of any kind ends up written into it.

### Why a host's own deploy rebuilds `caddyfile` too

A committed `caddyfile` only ever reflects whatever a developer's local
`.env-secrets.local` had at commit time, which can silently drift from a
host's own, real, already-deployed secrets. Rather than trust the committed
file to stay in sync by hand, a host's `pre_deploy` (`komodo-stk.toml`) runs
`utils/task/task-caddyfile-build.sh` right after `task-secrets-fill.sh`,
rebuilding `caddyfile` on the host itself from its own live
`.env-secrets.local`, before `task-container-restart-if-changed.sh` decides whether to
restart Caddy. This removes the drift at its source instead of only
detecting it after a login stops working.

### Why this replaced `basic_auth`

A route behind `basic_auth` used to also forward the raw
`Authorization: Basic ...` header to the upstream, which could confuse a
service that reads that same header for its own, unrelated auth (e.g.
expecting a `Bearer <token>`), this happened with Rill. `basic_auth` also
relied on Chrome correctly caching that header across requests, which turned
out unreliable behind Cloudflare's HTTP/2 connection coalescing, causing
random re-prompts even with the right password. `forward_auth` against
`tinyauth` has neither problem: it uses its own session cookie instead of
the `Authorization` header, so there's nothing to strip before the request
reaches the upstream, and nothing tied to how Chrome caches that header.

### Why this is safe from `caddy-ui`

`caddy-ui` (`caddy-ui-backend`/`caddy-ui-frontend`) can only reconstruct a
route from its own simplified form (domain, upstream) for a route it
created itself through its own API, tracked by a Caddy `@id` it assigns at
creation time. Every route here comes from `source/caddy.py` instead, with
no `@id`, so `caddy-ui` only ever offers a raw-text edit for it, never a
reconstruction that could silently drop the `forward_auth` block. Deleting a
route through `caddy-ui` still removes the whole block cleanly,
`forward_auth` included, that's expected.
