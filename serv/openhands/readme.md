# OpenHands

AI coding agent platform, runs and executes code on your behalf through a
web UI.

## Security

OpenHands has no login of its own, anyone who reaches it can run arbitrary
code on this host. Optionally put it behind Tinyauth
instead, set `OPENHANDS_TINYAUTH` in this host's `.env` (Override
section) to `true`, e.g. `OPENHANDS_TINYAUTH=true`, then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
