# aria2-pro

Aria2 download manager (`aria2-pro-server`) plus AriaNg, its web UI
(`aria2-pro-web`).

## Security

AriaNg has no login of its own configured here, it just talks to aria2's
RPC port with no RPC secret set. Optionally put the web UI behind Tinyauth instead, set `ARIA2_PRO_TINYAUTH` in this host's
`.env` (Override section) to `true`, e.g. `ARIA2_PRO_TINYAUTH=true`, then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
