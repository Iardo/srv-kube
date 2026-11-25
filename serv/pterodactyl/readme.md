# Pterodactyl

Game server management panel, users create and control game servers from the browser.
This is only the Panel, the servers run on a node with `serv/pterodactyl-wings`,
which can be on the same host or on another one.

## First admin

Nothing creates the first account, run this once after the first deploy:
```
docker exec -it pterodactyl-panel php artisan p:user:make
```
Do it before this service's subdomain is made publicly reachable through Caddy.

## Add a node

1. In the Panel: **Admin**, **Locations**, create one, then **Nodes**, create one.
   Use the public name of the machine running Wings, and `behind proxy` off unless a proxy fronts Wings.
2. Open the node's **Configuration** tab, copy the YAML.
3. Save it as `/etc/pterodactyl/config.yml` on the Wings machine, see `serv/pterodactyl-wings/readme.md`.
4. Add allocations (IP and port ranges) to the node, game servers use those ports.

## Notes

- Pterodactyl v2 is announced but not released, this is v1.x.
- Emails are not set up, password resets and notifications will not arrive.
  Set the `MAIL_*` variables on `pterodactyl-panel` to use an SMTP server.
- `APP_KEY` encrypts stored secrets, losing it makes the database unreadable, keep it in the backup.
- Lets Encrypt is left off on purpose, Caddy ends TLS.
