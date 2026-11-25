# aria2-pro

Aria2 download manager (`aria2-pro-server`) plus AriaNg, its web UI
(`aria2-pro-web`).

## Security

AriaNg has no login of its own configured here, it just talks to aria2's
RPC port with no RPC secret set. Optionally put the web UI behind Caddy's
own basic auth instead, set `ARIA2_PRO_CADDY_AUTH_USER` in this host's
`.env` (Override section) to a username of your choice, e.g.
`ARIA2_PRO_CADDY_AUTH_USER=admin`, then redeploy.

The password ends up generated in `.env-secrets.local` as
`ARIA2_PRO_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.
