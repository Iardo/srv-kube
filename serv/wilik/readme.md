# Wilik

Wishlist app, visitors can claim items without an account.

## Security: claim the admin account before going public

On first start the backend prints a one-time setup link, valid for 7 days,
whoever opens it first becomes the admin:
```
docker logs wilik-backend
```
Open `/setup/<token>` from that output yourself, before this service's subdomain
is made publicly reachable through Caddy.
To get a new link:
```
docker exec wilik-backend flask setup-link
```
