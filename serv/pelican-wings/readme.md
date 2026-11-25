# Pelican Wings

The node of Pelican, it runs the game servers as Docker containers and the Panel controls it.
Needs a Panel, see `serv/pelican`.
Same setup as `serv/pterodactyl-wings`, only the paths and names change.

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

The Panel writes the same two problems as Pterodactyl, see `serv/pterodactyl-wings/readme.md`.

- `api.port` must be `8080`, and `api.ssl.enabled` stays `false`.
- Add a `docker.network` block with a subnet no other network uses.

Restart with `docker restart pelican-wings` after any change to the file.

## Notes

- It holds the Docker socket, anyone who controls it controls the host.
- Do not run it with `pterodactyl-wings` on the same host unless their ports and subnets differ.
- The Panel's backups land under `/var/lib/pelican/backups`, `task/data-backup.sh` copies the last day's into `data/backup`.
- The image is pinned by tag, `ghcr.io` refused an anonymous lookup, so its digest was not resolved.
