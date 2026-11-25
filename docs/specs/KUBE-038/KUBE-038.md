---
id: KUBE-038
title: "Backups: probar una restauración real"
url:
status: todo
depends_on: []
---

# Backups: probar una restauración real

## Description

Un backup sin probar no cuenta. Restaurar un servicio de restic y confirmar que los datos están.

## Requirements

- Correr la restauración desde `/etc/srv-kube/host/<host>`.
- Abrir el `.sql` o `.tgz` restaurado y confirmar que tiene datos.

## Acceptance criteria

- [ ] `restic check` pasa y el archivo restaurado de un servicio tiene datos válidos.

## Notes

```bash
docker exec restic restic snapshots
docker exec restic restic check
docker exec restic restic restore latest --target /tmp/restore-test --include /data/<servicio>
docker exec restic ls -la /tmp/restore-test
docker exec restic rm -rf /tmp/restore-test
```
