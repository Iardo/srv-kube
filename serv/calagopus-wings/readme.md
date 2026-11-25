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
3. Create the node in the Panel and copy its configuration to `/etc/calagopus-wings/config.yml`.
4. Check that the API port in that file is `8080`, the compose publishes `CALAGOPUS_WINGS_API` to it.
5. Redeploy, `calagopus-wings` keeps restarting until that file exists.

## Notes

- It holds the Docker socket, anyone who controls it controls the host.
- It is a different program from the Pterodactyl one, its config file is not interchangeable.
- The Panel's backups land under `/var/lib/calagopus-wings/backups`, `task/data-backup.sh` copies the last day's into `data/backup`.
- The config format and backup file names were not verified against a running node.
