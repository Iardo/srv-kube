# Quasar

Self-hosted cloud gaming, games run in containers on your GPU and play in a browser tab, nothing to install on the client.

> [!WARNING]
> Not mature yet, version 0.6 and a very small community.
> Good for testing and trying it out, do not rely on it for anything important.

## Host requirements

- Linux with a GPU, rootful Docker, not Docker Desktop or WSL.
- NVIDIA needs driver 610 or newer and the NVIDIA Container Toolkit, steps in upstream's NVIDIA setup page.
  AMD works through Vulkan Video, Intel is untested.
- The browser must reach the GPU host directly, game video goes over UDP and cannot go through Caddy.
  A default-deny firewall needs to allow that UDP range.

## First login

`QUASAR_HOST` is the name or address you type in the browser, set it in this host's `.env` (Override section), it defaults to `localhost` and the certificate is issued for it.
Open `https://<host>:<QUASAR_WEB_HTTPS>`, accept the self-signed certificate, and claim the admin
with the one-time token:
```
docker exec quasar-control-plane cat /run/quasar/setup-token
```

## Notes

- The stack only declares the seed, `quasar-recovery`, `quasar-postgres`, `quasar-control-plane`
  and `quasar-node-agent` are created and updated by it, a redeploy here does not touch them.
- Updates are done from the console, **Admin**, **Fleet**, **Releases**, not by changing the digests here.
- It holds the Docker socket, anyone who controls it controls the host.
- Keep one installation per machine, and do not run it next to Wolf or Sunshine on the same GPU for streaming.
- Saves and installed games live in `/var/lib/quasar`.

## Backup

`task/data-backup.sh` only dumps the Postgres database, the users, settings and the fleet.
It does not back up `/var/lib/quasar`, so saves and installed games are not in the backup and are lost with the host.
The restore drops every user database before loading the dump.
Upstream has no backup or restore documentation, so this procedure is our own.
It was tested on a local install, a marker table in the `quasar` database came back after the restore and the control plane started healthy.
