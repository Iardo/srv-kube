# iardo-vps-iardolive

## Dagu

This is the only host that runs Dagu, the DAGs for every VPS live in `dagu-dags/`, in `backup/` and `monitor/`.
Its own backup DAG goes over SSH to this host's own IP, the others go to their own VPS, see `serv/restic/readme.md`.

## Monitoring

Gatus and the `healthcheck-*` DAGs in Dagu publish to the ntfy topic `servers-monitoring`.
Create a user that can only write there, and take its token.

```
docker exec -it ntfy-web ntfy user add monitoring
docker exec ntfy-web ntfy access monitoring servers-monitoring write-only
docker exec ntfy-web ntfy token add monitoring
```

Put that token in `.env-secrets.local` as `GATUS_NTFY_TOKEN` and `DAGU_NTFY_TOKEN`, then redeploy Gatus and Dagu.

Add a user that only reads, to see the alerts.

```
docker exec -it ntfy-web ntfy user add <user>
docker exec ntfy-web ntfy access <user> servers-monitoring read-only
```

## Gatus extra endpoints

Add them to `gatus.local.yml` in this folder, it is not tracked by git, then restart Gatus.

```
vim gatus.local.yml
docker restart gatus-web
```

Example, a check that always fails to test the ntfy alert, remove it afterwards.

```yaml
endpoints:
  - name: prueba-ntfy
    group: test
    url: "http://prueba-ntfy.invalid"
    interval: 30s
    conditions:
      - "[CONNECTED] == true"
    alerts:
      - type: ntfy
        failure-threshold: 1
        success-threshold: 1
        send-on-resolved: true
```
