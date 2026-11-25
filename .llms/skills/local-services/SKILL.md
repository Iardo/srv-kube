---
name: local-services
description: Everything about how services are deployed across hosts.
---

# Local Services

- A "service" is a folder under `serv/<name>` holding that service's `docker-compose.yml`, `.env`, and any install/model scripts it needs
- `llamacpp` and `comfyui` are GPU-bound exceptions to the general include mechanism below, see Specialized Rules below for what makes them different

## General Rules

- A host under `host/<name>` picks which services it runs by listing them in its own `komodo-dpl.yml`, under `include:`, as `'${SERV:?}/<name>/${FILE:?}'`
  - `SERV` and `FILE` come from that host's `.env` (`SERV=../../serv/`, `FILE=docker-compose.yml`), so the include always resolves to `serv/<name>/docker-compose.yml`
  - Komodo merges every included compose file into that host's one stack, deployed together as `host/<name>/docker-compose.yml` (itself just `include: [...]`, see `komodo-dpl.yml`'s own leading comment)
  - Running `init.py --host <name>` after editing `komodo-dpl.yml` regenerates that host's `.env` (ports) and `.env-secrets` (per-service secrets) sections to match the new include list, they are auto-generated, not hand-edited
- Whenever a service is added anywhere (a brand new `serv/<name>` folder, or an existing one added to a host's `komodo-dpl.yml` for the first time), check whether it needs a `task/` subfolder before considering the add done, don't just check whether one already exists
  - A new service has no `task/` folder yet by definition, that is not the same as not needing one, analyze it the same way an existing service with one was analyzed: does it bind-mount a host folder the container writes to, and does the container run as a non-root, fixed UID/GID (`user:` set, or baked into the image, like wger's hardcoded 1000:1000)? If so, Docker will auto-create that missing bind-mount source as root on first `up`, and the container's own user can't write to it
  - When that's the case, create `task-gen-directories.sh` / `task-set-permissions.sh` (or `task-set-initial-files.sh`, see `serv/ntfy`) under that service's own `task/` folder, copying the pattern from an existing service with the same shape (`serv/actual`, `serv/linkace`, `serv/wger`), don't invent a new shape
  - A service that needs this but doesn't get it fails silently or misleadingly on first boot, not at deploy time, e.g. `wger-web` ran `collectstatic` into a root-owned directory and swallowed the `PermissionError`, serving the site with no CSS and no obvious error in `docker compose up` output
  - Wire every script under that service's `task/` folder into the host's `komodo-stk.toml`, under `pre_deploy.command`, in the same alphabetical-by-service block style as the existing entries there; `docs/samples/@host-sample/komodo-stk.toml` keeps one copy of this wiring for every service in the repo that needs it, treat it as the reference/checklist and keep it in sync too, not just the one host actually being edited
  - This has been missed more than once already, forgetting it is a recurring failure mode for this repo specifically, not a one-off
- Whenever a service is added anywhere, check whether any of its containers is a migration/seed/init job that's expected to run once and exit `0` (e.g. `dozzle-init` writing `users.yml` then exiting, `infisical-migration` running database migrations), not a long-running process
  - Komodo's stack-level health check treats any exited container as unhealthy by default, it has no concept of "exited on purpose", so a one-shot job that worked correctly still flips the whole stack to `UNHEALTHY`
  - When that's the case, add that container's `container_name` to the host's `komodo-stk.toml`, under `[stack.config]`'s `ignore_services`, alongside any existing entries there, see `host/iardo-vps-iardoo/komodo-stk.toml` or `host/iardo-vps-iardodev/komodo-stk.toml` for the pattern
  - A `komodo-stk.toml` change like this only takes effect once Komodo actually re-reads the file, a plain "Deploy" of the stack is not enough, it needs a Resource Sync (or the stack config re-edited by hand in the UI) first
  - This is a per-host list, not a per-service one, adding the service to a second host means adding its one-shot container name to that host's own `ignore_services` too, it does not carry over automatically

- Whenever a service is added anywhere, check whether it holds data worth backing up, and if so give it a `task/data-backup.sh`
  - Start it with `task-container-exists.sh <container>` and `|| exit 0`, copying `serv/hoard` or `serv/mumble`, so it skips quietly on a host where it isn't deployed
  - `backup.py --host <host>` only runs the services listed in that host's `komodo-dpl.yml`, so the include list is what decides what gets backed up
  - Every `backup-restic-<host>.yaml` DAG under `host/iardo-vps-iardolive/dagu/dags/backup/` must call `python3 backup.py --host <host>`, never a bare `python3 backup.py`, a bare call walks every folder in `serv/` and logs services that don't exist on that host
  - A new host with restic needs its own DAG with that flag, copy an existing `backup-restic-*.yaml`
  - A `data-backup.sh` that tars a bind-mounted folder with `-C <dir> .` must add `--exclude=./backup` when that folder is `./data:<dir>`, because the script writes its output to `data/backup`, inside the same folder
    - Without it every run includes all the previous backups and the file being written, the backup grows without limit and `tar` ends with exit 1, as `termix` and `mailpit` did
- Never use Caddy's `basic_auth`, for new or existing services, every simple login goes through `serv/tinyauth`
  - `<SERVICE>_TINYAUTH=true` in a host's `.env` is the switch that wraps a route in Tinyauth's `forward_auth`, see `serv/caddy/readme.md`
  - In a readme call it Tinyauth, never "Caddy's basic auth"
  - A service with its own real login, like ntfy, keeps that one, Tinyauth is for services that have none
  - An admin panel bound to loopback (`127.0.0.1:${X_PANEL}`) goes in `Service.panel_list` (`source/serv.py`) and its compose joins the `caddy` network, copying the network block from `serv/silo`
    - `source/caddy.py` then serves it at the subdomain `panel_list` gives it behind Tinyauth, with no SSH tunnel needed, and never publishes the port
- A `serv/<name>` folder and its `readme.md` must stay agnostic, never mention this setup's own hosts, topics, tokens, other services' variables or personal values
  - Anything specific to one host's setup goes in that host's own folder, like `host/<host>/readme.md`
  - This covers every file in the folder, scripts, compose files and comments too, not only the readme
  - A generic service must not name the games or apps that run on top of it, like Veloren on `calagopus-wings`
    - Make the script read an optional list from `host/<host>/<service>/`, and document the content for that host in `host/<host>/readme.md`

## Specialized Rules

Each topic below lives in its own file under `specialized/`, read only the one the current task actually touches, not the whole set, to avoid loading unrelated context.
`specialized/info/` holds cross-cutting host/OS rules, `specialized/services/` holds rules specific to one service.

| Topic               | File                                           |
|---------------------|------------------------------------------------|
| GPU-bound Services  | `specialized/info/gpu-bound-services.md`       |
| Hosts               | `specialized/info/hosts.md`                    |
| macOS               | `specialized/info/macos.md`                    |
| Windows             | `specialized/info/windows.md`                  |

| Topic               | File                                           |
|---------------------|------------------------------------------------|
| ComfyUI             | `specialized/services/comfyui.md`              |
| llama.cpp           | `specialized/services/llamacpp.md`            |
| Stalwart            | `specialized/services/stalwart.md`             |
