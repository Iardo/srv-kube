# Speedtest Tracker

Scheduled internet speed test dashboard.

## Security

Upstream's `AUTH` env var defaults to `false` and isn't set here, so the
dashboard has no login at all as configured. Optionally put it behind
Tinyauth instead, set `SPEEDTEST_TRACKER_TINYAUTH`
in this host's `.env` (Override section) to `true`, e.g. `SPEEDTEST_TRACKER_TINYAUTH=true`, then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
