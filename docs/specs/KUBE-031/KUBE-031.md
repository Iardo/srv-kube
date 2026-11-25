---
id: KUBE-031
title: "VPS: verificar ufw activo"
url:
status: todo
depends_on: []
---

# VPS: verificar ufw activo

## Description

ufw ya está documentado en `readme.md`, falta verificar que está activo en los 3 VPS.

## Requirements

- Revisar el estado en cada VPS.

## Acceptance criteria

- [ ] `sudo ufw status verbose` muestra el firewall activo con las reglas esperadas.

## Related specs

- KUBE-004

## Notes

```bash
sudo ufw status verbose
```
