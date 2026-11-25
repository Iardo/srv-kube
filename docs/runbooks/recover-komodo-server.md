# Recover a Server in Komodo

Use it when a Server is unreachable, a Stack is `UNHEALTHY` or the disk of a host is full.

Core always dials Periphery on port `9120`, every Server is inbound.

## Server unreachable

On the host of the Server:

```bash
systemctl status periphery
ss -tlnp | grep 9120
journalctl -u periphery -n 50 --no-pager | sed -E 's/((key|password|secret|token)[a-z_]*"?[=:] *"?)[^ ",]+/\1***/Ig'
```

From the host of Core:

```bash
docker exec komodo-core getent ahostsv4 <name>
docker exec komodo-core curl -sk -o /dev/null -w '%{http_code}\n' https://<name>:9120
```

| What you see                        | What to do                                                                              |
|-------------------------------------|-----------------------------------------------------------------------------------------|
| `400` from `curl`                   | Periphery answers, approve the pending key of the Server                                |
| Nothing listens on `9120`           | Remove `core_address` from `/etc/komodo/periphery.config.toml`, set `port = 9120`       |
| The name resolves to another IP     | Fix it in the DNS of the router, never in `/etc/hosts`                                  |
| `version mismatch`                  | See [update-komodo.md](update-komodo.md)                                                |

- A change to `komodo-srv.toml` needs a push, then a Refresh and Execute of the Resource Sync.
- The `address` starts with `https`, Periphery rejects plain `http`.

## Stack unhealthy

A container that exits on purpose, like a migration, counts as unhealthy.
Add its name to `ignore_services` in the `komodo-stk.toml` of the host, push and run the Resource Sync.

## Disk full

Look at the container logs first.

```bash
df -h /
sudo du -h --max-depth=1 /var/lib/docker/containers | sort -rh | head -n 5
```

- Save the logs of the noisy container before deleting anything.
- `docker system prune -a` removes the evidence.
- The logs stay capped with the `local` driver, `max-size` `50m` and `max-file` `3` in `/etc/docker/daemon.json`.
- Thousands of reads per minute here mean Komodo is in a loop, usually a Periphery in outbound mode.

```bash
docker logs --since 1m komodo-ferretdb 2>&1 | grep -c '"command":"find"'
```
