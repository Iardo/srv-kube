---
id: KUBE-023
title: "Cloudflare: Access en paneles sin login (opcional)"
url:
status: todo
depends_on: []
---

# Cloudflare: Access en paneles sin login (opcional)

## Description

Proteger con Cloudflare Access un panel que no tiene login propio, solo si no se quiere usar `tinyauth`.

## Requirements

- **Zero Trust**, **Access**, **Applications**, **Add an application**, tipo "Self-hosted", dominio del panel, política "Emails" con el correo propio.
- No poner detrás de Access las rutas que reciben webhooks.

## Acceptance criteria

- [ ] El panel elegido pide autenticación de Cloudflare antes de cargar.

## Related specs

- KUBE-025

## Notes

Candidatos: `dozzle`, `dagu`, `grafana`, `caddy-ui`.
Los dos primeros ya tienen login propio, así que el valor es solo una segunda capa.
`tinyauth` ya existe en iardolive e iardodev y cubre lo mismo.
