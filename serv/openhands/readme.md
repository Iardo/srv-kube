# OpenHands

AI coding agent platform, runs and executes code on your behalf through a
web UI.

## Security

OpenHands has no login of its own, anyone who reaches it can run arbitrary
code on this host. Optionally put it behind Caddy's own basic auth
instead, set `OPENHANDS_CADDY_AUTH_USER` in this host's `.env` (Override
section) to a username of your choice, e.g.
`OPENHANDS_CADDY_AUTH_USER=admin`, then redeploy.

The password ends up generated in `.env-secrets.local` as
`OPENHANDS_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.
