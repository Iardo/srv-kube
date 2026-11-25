# sist2

File indexer/search tool. It has no config to generate, just a one-time manual setup.

## Before first deploy

Replace `./data-host` in `docker-compose.yml` with the real host path you want indexed, mounted read-only. Add more directories as extra volumes the same way.

## First-run setup

1. Open the panel at `http://<host>:<SIST2_PANEL>`. Never expose this port publicly, it has no login of its own.
2. Create a new index job pointing at `/host`, or whichever mount path you used, with the SQLite search backend (no separate database needed).
3. Run the job. Once it finishes, sist2-admin starts the real search frontend on port 4090 (`SIST2_WEB_HTTP`), the one safe to put behind Caddy.

## Security

The search frontend (`SIST2_WEB_HTTP`, the only port Caddy puts a route in
front of) has no login of its own configured here either. Optionally put
it behind Caddy's own basic auth instead, set `SIST2_CADDY_AUTH_USER` in
this host's `.env` (Override section) to a username of your choice, e.g.
`SIST2_CADDY_AUTH_USER=admin`, then redeploy.

The password ends up generated in `.env-secrets.local` as
`SIST2_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.

The admin panel (`SIST2_PANEL`) is not routed through Caddy at all here,
keep following the "First-run setup" note above and never expose it
publicly.
