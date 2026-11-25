# Dagu

DAG/cron job scheduler, YAML workflow files, no database.
Not CI/CD, see `serv/woodpecker` for that.
Dagu runs arbitrary scheduled or on-demand jobs, including SSH steps against other hosts,
woodpecker only runs pipelines triggered by git events.

## DAGs

Put workflow YAML files under `data/dags/` (mounted at `/var/lib/dagu/dags`),
they're picked up automatically. Dagu doesn't ship any example DAGs here, write your own.

DAGs written straight into `data/dags/` are untracked (matches this repo's gitignore for `serv/**/data/*`) and get lost on a redeploy,
since Komodo doesn't carry over anything outside this repo's clone.
Set `DAGU_DAGS_CONFIG` in that host's `.env` (Override section) to a folder under `host/<host-name>/` instead,
same pattern as `GATUS_CONFIG` in `serv/gatus/docker-compose.yml`,
so the DAGs ride along with the rest of the repo and survive every redeploy.
See `serv/restic/readme.md` for a worked example (scheduled backups).

DAGs can sit in subfolders, like `dagu/dags/<folder>/`, `DAGU_DAG_DISCOVERY_RECURSIVE` is on for that.
Without it Dagu only reads the files directly in the folder and ignores the rest.

## Base config and saved views

`DAGU_CONFIG` points to a folder with two things, mounted into the container.
- `base.yaml`, defaults every DAG inherits, like `hist_retention_days`, keys are snake_case.
- `views/`, one JSON file per saved view of the Executions page, Dagu writes here when a view is saved in the UI.

Without `DAGU_CONFIG` it falls back to the untracked `data/config/`, and both are lost on a redeploy.
Set it in that host's `.env` (Override section) to a folder under `host/<host-name>/`, like `DAGU_DAGS_CONFIG`.
To track a view, save it once in the UI and copy its file from `/var/lib/dagu/data/views/` into that folder.

## Login

Dagu's own login page (`builtin` auth mode, a real session token,
not the browser's native Basic Auth prompt).
Username `admin`, password is `DAGU_ADMIN_PASSWORD` from this host's secrets.
That username/password only seeds the first admin account, on first boot,
further accounts/roles are managed from Dagu's own UI after that.

## Running jobs in other containers on this host

Dagu's `docker` executor can exec into an already-running container by name (`containerName`),
no `docker` CLI needed inside Dagu's own image, it talks to the Docker API directly over the mounted `docker.sock`.
See `serv/restic/readme.md` for a worked example (scheduled backups).
This is equivalent to root on the host, same risk already documented for `serv/woodpecker`'s own `docker.sock` mount,
keep job definitions to ones you trust.

## Running jobs over SSH

Dagu's `ssh` executor needs a private key reachable inside the container.
Drop one at `data/ssh/id_ed25519` (and `data/ssh/known_hosts` with each target VPS's host key already trusted),
it's mounted read-only at `/home/dagu/.ssh`.
Both paths already match this repo's gitignore for `serv/**/data/*`, nothing here gets committed.

### Setting up the key

Run this on the host where this `dagu` stack itself runs,
not on the target host it will connect to:
```bash
mkdir -p data/ssh
ssh-keygen -t ed25519 -f data/ssh/id_ed25519 -N "" -C "dagu@<this-host>"
ssh-keyscan -H <target-host> >> data/ssh/known_hosts
cat data/ssh/id_ed25519.pub
```

Copy that last line (the public key),
then add it to the target host's `authorized_keys`, run on the target host itself:
```bash
mkdir -p ~/.ssh
echo "<public key copied above>" >> ~/.ssh/authorized_keys
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys
```

Repeat the `ssh-keyscan` and `authorized_keys` steps once per target host,
the private key itself is shared across all of them.
Redeploy this stack afterward so the container picks up the new files,
then confirm it can reach each target:
```bash
docker exec dagu ssh -o UserKnownHostsFile=/home/dagu/.ssh/known_hosts -i /home/dagu/.ssh/id_ed25519 root@<target-host> echo ok
```

Two gotchas that broke this the first time it was set up:
- `<target-host>` must resolve straight to that host, not proxied through something like Cloudflare, SSH needs the real port 22 open on the actual machine.
- `docker exec` runs as `root`, whose `$HOME` is `/root`, not `/home/dagu`, so without the explicit `UserKnownHostsFile` above, `ssh` looks for `/root/.ssh/known_hosts` (which doesn't exist) and fails host key verification even though the mounted file is right there at `/home/dagu/.ssh/known_hosts`.
