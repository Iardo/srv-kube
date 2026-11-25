# Transmission

BitTorrent client with a web UI and RPC API.

## Security

Transmission has no login configured here, anyone who reaches it can add
or remove torrents. Optionally put it behind Tinyauth
instead, set `TRANSMISSION_TINYAUTH` in this host's `.env`
(Override section) to `true`, e.g. `TRANSMISSION_TINYAUTH=true`, then redeploy.

This protects the whole route, including its RPC API, and Tinyauth is a login page with a cookie.
The browser works, a remote-control app (phone, another script) cannot pass it.
- Those apps must use the published port, `TRANSMISSION_WEB_HTTP`, over the LAN or a VPN, never the public domain.
- That port has no login here, Transmission's own RPC login (`rpc-authentication-required` in `conf/settings.json`) is not set.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
