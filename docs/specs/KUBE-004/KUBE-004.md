---
id: KUBE-004
title: "Icelemonade: cerrar puertos y revisar SSH"
url:
status: todo
depends_on: []
---

# Icelemonade: cerrar puertos y revisar SSH

## Description

Docker publica sus puertos sin pasar por ufw, así que lo que no debe ser público hay que cerrarlo en el firewall del proveedor.
Caddy llega a los servicios por `host.docker.internal`, dentro del VPS, cerrar estos puertos desde fuera no lo afecta.

## Requirements

- Abrir solo `22`, `80`, `443`, `17000` (TCP y UDP), `20002` y los puertos de juegos.
- Cerrar `6001`, `7002`, `7003`, `8000`, `8001`, `12000`, `20000` y `20001`.
- Dejar `9120` solo para la IP desde donde corre Komodo Core, Periphery está en modo entrante.
- Dejar `PasswordAuthentication no` y `PermitRootLogin prohibit-password`.

## Acceptance criteria

- [ ] `nmap -Pn -p 6001,7002,7003,8000,8001,12000,20000,20001,20002,9120 45.66.136.215` desde otra máquina muestra cerrados los puertos de la lista de cierre.
- [ ] `grep -E "^(PasswordAuthentication|PermitRootLogin)" /etc/ssh/sshd_config` muestra los valores pedidos.
- [ ] `ss -tlnp` y `ufw status numbered` revisados y sin sorpresas.
- [ ] Los servicios siguen respondiendo por sus dominios después del cierre.

## Related specs

- KUBE-006

## Notes

Medir antes y después con:

```bash
ss -tlnp | grep -E ':(6001|7002|7003|8000|8001|12000|20000|20001|20002)\b'
nmap -Pn -p 6001,7002,7003,8000,8001,12000,20000,20001,20002,9120 45.66.136.215
```

El plan completo de endurecimiento está en `.llms/plans/security-hardening.md`, fases 3 y 4.
