# Plakar

Deduplicated, encrypted backup engine (Go), built around "Kloset", a
content-addressed snapshot store conceptually similar to restic/borg's
own repository format. Its differentiator is a plugin model that backs
up more than plain files, databases (e.g. Postgres), S3 buckets, IMAP,
and other sources, each through its own connector, not just a
filesystem.

## Status: parked, reference only

Not wired to any real backend yet, no repository is configured and no
backup actually runs on its own. Kept here for later, since restic and
borgbackup remain the more battle-tested choice for this repo's actual
backup needs today, see the Notes section below for why.

No official Docker image exists, this builds from source instead, see
`code/plakar/Dockerfile` (vendored and pinned from plakar's own
Dockerfile, with a real version tag so it doesn't silently drift).

Plakar explicitly doesn't run as a daemon, there's nothing to expose
and no port to route through Caddy. This container only stays alive
(`sleep infinity`) so its CLI can be reached with `docker exec`, actual
scheduling belongs to the host's own cron/systemd timer, not this
container.

## To actually use this (not done yet)

```
docker exec plakar version
```

A repository needs a destination before anything else works, e.g. a
local path or an S3 bucket, then a snapshot:

```
docker exec plakar at <repository> create
docker exec plakar at <repository> backup <path-to-back-up>
```

Some connectors (S3, Postgres, etc. beyond plain local filesystem)
require `plakar pkg add <connector>` plus `plakar login` first
(PlakarKorp account), the base image only ships the local filesystem
connector.

## Notes

- `restore -to` doesn't restore the original path prefix, a known
  surprise worth checking before relying on it.
- Encryption is AES-256-GCM-SIV with Argon2id key derivation, but
  rotating/revoking a key means re-encrypting the whole repository,
  there's no partial rotation.
- Revisit this once the plugin/connector model and its account
  requirement for non-filesystem backends have had more time to settle.
