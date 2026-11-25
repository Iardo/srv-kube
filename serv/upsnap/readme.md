# UpSnap

Wake-on-LAN dashboard.

## Security: claim the admin account before going public

The first account created through the setup wizard becomes the admin,
whoever opens the URL first gets it. There's no env var or CLI step in
this image that pre-seeds an account, confirmed by testing its documented
`superuser upsert` command directly, it silently starts the server instead
of creating anything.

Complete the setup wizard yourself right after first deploy, before this
service's subdomain is made publicly reachable through Caddy. Until then,
reach it over an SSH tunnel to its own port instead:
```
ssh -L 8090:127.0.0.1:<UPSNAP_WEB_HTTP> <host>
```
Then open `http://localhost:8090` and finish the wizard there.
