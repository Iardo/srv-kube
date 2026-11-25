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

- Behind Caddy, see `trusted_proxies` in `config.toml` (inside the `hoard-config` volume),
  otherwise every client counts as one for the login throttle.
- Saves of every version are kept, the data volume only grows, mind the disk.
- Young project, check its releases before updating.
