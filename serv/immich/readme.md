# Immich

Photo and video backup.

## Security: claim the admin account before going public

The first visitor to the web UI claims the admin account through the
registration form, whoever gets there first wins. There's no env var in
this image to pre-seed it.

Complete that registration yourself right after first deploy, before this
service's subdomain is made publicly reachable through Caddy. Until then,
reach it over an SSH tunnel to its own port instead:
```
ssh -L 5011:127.0.0.1:<IMMICH_WEB_HTTP> <host>
```
Then open `http://localhost:5011` and register there.
