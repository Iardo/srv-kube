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
