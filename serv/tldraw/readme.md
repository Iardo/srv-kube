# tldraw

Self-hosted whiteboard / sync server.

## Security

tldraw has no login of its own configured here, anyone who reaches it can
read and write every room. Optionally put it behind Caddy's own basic
auth instead, set `TLDRAW_CADDY_AUTH_USER` in this host's `.env`
(Override section) to a username of your choice, e.g.
`TLDRAW_CADDY_AUTH_USER=admin`, then redeploy.

The password ends up generated in `.env-secrets.local` as
`TLDRAW_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.
