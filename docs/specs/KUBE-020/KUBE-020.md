---
id: KUBE-020
title: "Cloudflare: registros CAA"
url:
status: todo
depends_on: []
---

# Cloudflare: registros CAA

## Description

Restringir quién puede emitir certificados para el dominio. Caddy pide a Let's Encrypt y, si falla, a ZeroSSL, un CAA incompleto rompe la renovación en los VPS.

## Requirements

- Incluir `letsencrypt.org` y `sectigo.com`.
- Antes de aplicarlo, mirar en **SSL/TLS**, **Edge Certificates** qué CAs usa Cloudflare para el certificado de borde y agregarlas si no aparecen solas.

## Acceptance criteria

- [ ] `dig CAA iardo.live` devuelve los registros, y lo mismo en los demás dominios.
- [ ] La renovación de certificados de Caddy sigue funcionando.

## Notes

Token de Cloudflare en **My Profile**, **API Tokens**, con permisos de edición de zona (`Zone Settings`, `DNS`, `Zone`).

```bash
export CF_TOKEN='...'
export ZONE_ID='...'   # Overview del dominio, columna derecha
```

```bash
for ISSUER in letsencrypt.org sectigo.com; do
  curl -s -X POST "https://api.cloudflare.com/client/v4/zones/$ZONE_ID/dns_records" \
    -H "Authorization: Bearer $CF_TOKEN" -H "Content-Type: application/json" \
    --data "{\"type\":\"CAA\",\"name\":\"@\",\"ttl\":1,\"data\":{\"flags\":0,\"tag\":\"issue\",\"value\":\"$ISSUER\"}}"
done
```
