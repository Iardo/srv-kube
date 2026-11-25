---
id: KUBE-036
title: "Correo: SPF, DKIM y DMARC de iardoo.com"
url:
status: todo
depends_on: []
---

# Correo: SPF, DKIM y DMARC de iardoo.com

## Description

iardoo.com tiene Stalwart, hay que publicar los registros de correo en Cloudflare, ajustando a lo que Stalwart indique en su panel de dominio.

## Requirements

- `@` con `v=spf1 mx -all`.
- `<selector>._domainkey` con la clave pública DKIM que genera Stalwart.
- `_dmarc` con `v=DMARC1; p=quarantine; rua=mailto:<tu_correo>`, y subir a `p=reject` cuando todo pase.

## Acceptance criteria

- [ ] `dig +short TXT iardoo.com` y `dig +short TXT _dmarc.iardoo.com` devuelven los registros.
- [ ] Un correo de prueba pasa SPF, DKIM y DMARC.

## Related specs

- KUBE-037

## Notes

Todos son registros TXT.
