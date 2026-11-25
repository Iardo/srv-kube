---
name: local-ssh
description: How to write commands the user runs by hand on a VPS over SSH.
---

# Local SSH

- The user runs these commands by hand on each VPS, Claude Code has no access to them, give them as a plain fenced code block in the chat

## General Rules

- A path under `serv/` is reached with `../../serv/`, a path in the host's own folder is just its name
- Always write commands to run from the host's own folder, never from the repo root
  - Do not add a `cd /etc/srv-kube` step, and do not prefix paths with `host/<host>/`
  - Every VPS shell opens at `/etc/srv-kube/host/<host>`, e.g. `/etc/srv-kube/host/iardo-vps-iardoo`
  - Example: `-f komodo-dpl.yml --env-file .env`, not `-f host/iardo-vps-iardoo/komodo-dpl.yml --env-file host/iardo-vps-iardoo/.env`
- Check this before sending any command that has a relative path, a wrong base folder fails with `couldn't find env file`

## Specialized Rules

### Docker Compose

- Komodo's own command, shown in its "Compose Up" log, runs from `/etc/srv-kube` with `host/<host>/` paths, it can't be pasted as is
  - Drop the `host/<host>/` prefix from every path
  - Prefix every `serv/` path with `../../`
  - Take the `--env-file` list from that host's `komodo-stk.toml`, under `additional_env_files`
- Name the project after the host folder with `-p <host>`
  - Example: `docker compose -p iardo-vps-iardoo -f komodo-dpl.yml --env-file .env --env-file .env-secrets --env-file .env-secrets.local --env-file ../../serv/actual/.env up -d --no-deps --force-recreate <service>`
- Use `--no-deps` when recreating a single service, so the rest of the stack is left alone
