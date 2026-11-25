---
id: KUBE-021
title: "Cloudflare: Bot Fight Mode, AI Labyrinth y security.txt"
url:
status: todo
depends_on: []
---

# Cloudflare: Bot Fight Mode, AI Labyrinth y security.txt

## Description

Atender los 3 avisos de Security Insights de Cloudflare.

## Requirements

- Bot Fight Mode en **Security**, **Settings**, "Bot traffic".
- AI Labyrinth en la misma pantalla, de bajo riesgo.
- security.txt en la misma sección, con un correo de contacto y fecha de expiración.

## Acceptance criteria

- [ ] Los 3 avisos desaparecen de Security Insights.
- [ ] Los webhooks de Forgejo y Woodpecker siguen funcionando.

## Notes

Bot Fight Mode puede bloquear webhooks (Forgejo, Woodpecker) y monitores.
Probarlo primero en iardoo.com e icelemonade.com, que no tienen webhooks, y dejar iardo.dev para el final.
