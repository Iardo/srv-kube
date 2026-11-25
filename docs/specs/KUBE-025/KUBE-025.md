---
id: KUBE-025
title: "Caddy: tinyauth delante de paneles sin login"
url:
status: todo
depends_on: []
---

# Caddy: tinyauth delante de paneles sin login

## Description

Revisar uno por uno los servicios que podrían estar sin login propio y ponerles `tinyauth` con `<SERVICE>_CADDY_AUTH_USER=admin` en el `.env` del host, ver `serv/caddy/readme.md`.

## Requirements

- Revisar si tienen login propio los candidatos de las notas.
- En iardoo, que no incluye `tinyauth`, habría que agregarlo antes.

## Acceptance criteria

- [ ] Cada candidato queda con login propio o detrás de `tinyauth`.

## Related specs

- KUBE-023

## Notes

Ya protegidos: `marquez` y `rill` en iardolive, `azimutt` en iardodev.
Ya tienen login propio: `dagu` (modo builtin) y `dozzle` (modo simple).

| Host      | Candidatos sin verificar                                  |
| --------- | --------------------------------------------------------- |
| iardodev  | `webcheck`, `silo`                                        |
| iardolive | `gatus`, `netbootxyz`                                     |
| iardoo    | `github-stars-manager`, `silverbullet`                    |
