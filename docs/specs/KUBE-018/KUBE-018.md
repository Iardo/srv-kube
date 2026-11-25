---
id: KUBE-018
title: "Cloudflare: HSTS"
url:
status: todo
depends_on: [KUBE-016]
---

# Cloudflare: HSTS

## Description

Activar HSTS en Cloudflare, no en Caddy, así cubre también las páginas de error.

## Dependencies

- [ ] KUBE-016

## Requirements

- Elegir un solo lugar para HSTS, Cloudflare o Caddy, no los dos.
- Empezar con 6 meses y sin `includeSubDomains`, porque `iardo.live` tiene subdominios internos que quizá no tengan HTTPS.

## Acceptance criteria

- [ ] `curl -sI https://dagu.iardo.live | grep -i strict-transport` muestra la cabecera.
- [ ] KUBE-024 no repite `Strict-Transport-Security`.

## Related specs

- KUBE-024

## Notes

Token de Cloudflare en **My Profile**, **API Tokens**, con permisos de edición de zona (`Zone Settings`, `DNS`, `Zone`).

```bash
export CF_TOKEN='...'
export ZONE_ID='...'   # Overview del dominio, columna derecha
```

```bash
curl -s -X PATCH "https://api.cloudflare.com/client/v4/zones/$ZONE_ID/settings/security_header" \
  -H "Authorization: Bearer $CF_TOKEN" -H "Content-Type: application/json" \
  --data '{"value":{"strict_transport_security":{"enabled":true,"max_age":15552000,"include_subdomains":false,"preload":false,"nosniff":true}}}'
```
