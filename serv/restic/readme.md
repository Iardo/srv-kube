# Restic

Deduplicated, encrypted backup tool, pointed here at an S3-compatible bucket.
CLI-only, no daemon, this container only stays alive so a scheduler can
`docker exec` into it, see "Scheduling via Dagu" below.

## How a backup gets here

```
serv/<name>/task/data-backup.sh  (per service, already exists)
        |
        v
serv/<name>/data/backup/*.tgz          <- that service's own backup folder
        |
        | python3 backup.py (dumps every service, then symlinks each
        | one's folder into one spot for convenience)
        v
data/backup/<name>                     <- symlinks, lives inside this repo
        |
        | task/task-sync-backups.sh (rsync -aL, dereferences the
        | symlinks into real files, outside this repo entirely)
        v
/var/backups/srv-kube/<name>/*.tgz     <- fixed path, this host, not git-tracked
        |
        | bind-mounted read-only, this is the ONLY thing restic sees
        v
restic container (/data)
        |
        | restic backup /data
        v
S3 bucket (one per host, see "Setup")
```

Retention happens in two places, restic keeps the long history on its own:

- `serv/<name>/data/backup` only holds the newest run of each service,
  `backup.py` deletes the older ones once a new one finished well,
  a failed run keeps the previous backup.
- `/var/backups/srv-kube` keeps the runs for 14 days, then `task-sync-backups.sh` deletes them,
  its rsync has no `--delete`, and the `.mutagen` marker file is never removed.

Restic never touches `serv/`, `data/backup/`, or anything else inside this
repo's clone, on purpose, only `/var/backups/srv-kube`.

## Secrets

`task-sync-backups.sh` also copies this host's `.env-secrets.local` to `/var/backups/srv-kube/secrets/<host>/`,
so restic stores it with the rest, encrypted by the repository password.
It is the only copy of the real secret values, git only has the placeholders.
Restoring a service on a new host needs it first, put it back at `host/<host>/.env-secrets.local` before the first deploy.

- The copy is `chmod 600`, in folders `chmod 700`.
- Anything else that syncs `/var/backups/srv-kube`, like Mutagen, receives it too.
- The restic repository password itself is not in the backup, keep it somewhere else.

## Running a backup

Three steps, in order, each depends on the one before it:

```
python3 backup.py --host <host>              # dump this host's services
bash serv/restic/task/task-sync-backups.sh   # materialize to /var/backups/srv-kube
docker exec restic restic backup /data
docker exec restic restic unlock && docker exec restic restic forget --keep-daily 7 --keep-weekly 4 --keep-monthly 6 --prune
```

`restic unlock` clears a stale lock left behind by an interrupted run,
harmless when there's nothing to clear.

## Scheduling via Dagu

`serv/dagu` runs on one host only,
so how a schedule reaches this service's steps depends on whether this service is on that same host or not:

**On the host that runs Dagu**, `dump`/`sync` still go over SSH, back to that same host's own IP.
Dagu's own image has no `python3` and doesn't mount this repo,
so a plain host command can't run them directly.
`push`/`prune` exec into this already-running container by name instead,
via `container:`. No `docker` CLI is needed inside Dagu's own image,
since both containers share the same Docker daemon on that host:

```yaml
schedule: "0 3 * * *"
steps:
  - name: dump
    action: ssh.run
    with:
      user: root
      host: <this host's own address>
      key: /home/dagu/.ssh/id_ed25519
      known_host_file: /home/dagu/.ssh/known_hosts
      command: cd /etc/srv-kube && python3 backup.py --host <host>
  - name: sync
    action: ssh.run
    with:
      user: root
      host: <this host's own address>
      key: /home/dagu/.ssh/id_ed25519
      known_host_file: /home/dagu/.ssh/known_hosts
      command: cd /etc/srv-kube && bash serv/restic/task/task-sync-backups.sh
  - name: push
    container: restic
    run: restic backup /data
  - name: prune
    container: restic
    run: sh -c "restic unlock && restic forget --keep-daily 7 --keep-weekly 4 --keep-monthly 6 --prune"
```

`prune`'s `sh -c` wrapper is needed because `container:` runs `run:` directly, not through a shell,
so `&&` would otherwise reach `restic` itself as a literal argument instead of chaining two commands.

That SSH key needs this host's own `authorized_keys` set up too,
same as any other target host, see `serv/dagu/readme.md`'s "Running jobs over SSH".

**On any other host**, there's no local Docker executor to target,
every step runs on the remote host instead, over Dagu's `ssh` executor (needs that host's key set up,
see `serv/dagu/readme.md`'s "Running jobs over SSH"):

```yaml
schedule: "0 3 * * *"
steps:
  - name: dump
    action: ssh.run
    with:
      user: root
      host: <that host's address>
      key: /home/dagu/.ssh/id_ed25519
      known_host_file: /home/dagu/.ssh/known_hosts
      command: cd /etc/srv-kube && python3 backup.py --host <host>
  - name: sync
    action: ssh.run
    with:
      user: root
      host: <that host's address>
      key: /home/dagu/.ssh/id_ed25519
      known_host_file: /home/dagu/.ssh/known_hosts
      command: cd /etc/srv-kube && bash serv/restic/task/task-sync-backups.sh
  - name: push
    action: ssh.run
    with:
      user: root
      host: <that host's address>
      key: /home/dagu/.ssh/id_ed25519
      known_host_file: /home/dagu/.ssh/known_hosts
      command: docker exec restic restic backup /data
  - name: prune
    action: ssh.run
    with:
      user: root
      host: <that host's address>
      key: /home/dagu/.ssh/id_ed25519
      known_host_file: /home/dagu/.ssh/known_hosts
      command: docker exec restic restic unlock && docker exec restic restic forget --keep-daily 7 --keep-weekly 4 --keep-monthly 6 --prune
```

`known_host_file` is explicit above because its default, `~/.ssh/known_hosts`,
resolves against `$HOME`. Testing this with `docker exec` showed `$HOME` there was `/root`,
not `/home/dagu`, see `serv/dagu/readme.md`'s "Running jobs over SSH".
Worth confirming Dagu's own process resolves `~` the same way, before trusting this unattended.

Drop either under `serv/dagu/data/dags/`, one file per host.
See `serv/dagu/readme.md` for why the local version needs `docker.sock` mounted into Dagu.

## Setup

1. Fill in this host's `.env-secrets.local`:
   ```
   RESTIC_REPOSITORY=s3:https://<endpoint>/<bucket>
   RESTIC_PASSWORD=<a real passphrase, not auto-generated, losing it means losing every backup>
   RESTIC_AWS_ACCESS_KEY_ID=<...>
   RESTIC_AWS_SECRET_ACCESS_KEY=<...>
   ```
   `RESTIC_REPOSITORY`'s exact `s3:` syntax (endpoint/region/path style) depends on the provider,
   see restic's own S3 backend docs.
2. There's nothing to back up until `/var/backups/srv-kube` actually has something in it,
   see "Running a backup" below.
3. Initialize the repository once (only the first time ever, not per host),
   handled on every container start by `serv/restic/docker-compose.yml`'s own entrypoint,
   nothing to run here by hand.
