# Marquez

Data lineage and metadata service, an OpenLineage backend with its own web
UI.

## Security

Marquez has no login of its own. Optionally put it behind Caddy's own
basic auth instead, set `MARQUEZ_CADDY_AUTH_USER` in this host's `.env`
(Override section) to a username of your choice, e.g.
`MARQUEZ_CADDY_AUTH_USER=admin`, then redeploy.

The password ends up generated in `.env-secrets.local` as
`MARQUEZ_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.
