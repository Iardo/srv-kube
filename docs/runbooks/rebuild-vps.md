# Rebuild a VPS

Use it when a VPS is lost or reinstalled.

**Status:** written from the readmes and scripts, not tried as a whole.

## What you need

Kept outside the server, the backup does not have them.

- The access keys of the backup bucket.
- The repository URL and password of restic, without the password no backup can be read.

## Prepare the server

1. Install Docker and Periphery, see [serv/komodo/readme.md](../../serv/komodo/readme.md).
2. Cap the Docker logs in `/etc/docker/daemon.json`, with the `local` driver, `max-size` `50m` and `max-file` `3`.
3. Open the firewall, see the [root readme](../../readme.md).

## Point to the new address

1. Update the DNS records of the domains of this host.
2. Change `address` in `host/<host>/komodo-srv.toml`, starting with `https`, commit and push.
3. Refresh and execute the Resource Sync in Komodo.
4. Approve the pending public key of the Server.

## Put the secrets back

Do it **before** the first deploy, a database reads its password only when its volume is created.

Clone the repo where Komodo expects it.

```bash
git clone <repo-url> /etc/srv-kube
cd /etc/srv-kube
```

Read the credentials without leaving them in the shell history.

```bash
read -r RESTIC_REPOSITORY
read -rs RESTIC_PASSWORD
read -rs AWS_ACCESS_KEY_ID
read -rs AWS_SECRET_ACCESS_KEY
export RESTIC_REPOSITORY RESTIC_PASSWORD AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY
```

Restore the secrets and copy them into place.

```bash
docker run --rm -e RESTIC_REPOSITORY -e RESTIC_PASSWORD -e AWS_ACCESS_KEY_ID -e AWS_SECRET_ACCESS_KEY \
  -v /root/restore:/restore restic/restic:0.19.1 restore latest --target /restore --include /data/secrets
install -m 600 /root/restore/data/secrets/<host>/.env-secrets.local host/<host>/.env-secrets.local
rm -rf /root/restore
unset RESTIC_REPOSITORY RESTIC_PASSWORD AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY
```

## Deploy and restore

1. Deploy the Stack from Komodo.
2. Restore each service, see [restore-service.md](restore-service.md).

## Turn the backups on again

- Dagu reaches the host over SSH, add its public key to `authorized_keys`, see [serv/dagu/readme.md](../../serv/dagu/readme.md).
- The new server has a new host key, update `known_hosts` in Dagu.
- Run the backup DAG of the host once and check `docker exec restic restic snapshots`.
