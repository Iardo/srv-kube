# Prometheus

Stores metrics that other services expose over HTTP, Grafana draws them.
It has no password, keep its port off the internet, or put Tinyauth in front of it.

## Add targets

1. Copy `prometheus.yml` into the host's folder and add a job per service to watch.
   ```
   - job_name: veloren
     static_configs:
       - targets: ["<address>:14005"]
   ```
2. Set `PROMETHEUS_CONFIG` in that host's `.env` to the copy, relative to this compose file.
3. Redeploy, or `docker restart prometheus-web` after later edits.

The target must be reachable from inside the container.
Use `host.docker.internal:<port>` for something published on the same machine.

## Grafana

Add a Prometheus data source with the URL `http://host.docker.internal:<PROMETHEUS_WEB_HTTP>`.

## Notes

- History is kept 30 days or 5 GB, whichever is reached first, see `PROMETHEUS_RETENTION_TIME` and `PROMETHEUS_RETENTION_SIZE`.
- There is no backup task on purpose, metrics are not worth restoring, a lost volume only starts the charts again.
