# Webcheck

Website analysis tool, DNS, headers, certificates and other checks against
any URL you give it.

## Security

Webcheck has no login of its own, anyone who reaches it can run scans
through your instance. Optionally put it behind Caddy's own basic auth
instead, set `WEBCHECK_CADDY_AUTH_USER` in this host's `.env` (Override
section) to a username of your choice, e.g. `WEBCHECK_CADDY_AUTH_USER=admin`,
then redeploy.

The password ends up generated in `.env-secrets.local` as
`WEBCHECK_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.
