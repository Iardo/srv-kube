---
id: KUBE-026
title: "Caddy: revisar la API de administración"
url:
status: todo
depends_on: []
---

# Caddy: revisar la API de administración

## Description

El Caddyfile usa `admin 0.0.0.0:2019`, necesario para `caddy-ui-backend` por la red `caddy`. Toda otra imagen en esa red la alcanza sin autenticación.

## Requirements

- Verificar que el puerto `2019` no se publica en `caddy-web`.
- Si se deja de usar `caddy-ui`, volver el admin a `localhost:2019` y quitar `caddy-ui` del host.

## Acceptance criteria

- [ ] `docker port caddy-web` solo muestra `80` y `443`.

## Notes

```bash
docker port caddy-web
```
