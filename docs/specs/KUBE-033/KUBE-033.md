---
id: KUBE-033
title: "VPS: actualizaciones automáticas"
url:
status: todo
depends_on: []
---

# VPS: actualizaciones automáticas

## Description

Activar las actualizaciones de seguridad automáticas en los 3 VPS.

## Requirements

- Instalar y configurar `unattended-upgrades`.

## Acceptance criteria

- [ ] `systemctl status unattended-upgrades` muestra el servicio activo en los 3 VPS.

## Notes

```bash
sudo apt install unattended-upgrades
sudo dpkg-reconfigure -plow unattended-upgrades
systemctl status unattended-upgrades
```
