---
id: KUBE-016
title: "Cloudflare: SSL en Full (strict)"
url:
status: todo
depends_on: []
---

# Cloudflare: SSL en Full (strict)

## Description

Poner el modo SSL de Cloudflare en Full (strict) en los dominios que tienen origen, porque Caddy ya emite su propio certificado.

## Requirements

- Aplicar en iardo.dev, iardo.live e iardoo.com.
- En icelemonade.com no hay origen desplegado, dejarlo como esté.

## Acceptance criteria

- [ ] El modo SSL de cada dominio es `strict`.
- [ ] Ningún subdominio da error 526, si da, revisar `docker logs caddy-web`.

## Notes

Token de Cloudflare en **My Profile**, **API Tokens**, con permisos de edición de zona (`Zone Settings`, `DNS`, `Zone`).

```bash
export CF_TOKEN='...'
export ZONE_ID='...'   # Overview del dominio, columna derecha
```

Dashboard: **SSL/TLS**, **Overview**, **Full (strict)**.

```bash
curl -s -X PATCH "https://api.cloudflare.com/client/v4/zones/$ZONE_ID/settings/ssl" \
  -H "Authorization: Bearer $CF_TOKEN" -H "Content-Type: application/json" --data '{"value":"strict"}'
```
