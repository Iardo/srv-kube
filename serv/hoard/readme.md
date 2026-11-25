# Hoard

Versioned game save backup and sync, auto-detects 20,000+ games.
Only the server runs here, every device you play on needs the Hoard app or CLI.

## First login

The admin is created on the first start with `HOARD_ADMIN_USER` and `HOARD_ADMIN_PASS`,
both in this host's `.env-secrets.local`.

The device token is printed once in the log:
```
docker logs hoard-server
```
In the app's onboarding pick **Self-Host**, then give it this service's address and that token.
More devices later: open the web panel, **Users**, *New token*.

## Notes

- The compose sets `server.trusted_proxies` to loopback and Docker's private range, so a proxy on the same host is trusted.
  - Without it, every client behind the proxy counts as one for the login throttle and the rate limit.
  - It overrides the value in `config.toml`, inside the `hoard-config` volume.
- Only the backup and sync is used here, the launcher features of the app are optional.
- Saves of every version are kept, the data volume only grows, mind the disk.
- Young project, check its releases before updating.
