# PriceBuddy

Price tracker, scrapes product pages through a headless browser (`pricebuddy-scraper`).

## First login

The first admin is seeded on an empty database from `PRICEBUDDY_ADMIN_EMAIL` and
`PRICEBUDDY_ADMIN_PASSWORD`, both generated in this host's `.env-secrets`.
The email is `admin@example.com`, the password is random.

## Notes

- `AFFILIATE_ENABLED` is off on purpose, upstream turns it on by default.
- `APP_KEY` is passed as an env var, upstream mounts a `.env` file for it instead.
