---
id: KUBE-034
title: "Contenedores: cap_drop y no-new-privileges, de a poco"
url:
status: todo
depends_on: []
---

# Contenedores: cap_drop y no-new-privileges, de a poco

## Description

Casi ningún servicio tiene `cap_drop`, `no-new-privileges` ni `read_only`, solo `pi-alert`, `opencloud`, `privatebin` y `upsnap`. Aplicarlo servicio por servicio, de golpe rompe cosas.

## Requirements

- Empezar por los que se despliegan en VPS y no escriben en el disco del contenedor: `dozzle`, `beszel`, `gatus` y `tinyauth`.
- Agregar `security_opt` con `no-new-privileges:true` y `cap_drop` con `ALL`.
- `read_only: true` solo si el servicio arranca con él, con `tmpfs: [/tmp]` si lo necesita.
- Si necesita una capacidad concreta, agregarla con `cap_add` en vez de quitar `cap_drop`.
- Probar en el equipo local antes de que llegue a un host.

## Acceptance criteria

- [ ] `docker compose -f serv/<servicio>/docker-compose.yml config -q` pasa en cada servicio tocado.
- [ ] Cada contenedor queda `healthy` y el log no pide permisos.

## Notes

```yaml
security_opt:
  - no-new-privileges:true
cap_drop:
  - ALL
```
