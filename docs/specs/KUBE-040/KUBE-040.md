---
id: KUBE-040
title: "Gatus: alerta de certificado y de caída"
url:
status: todo
depends_on: []
---

# Gatus: alerta de certificado y de caída

## Description

`gatus.yml` solo define un endpoint de ntfy, sin chequeo de certificados.

## Requirements

- En cada endpoint de interés agregar las condiciones de las notas.
- Agregar un bloque `alerting` con `ntfy`, según la doc de Gatus.

## Acceptance criteria

- [ ] Un certificado a menos de 7 días de vencer dispara una alerta.

## Notes

```yaml
conditions:
  - "[STATUS] == 200"
  - "[CERTIFICATE_EXPIRATION] > 168h"
```
