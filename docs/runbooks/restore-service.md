# Restore the data of a service

Use it when a service lost or corrupted its data.
Run it on the host of the service, from its folder, `/etc/srv-kube/host/<host>`.

**Status:** written from the scripts, not tried as a whole.

A restore overwrites what the service has today, and each script stops the containers it needs.

## Before

- The service must be deployed, the restore scripts write into its containers and volumes.
- On a new host, put the secrets back first, see [rebuild-vps.md](rebuild-vps.md).
- Save what is there today, when it still starts.

```bash
python3 ../../backup.py --only <service>
```

## Find the backup

The newest one may still be on the host.

```bash
ls ../../serv/<service>/data/backup /var/backups/srv-kube/<service>
```

`/var/backups/srv-kube` keeps 14 days, restic keeps more.

```bash
docker exec restic restic snapshots
docker exec restic restic ls <snapshot> /data/<service>
```

## Bring it from restic

The container mounts `/data` read only, so restore inside it and copy the files out.

```bash
docker exec restic restic restore <snapshot> --target /tmp/restore --include /data/<service>
mkdir -p ../../serv/<service>/data/backup
docker cp restic:/tmp/restore/data/<service>/. ../../serv/<service>/data/backup/
docker exec restic rm -rf /tmp/restore
```

## Restore

Pass the file name, a path also works.

```bash
python3 ../../backup.py --only <service> --restore <file>
```

- A service with a database takes the `-database.sql` file, its script finds the storage archive of the same run.
- `--restore-last` takes the newest file of `serv/<service>/data/backup` instead.

## Check

Open the service, look for recent data and read its logs.

```bash
docker ps --filter name=<service>
```

The output of a log can carry secrets, mask them before sharing it.
