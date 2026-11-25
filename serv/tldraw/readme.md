# tldraw

Self-hosted whiteboard / sync server.

## Security

tldraw has no login of its own configured here, anyone who reaches it can
read and write every room. Optionally put it behind Tinyauth instead, set `TLDRAW_TINYAUTH` in this host's `.env`
(Override section) to `true`, e.g. `TLDRAW_TINYAUTH=true`, then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
