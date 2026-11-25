# ha-fusion

Dashboard frontend for an existing Home Assistant instance (`HA_FUSION_HASS_URL`).

## Security

ha-fusion has no login of its own configured here. Optionally put it
behind Caddy's own basic auth instead, set `HA_FUSION_CADDY_AUTH_USER` in
this host's `.env` (Override section) to a username of your choice, e.g.
`HA_FUSION_CADDY_AUTH_USER=admin`, then redeploy.

The password ends up generated in `.env-secrets.local` as
`HA_FUSION_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.
