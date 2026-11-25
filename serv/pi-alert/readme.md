# Pi-Alert (NetAlertX)

LAN device/network monitor. Runs on host networking, see the compose file's own
notes for why.

## Security: enable password protection after first deploy

No login by default. The password setting lives in NetAlertX's own `app.conf`,
not something this repo's env-var secret system can set at deploy time,
confirmed that `APP_CONF_OVERRIDE` doesn't reach this particular setting,
the login gate reads `app.conf` directly.

After first deploy, in the web UI:
1. Go to Settings.
2. Enable password protection.
3. Set a real password, the shipped default is `123456`, change it immediately.

Until this is done, anyone who reaches the URL sees your full device/network
inventory with no credential required.
