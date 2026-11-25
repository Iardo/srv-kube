---
id: KUBE-037
title: "Correo: dominios que no envían correo"
url:
status: todo
depends_on: []
---

# Correo: dominios que no envían correo

## Description

Publicar registros que dicen que iardo.dev, iardo.live e icelemonade.com no envían correo, para que no los suplanten.

## Requirements

- `@` TXT con `v=spf1 -all`.
- `_dmarc` TXT con `v=DMARC1; p=reject`.
- Si alguno sí envía correo, por ejemplo desde Authentik o Grafana, no usar `-all` ahí, primero definir el remitente.

## Acceptance criteria

- [ ] Los registros existen en los 3 dominios.

## Related specs

- KUBE-036
