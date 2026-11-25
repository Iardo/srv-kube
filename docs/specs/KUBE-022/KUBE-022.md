---
id: KUBE-022
title: "Cloudflare: rate limiting en logins"
url:
status: todo
depends_on: []
---

# Cloudflare: rate limiting en logins

## Description

Limitar los intentos a rutas de login con una sola regla, el plan gratis permite pocas.

## Requirements

- Una regla en **Security**, **WAF**, **Rate limiting rules** con la expresión de las notas.
- Límite sugerido: 10 peticiones por 10 segundos por IP, acción **Block** por 10 segundos.
- Agregar una excepción para la IP propia si se bloquea al probar.

## Acceptance criteria

- [ ] La regla existe y un exceso de intentos de login recibe el bloqueo.

## Notes

```
(http.request.uri.path contains "/login") or (http.request.uri.path contains "/api/auth") or (http.request.uri.path contains "/api/v1/auth")
```
