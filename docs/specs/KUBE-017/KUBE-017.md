---
id: KUBE-017
title: "Cloudflare: Always Use HTTPS y TLS mínimo 1.2"
url:
status: todo
depends_on: []
---

# Cloudflare: Always Use HTTPS y TLS mínimo 1.2

## Description

Forzar HTTPS y subir el TLS mínimo a 1.2 en los 4 dominios.

## Requirements

- Activar `always_use_https`.
- Poner `min_tls_version` en `1.2`.

## Acceptance criteria

- [ ] Los dos ajustes salen activos en la zona de cada dominio.

## Notes

Token de Cloudflare en **My Profile**, **API Tokens**, con permisos de edición de zona (`Zone Settings`, `DNS`, `Zone`).

```bash
export CF_TOKEN='...'
export ZONE_ID='...'   # Overview del dominio, columna derecha
```

```bash
curl -s -X PATCH "https://api.cloudflare.com/client/v4/zones/$ZONE_ID/settings/always_use_https" \
  -H "Authorization: Bearer $CF_TOKEN" -H "Content-Type: application/json" --data '{"value":"on"}'

curl -s -X PATCH "https://api.cloudflare.com/client/v4/zones/$ZONE_ID/settings/min_tls_version" \
  -H "Authorization: Bearer $CF_TOKEN" -H "Content-Type: application/json" --data '{"value":"1.2"}'
```
