---
id: KUBE-032
title: "VPS: Fail2ban para SSH"
url:
status: todo
depends_on: []
---

# VPS: Fail2ban para SSH

## Description

Banear IPs con intentos de login SSH fallidos en los 3 VPS.

## Requirements

- Instalar y activar `fail2ban` con la jaula `sshd`.

## Acceptance criteria

- [ ] `sudo fail2ban-client status sshd` muestra la jaula activa en los 3 VPS.

## Notes

```bash
sudo apt install fail2ban
printf '[sshd]\nenabled = true\nmaxretry = 5\nbantime = 1h\n' | sudo tee /etc/fail2ban/jail.d/sshd.local
sudo systemctl enable --now fail2ban
sudo fail2ban-client status sshd
```

CrowdSec es una alternativa más completa, pero para Caddy exige un plugin que no está en la imagen oficial, queda para después.
