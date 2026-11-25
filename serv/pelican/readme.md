# Pelican

Game server management panel, a fork of Pterodactyl.
This is only the Panel, the servers run on a node with Pelican Wings.

## First admin

Open `https://<domain>/installer` once after the first deploy and follow the steps.
Do it before this service's subdomain is made publicly reachable through Caddy.

## Notes

- Uses SQLite inside `pelican-data`, switch to an external database from the installer if it grows.
- `pelican-data` holds the `.env` with the `APP_KEY`, losing it makes stored secrets unreadable, keep it in the backup.
- Emails are not set up, password resets and notifications will not arrive.
- The image moved from `ghcr.io/pelican-dev` to `ghcr.io/pelican`, the old path no longer gets updates.
