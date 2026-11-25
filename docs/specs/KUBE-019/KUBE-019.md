---
id: KUBE-019
title: "Cloudflare: DNSSEC"
url:
status: todo
depends_on: []
---

# Cloudflare: DNSSEC

## Description

Activar DNSSEC en los dominios y publicar el registro DS en el registrador.

## Requirements

- Activar DNSSEC en Cloudflare, **DNS**, **Settings**, **DNSSEC**.
- Copiar el registro DS al registrador de cada dominio.

## Acceptance criteria

- [ ] `dig +dnssec iardo.live DS` devuelve el registro una vez publicado por el registrador, y lo mismo en los demás dominios.

## Notes

Token de Cloudflare en **My Profile**, **API Tokens**, con permisos de edición de zona (`Zone Settings`, `DNS`, `Zone`).

```bash
export CF_TOKEN='...'
export ZONE_ID='...'   # Overview del dominio, columna derecha
```

```bash
curl -s -X PATCH "https://api.cloudflare.com/client/v4/zones/$ZONE_ID/dnssec" \
  -H "Authorization: Bearer $CF_TOKEN" -H "Content-Type: application/json" --data '{"status":"active"}'
```
