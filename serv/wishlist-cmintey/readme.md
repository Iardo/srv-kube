# Wishlist

Shared wishlists for family and friends, one SQLite file, no database container.

## Security: claim the admin account before going public

The first user to sign up becomes the admin, whoever opens the URL first gets it.

Sign up yourself right after first deploy, before this service's subdomain is made
publicly reachable through Caddy. Until then, reach it over an SSH tunnel to its own port instead:
```
ssh -L 8080:127.0.0.1:<WISHLIST_CMINTEY_WEB_HTTP> <host>
```
