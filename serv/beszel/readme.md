# Beszel: Setup

Lightweight server/container monitoring: a Hub (the web UI) and an Agent (reports
metrics back to it). This folder's `docker-compose.yml` runs both, with the Agent
watching the same host the Hub itself runs on, over a shared unix socket instead of
the network:

```text
                 beszel-web (Hub)
                  │              ▲
                  │ ./socket     │ reads metrics
                  ▼              │
             beszel.sock ────────┘
                  ▲
                  │ LISTEN=/beszel_socket/beszel.sock
                  │
              beszel-agent
                  │
                  ▼
     /var/run/docker.sock (ro)
          │           │           │
          ▼           ▼           ▼
       Stack 1     Stack 2     Stack 3
```

## Security: claim the admin account before going public

The first account created through the Hub's web UI (step 2 below) becomes
the admin, whoever opens the URL first gets it. There's no env var to
pre-seed this account. Complete that step yourself right after first
deploy, before this service's subdomain is made publicly reachable through
Caddy. Until then, reach it over an SSH tunnel to its own port instead:
```
ssh -L 6001:127.0.0.1:<BESZEL_WEB_HTTP> <host>
```
Then open `http://localhost:6001` and finish setup there.

## Why this needs a 2-pass deploy

`beszel-agent` needs a `TOKEN` and a public `KEY` to authenticate to the Hub
(`BESZEL_AGENT_TOKEN` / `BESZEL_AGENT_KEY`). Unlike this repo's other secrets, these
can't be generated ahead of time with `openssl rand`: the Hub itself mints them, and
only once it's already running and you've asked it (via its web UI) to create them.
So:

1. **Deploy once** with the `changeme` dummy values. `beszel-web` comes up fine,
   `beszel-agent` starts but fails to authenticate, that's expected.
2. Open the Hub's web UI (`http://<host>:<BESZEL_WEB_HTTP>`, `6001` by this repo's
   port convention) and create the admin account on first visit.
3. Click **"Add System"** (top right). You get a dialog like this:

   ![Add System dialog](docs/add-system-dialog.png)

   Fill it in for the **socket** connection (not the network/token-only one the
   defaults suggest):
   - **Nombre / Name**: anything, e.g. this host's name.
   - **Servidor / IP**: literally `/beszel_socket/beszel.sock`, not an actual
     IP, that's the shared socket path from the diagram above.
   - **Puerto / Port**: leave the default (`45876`), unused in socket mode.
   - **Clave pública / Public Key** and **Token**: already generated for you,
     copy both.
4. On the VPS, put those two values into
   `/etc/srv-kube/host/<host-name>/.env-secrets.local`:
   ```
   BESZEL_AGENT_KEY=ssh-ed25519 AAAAC3Nza... (the full value from the dialog)
   BESZEL_AGENT_TOKEN=e39aa7b5-d2b6-43e7-... (the full value from the dialog)
   ```
5. **Deploy again** so `beszel-agent` picks up the real values and connects.
6. Back in that same "Add System" dialog (same Name/Server/Port as step 3), click
   **"Agregar Sistema" / "Add System"** again to finish pairing. It should turn
   green. If it turns red instead:
   ```bash
   docker logs beszel-agent --tail 50
   ```

## S.M.A.R.T. data

The Hub's S.M.A.R.T. tab stays empty unless `beszel-agent` can read the host's
disk(s) directly, which needs 3 things this folder's `docker-compose.yml` already
sets up:

- The agent's image uses the `-alpine` variant, the base image can't read
  S.M.A.R.T. data at all.
- `cap_add: SYS_RAWIO`/`SYS_ADMIN`, for SATA/NVMe access respectively.
- A `devices:` mapping of the host's disk into the container.

Only that last one is host-specific, since every VPS/machine can expose a
different disk name. Run `lsblk` on the host and use the base controller name
(not a partition), e.g. `sda` not `sda1`, `nvme0` not `nvme0n1`:
```
lsblk
```
Set it in that host's `.env` (Override section):
```
BESZEL_AGENT_DISK=sda
```
It defaults to `sda` if left unset, since that's what every VPS host so far
reports. A host with more than one disk to monitor needs its own extra
`devices:`/env var pair added to `docker-compose.yml`, this only wires up one.

A host where Docker runs inside a virtual machine, like Colima on macOS, has no host disk to map, the `devices:` entry fails with `no such file or directory`.
That host clears it in its own `komodo-override.yml` with `devices: !reset []`, and the agent then reports the virtual machine, not the machine itself.

A VPS can still show nothing on that tab even with all 3 things above in place,
if its disk is virtual rather than physical, like `QEMU HARDDISK`, where
`smartctl -i /dev/sda` returns `SMART support is: Unavailable - device lacks SMART capability`.
It can also show up as `beszel-agent` logging
`smartctl failed device=/dev/sda err="exit status 4"` on every poll, same
root cause, just a different error shape from the agent's side.
That's a limit of the hosting provider's hypervisor, not something fixable from this compose file or the agent's config.
Run that same `smartctl -i` command on the host, outside Docker,
to check whether a given VPS's disk can report S.M.A.R.T. data at all before expecting that tab to populate.

## Notes

- `beszel-agent` runs with `network_mode: host` (for accurate host-level stats like
  network throughput), but only ever serves the unix socket, never a TCP port, so
  there's nothing to open in the firewall for it.
- `/var/run/docker.sock` is mounted read-only, so the Hub also sees per-container
  stats for everything else running on that host, not just the host's own CPU/RAM.
- Monitoring a *different* host than the one running the Hub instead needs the
  network/token method (a real IP and `LISTEN=<port>`, not a socket path), see
  [beszel.dev/guide/agent-installation](https://beszel.dev/guide/agent-installation).
