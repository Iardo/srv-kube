# Pterodactyl Wings

The node of Pterodactyl, it runs the game servers as Docker containers and the Panel controls it.
Needs a Panel, see `serv/pterodactyl`.

## Setup

1. Add a DNS record for the node's domain, like `wings.<domain>`, pointing to this machine.
2. Add a manual route for it in the host's `caddyfile`, above the `# Services` line.
   The generator rewrites everything below that line, and it only knows "web-http" ports.
   ```
   wings.<domain> {
   	reverse_proxy host.docker.internal:<PTERODACTYL_WINGS_API>
   }
   ```
3. Create the node in the Panel, see `serv/pterodactyl/readme.md`.
   - FQDN: `wings.<domain>`.
   - Communicate Over SSL: use SSL, and Behind Proxy: behind proxy.
   - Daemon Port: `443`, the port Caddy answers on, not `PTERODACTYL_WINGS_API`.
   - Daemon SFTP Port: `PTERODACTYL_WINGS_SFTP`.
   - Over-allocation: `0` for memory and disk.
4. Put the node's configuration YAML at `/etc/pterodactyl/config.yml` on this machine, then apply the two fixes below.
   ```
   sudo mkdir -p /etc/pterodactyl
   sudo vim /etc/pterodactyl/config.yml
   ```
5. Redeploy, `pterodactyl-wings` keeps restarting until that file exists.

## Fixes to the node's config.yml

The Panel generates this file with two problems, and generates it again if you copy it a second time.

- `api.port` must be `8080`.
  - The Panel writes `443`, but the compose publishes `PTERODACTYL_WINGS_API` to the container's `8080`.
  - `api.ssl.enabled` stays `false`, Caddy handles the certificate.
- It needs a `docker.network` block with a subnet no other network uses.
  - The default `172.18.0.0/16` collides with another stack's network and Wings dies with `Pool overlaps with other one on this address space`.
  - Pick one outside Docker's automatic pools (`172.17.0.0/16` to `172.31.0.0/16`, then `192.168.0.0/16`), so nothing else can take it.
  - List the used subnets with `docker network ls -q | xargs docker network inspect -f '{{.Name}} {{range .IPAM.Config}}{{.Subnet}}{{end}}'`.

Do them by hand, there is no script for it.
Changing the subnet of a node that already ran needs `docker stop pterodactyl-wings` and `docker network rm pterodactyl_nw` first, the network keeps the old one otherwise.

Restart with `docker restart pterodactyl-wings` after any change to the file.

## Notes

- It holds the Docker socket, anyone who controls it controls the host. Keep it on a machine meant for game servers.
- The game servers are not part of this stack, Wings creates and removes their containers.
- The game ports come from the allocations in the Panel, open them in the firewall.
- The Panel's own backups of a game server land under `/var/lib/pterodactyl/backups`.
- `task/data-backup.sh` copies the ones made in the last day into `data/backup`, so restic picks them up like any other service.
  - Schedule a daily backup in the Panel before the 03:00 run, and set a backup limit per server, they use the same disk as the games.
  - The game data itself is not copied, only the Panel's backups.
