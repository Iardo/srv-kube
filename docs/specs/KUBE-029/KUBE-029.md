---
id: KUBE-029
title: "Puertos: caddy-ui y frp-server"
url:
status: todo
depends_on: [KUBE-028]
---

# Puertos: caddy-ui y frp-server

## Description

`caddy-ui` (`7002` y `7003`) está abierto a todo internet y solo lo protege su propio login. `frp-server` en iardodev expone puertos por diseño.

## Dependencies

- [ ] KUBE-028

## Requirements

- Cerrar `7002` y `7003` en ufw o limitarlos a la IP propia, junto con KUBE-028 porque con Docker el ufw solo no basta.
- Revisar que `frp-server` solo exponga los puertos que se usan.

## Acceptance criteria

- [ ] `7002` y `7003` no responden desde otra IP.
- [ ] Los puertos de `frp-server` coinciden con los que se usan.

## Related specs

- KUBE-004

## Notes

```bash
sudo ufw delete allow 7002/tcp
sudo ufw delete allow 7003/tcp
sudo ufw allow from <TU_IP> to any port 7002 proto tcp
sudo ufw allow from <TU_IP> to any port 7003 proto tcp
```
