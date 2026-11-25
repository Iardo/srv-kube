# Gatus

Status page and monitoring, no login by default.

## Security: add basic auth before exposing this publicly

`conf/config.yaml`/`conf/config.local.yaml` aren't templated by this repo's secret
system, they're hand-authored YAML, so this is a manual step, not a generated secret.

Add a `security.basic` block at the top level of `config.yaml` (or `config.local.yaml`):
```yaml
security:
  basic:
    username: "your-username"
    password-bcrypt-base64: "<bcrypt hash of your password, base64-encoded>"
```

Generate the hash, cost 9 is Gatus's own current recommendation, a higher cost
checks slower on every single request since basic auth re-verifies it each time:
```
htpasswd -bnBC 9 '' 'your-password' | tr -d ':\n' | base64
```

Without this block, anyone who reaches the URL sees the full status page
and its endpoint details, no credential required.

## Host-only endpoints

Extra checks that should not be committed, like a temporary test, go in the file set by `GATUS_CONFIG_LOCAL` in the host's `.env`.
Gatus merges it with the main config, so it only needs an `endpoints:` list.
Gatus reads its config only on start, so after editing the file restart the container.

```
docker restart gatus-web
```

A check that must fail when the host is unreachable needs `[CONNECTED] == true`, because `[STATUS] < 500` also passes when there is no connection.
