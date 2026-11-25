---
id: KUBE-035
title: "Revisar el historial por secretos con gitleaks"
url:
status: todo
depends_on: []
---

# Revisar el historial por secretos con gitleaks

## Description

Los `.env-secrets` del repo traen valores de ejemplo y los reales se llenan al desplegar. Verificar que no se haya colado un secreto real al historial.

## Requirements

- Correr gitleaks sobre el repositorio.

## Acceptance criteria

- [ ] `gitleaks detect --source . --no-banner` no reporta secretos reales.

## Notes

```bash
gitleaks detect --source . --no-banner
```
