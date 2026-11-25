---
name: local-komodo
description: How Komodo Core and Periphery connect, how a Server is named and reached, and how to diagnose a log flood.
---

# Local Komodo

- Core and Periphery run from `serv/komodo`, one Server per host is declared in `host/<name>/komodo-srv.toml`.

## General Rules

- Docker logs must be capped on every host that runs Komodo, with the `local` driver, `max-size` 50m and `max-file` 3, in `/etc/docker/daemon.json`.
  - Without a cap, one noisy container can fill `/`, and then Postgres aborts and loops.
- Every Server is inbound, Core dials Periphery at the `address` of its `komodo-srv.toml`, never the other way around.
  - Do not set `PERIPHERY_CORE_ADDRESS` or `PERIPHERY_CONNECT_AS` anywhere, they switch Periphery to outbound.
  - An outbound Periphery without onboarding key is rejected by Core and retries without pause.
- Periphery publishes its port `9120` on the host, the same port every Server of this repo uses.
- The `address` is a name served by the router DNS, never an IP and never an entry in the host's `/etc/hosts`.
  - A bare name can resolve to a public IP inside a container, because the search domain adds a wildcard public zone.
  - Check it from Core with `docker exec komodo-core getent ahostsv4 <name>`.
- The `address` starts with `https`, Periphery serves TLS and rejects plain `http`.
  - The Server has `insecure_tls` on, so the certificate does not need to be valid.
  - A `400` from `curl -sk <address>` run inside Core means Periphery answered, it expects a WebSocket.
- The first connection leaves a pending public key in the Server, approve it in the UI, only the first time.
- The `komodo-srv.toml` file only takes effect after a Resource Sync, editing the file does not change the Server.
  - The Resource Sync uses a Git Repo source (`iardo/srv-kube`, `main`, path `host`), so it reads `origin`, never a local clone
  - Do not add a scheduled Procedure to run it, it would fill the update log and only a push changes those files

## Specialized Rules

### Diagnosis

- A log flood shows as `/` at 100%, Postgres of Komodo aborting in a loop, and SELinux alerts about `systemd-coredump`.
  - Look at `sudo du -h --max-depth=1 /var/lib/docker/containers | sort -rh | head -n 5` before anything else.
  - Save `docker logs <name>` and one coredump before deleting, `docker system prune -a` removes the evidence.
- Count FerretDB reads per minute with `docker logs --since 1m komodo-ferretdb 2>&1 | grep -c '"command":"find"'`.
  - A healthy Komodo does a few per second, thousands per minute means a loop.
- To see what Core repeats, set `KOMODO_LOGGING_LEVEL=debug` in `serv/komodo/.env`, recreate `komodo-core` and remove the line afterwards.
  - A line like `Server <name> failed to onboard` repeated many times points to a Server that Core rejects.

## Bundled Periphery

- A host that runs `serv/komodo` has its stack `pre_deploy` executed inside the `komodo-periphery` container, not on the host
  - The official image has no `python3`, so `serv/komodo/periphery.dockerfile` adds it, anything in `pre_deploy` that needs a tool the image lacks goes there
  - A VPS with a native Periphery install runs `pre_deploy` on the host itself, so it already has whatever the host has
- `docs/samples/@host-sample` and `docs/samples/@host-test` are not under `host/`, so the Resource Sync never creates Servers or Stacks for them
- A host that runs `serv/komodo` keeps only Komodo in its `docker-compose.yml`, brought up by hand with `./start.py`, and its Komodo Stack deploys `komodo-dpl.yml`, like every VPS
  - Never put `komodo` in the file a Stack deploys, the Periphery running the deploy would recreate itself in the middle of it and die, leaving the Server unreachable
  - A change to `serv/komodo` (image, env, `periphery.dockerfile`) is applied on that host with `./start.py`, not with a Deploy

## macOS Periphery

- Periphery on macOS is the native `periphery-apple` binary run by a LaunchDaemon, the official install script needs systemd
  - The daemon sets `UserName` to the Docker owner, so it reaches the Colima socket, and `HOME`, which a daemon does not get by itself
  - `PERIPHERY_ROOT_DIRECTORY` must point into the user's home, the default `/etc/komodo` is not writable and Periphery crash-loops with `Permission denied` on `periphery.key`
  - `DOCKER_HOST` must point to the Colima socket, without it Periphery logs `Socket not found: /var/run/docker.sock` and every Stack shows `DOWN`
  - `PERIPHERY_PORT` is `9120`, as on every host, the binary defaults to `8120`
- A Stack on macOS clones into the user's home, `clone_path` and `run_directory` in that host's `komodo-stk.toml`, not into `/etc/srv-kube`
- Inbound mode with no keys configured showed no pending public key to approve, the connection was accepted anyway
- The generic steps are in `serv/komodo/readme.md`
