# Marquez

Data lineage and metadata service, an OpenLineage backend with its own web
UI.

## Security

Marquez has no login of its own. Optionally put it behind `tinyauth`
instead, set `MARQUEZ_TINYAUTH` in this host's `.env`
(Override section) to `true`, e.g. `MARQUEZ_TINYAUTH=true`, then redeploy. See `serv/caddy/readme.md`
for how this mechanism works.
