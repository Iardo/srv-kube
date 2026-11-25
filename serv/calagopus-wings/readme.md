# Calagopus Wings

The node of Calagopus, a Rust rewrite of Wings, it runs the game servers as Docker containers.
Needs a Panel, see `serv/calagopus`.

## Setup

1. Add a DNS record for the node's domain, like `wings-calagopus.<domain>`, pointing to this machine.
2. Add a manual route for it in the host's `caddyfile`, above the `# Services` line.
   ```
   wings-calagopus.<domain> {
   	reverse_proxy host.docker.internal:<CALAGOPUS_WINGS_API>
   }
   ```
3. Start the container, with no `config.yml` it waits for pairing and prints a code, read it with `docker logs calagopus-wings`.
4. Create the node in the Panel in pairing mode, with the node's public address without a port and that code.
   - The Panel writes `/etc/calagopus-wings/config.yml` by itself.

## Notes

- It holds the Docker socket, anyone who controls it controls the host.
- It is a different program from the Pterodactyl one, its config file is not interchangeable.
- The Panel's own backups are not used.
- `task/data-backup.sh` archives `/var/lib/calagopus-wings/volumes`, the game servers' files, into `data/backup`.
- Paths to skip, like a game's own downloadable files, go in `host/<host>/calagopus-wings/backup-exclude.txt`, one tar pattern per line.
- Servers that are running while it archives can leave a file half written.
