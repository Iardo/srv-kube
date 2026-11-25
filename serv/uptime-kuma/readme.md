# Uptime Kuma

Uptime monitoring dashboard.

## Security: claim the admin account before going public

The first account created through the setup wizard becomes the admin,
whoever opens the URL first gets it. Confirmed against current upstream
docs/issues, there's no env var or CLI way to pre-seed this account.

Complete the setup wizard yourself right after first deploy, before this
service's subdomain is made publicly reachable through Caddy. Until then,
reach it over an SSH tunnel to its own port instead:
```
ssh -L 3001:127.0.0.1:<UPTIME_KUMA_WEB_HTTP> <host>
```
Then open `http://localhost:3001` and finish the wizard there.
