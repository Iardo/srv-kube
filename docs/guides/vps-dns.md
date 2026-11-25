# VPS DNS

Public DNS servers added next to the provider's, set on every VPS by `utils/task/task-dns-set.sh`, run in the pre deploy of its `komodo-stk.toml`.

## Why

- The provider's DNS servers sometimes time out for several minutes.
- Every container resolves through the VPS, so one bad server breaks all of them.
- Monitors like Gatus then report a service as down when only DNS failed.
  - A sign of it is `i/o timeout` from `127.0.0.53:53` in `journalctl | grep dockerd`.
  - Another is a request that never shows up in the service logs.

## Setup

Nothing to do, the next deploy writes `/etc/systemd/resolved.conf.d/dns.conf` and restarts `systemd-resolved` only when the file changes.

Containers created before the change keep the old setup until they restart.

## Check

```bash
resolvectl status | grep -E "Global|DNS Server|Current DNS"
resolvectl query example.com
```

## Notes

- The provider's servers stay in the list, the resolver switches to another one when one fails.
- Not part of any compose file, it is VPS configuration, applied by the task above.
