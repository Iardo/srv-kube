---
id: KUBE-030
title: "VPS: SSH solo con llave"
url:
status: todo
depends_on: []
---

# VPS: SSH solo con llave

## Description

Dejar el SSH de los 3 VPS sin contraseña y sin login de root con clave. Asume Debian o Ubuntu.

## Requirements

- Comprobar la configuración efectiva.
- Si no cumple, crear `/etc/ssh/sshd_config.d/10-hardening.conf`.
- Probar entrar desde otra terminal antes de cerrar la actual.

## Acceptance criteria

- [ ] `sshd -T` muestra `passwordauthentication no`, `permitrootlogin` en `no` o `prohibit-password` y `pubkeyauthentication yes`, en los 3 VPS.

## Related specs

- KUBE-004

## Notes

```bash
sudo sshd -T | grep -E "passwordauthentication|permitrootlogin|pubkeyauthentication"
```

Archivo de endurecimiento:

```
PasswordAuthentication no
PermitRootLogin prohibit-password
```

```bash
sudo sshd -t && sudo systemctl reload ssh
```
