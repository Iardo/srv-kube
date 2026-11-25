# Pelican Wings

The node of Pelican, it runs the game servers as Docker containers and the Panel controls it.
Needs a Panel, see `serv/pelican`.

## Setup

1. Add a DNS record for the node's domain, like `wings-pelican.<domain>`, pointing to this machine.
2. Add a manual route for it in the host's `caddyfile`, above the `# Services` line.
   ```
   wings-pelican.<domain> {
   	reverse_proxy host.docker.internal:<PELICAN_WINGS_API>
   }
   ```
3. Create the node in the Panel, behind a proxy, daemon port `443`, SFTP port `PELICAN_WINGS_SFTP`.
4. Put the node's configuration YAML at `/etc/pelican/config.yml` on this machine.
5. Apply the fixes below, then redeploy, `pelican-wings` keeps restarting until that file exists.

## Fixes to the node's config.yml

The Panel writes a config with two problems, and writes it again if you copy it a second time.

- `api.port` must be `8080`, and `api.ssl.enabled` stays `false`.
- Add a `docker.network` block with a subnet no other network uses.
  - The default `172.18.0.0/16` collides with another stack's network, and Wings dies with `Pool overlaps with other one on this address space`.
  - Pick one outside Docker's automatic pools (`172.17.0.0/16` to `172.31.0.0/16`, then `192.168.0.0/16`).

Restart with `docker restart pelican-wings` after any change to the file.

## Notes

- It holds the Docker socket, anyone who controls it controls the host.
- Do not run it with `pterodactyl-wings` on the same host unless their ports and subnets differ.
- The Panel's own backups are not used.
- `task/data-backup.sh` archives `/var/lib/pelican/volumes`, the game servers' files, into `data/backup`.
- Paths to skip go in `host/<host>/pelican-wings/backup-exclude.txt`, one tar pattern per line.
- Servers that are running while it archives can leave a file half written.
- The image moved from `ghcr.io/pelican-dev` to `ghcr.io/pelican`, the old path no longer gets updates.
