# ha-fusion

Dashboard frontend for an existing Home Assistant instance (`HA_FUSION_HASS_URL`).

## Security

ha-fusion has no login of its own configured here. Optionally put it
behind Tinyauth instead, set `HA_FUSION_TINYAUTH` in
this host's `.env` (Override section) to `true`, e.g. `HA_FUSION_TINYAUTH=true`, then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
