---
id: KUBE-027
title: "Puertos: medir lo que Docker publica en cada VPS"
url:
status: todo
depends_on: []
---

# Puertos: medir lo que Docker publica en cada VPS

## Description

Docker publica los puertos de los compose en iptables, antes que ufw. Un `ufw default deny incoming` no bloquea `5000`, `6001`, `8000`, etc., que pueden estar abiertos a internet saltándose Cloudflare.

## Requirements

- Correr las dos listas en cada VPS.
- Correr `nmap` desde otra máquina con la IP real del VPS.

## Acceptance criteria

- [ ] Hay una lista por VPS de los puertos abiertos que no son `80`, `443` o `22`.

## Related specs

- KUBE-004
- KUBE-028

## Notes

En cada VPS:

```bash
sudo ss -tlnp | grep -v 127.0.0.1
docker ps --format '{{.Names}}\t{{.Ports}}' | grep -v '127.0.0.1' | grep '0.0.0.0'
```

Desde otra máquina:

```bash
nmap -Pn -p 5000,6001,7002,7003,8000,8002,9120 <IP_DEL_VPS>
```

`127.0.0.1` no sirve para los puertos web, Caddy llega por `host.docker.internal`, que apunta al bridge de Docker, y daría 502. El control va en el firewall del host.
