---
id: KUBE-039
title: "Backups: aviso por ntfy cuando un DAG falla"
url:
status: todo
depends_on: []
---

# Backups: aviso por ntfy cuando un DAG falla

## Description

Los DAGs de `host/iardo-vps-iardolive/dagu-dags/` no avisan si fallan, y `ntfy` ya existe en iardolive.

## Requirements

- Agregar un manejador de fallo a cada DAG de restic, ajustando el tema.
- Si ntfy tiene auth, agregar el header `Authorization`.

## Acceptance criteria

- [ ] Un fallo forzado de un DAG envía el aviso a ntfy.

## Notes

```yaml
handlerOn:
  failure:
    command: curl -fsS -d "backup restic fallo" https://ntfy.iardo.live/<tema>
```

Los pasos usan `ssh.run` y `continue_on: failed` en `dump`, comprobar cómo interactúa con el aviso.
