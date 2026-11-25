# Webcheck

Website analysis tool, DNS, headers, certificates and other checks against
any URL you give it.

## Security

Webcheck has no login of its own, anyone who reaches it can run scans
through your instance. Optionally put it behind Tinyauth
instead, set `WEBCHECK_TINYAUTH` in this host's `.env` (Override
section) to `true`, e.g. `WEBCHECK_TINYAUTH=true`,
then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
