# Speedtest Tracker

Scheduled internet speed test dashboard.

## Security

Upstream's `AUTH` env var defaults to `false` and isn't set here, so the
dashboard has no login at all as configured. Optionally put it behind
Caddy's own basic auth instead, set `SPEEDTEST_TRACKER_CADDY_AUTH_USER`
in this host's `.env` (Override section) to a username of your choice,
e.g. `SPEEDTEST_TRACKER_CADDY_AUTH_USER=admin`, then redeploy.

The password ends up generated in `.env-secrets.local` as
`SPEEDTEST_TRACKER_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for
how this mechanism works.
