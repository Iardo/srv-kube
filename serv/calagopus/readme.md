# Calagopus

Game server management panel written in Rust, an alternative to Pterodactyl.
This is only the Panel, the servers run on a node with Calagopus Wings.

## First admin

Check the project docs for the command that creates the first user,
then run it once after the first deploy, inside `calagopus-panel`.
Do it before this service's subdomain is made publicly reachable through Caddy.

## Notes

- `APP_ENCRYPTION_KEY` encrypts stored secrets, losing it makes the database unreadable.
- The cache is a plain Redis with no volume, it only holds temporary data.
