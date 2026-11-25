---
id: KUBE-028
title: "Puertos: firewall del proveedor o DOCKER-USER"
url:
status: todo
depends_on: [KUBE-027]
---

# Puertos: firewall del proveedor o DOCKER-USER

## Description

Cerrar lo que no debe ser público, con el firewall del proveedor (opción A) o con reglas en `DOCKER-USER` si no hay uno (opción B).

## Dependencies

- [ ] KUBE-027

## Requirements

- Permitir `22`, `80` y `443` desde los rangos de Cloudflare, <https://www.cloudflare.com/ips/>, `9120` solo desde la IP de Komodo core.
- Opción B con una segunda sesión SSH abierta, un error puede dejar sin acceso web.
- Con la opción B, hacer las reglas persistentes.

## Acceptance criteria

- [ ] Un `nmap` desde otra máquina solo ve los puertos permitidos.
- [ ] Los servicios siguen respondiendo por sus dominios.

## Related specs

- KUBE-004
- KUBE-029

## Notes

Opción A: crear en el panel del proveedor un firewall de red con esas reglas, sin tocar el servidor ni el repo.

Opción B, sustituyendo `eth0` por la interfaz pública (`ip -br a`):

```bash
# Se insertan en orden inverso, la última queda arriba
sudo iptables -I DOCKER-USER -i eth0 -j DROP
sudo iptables -I DOCKER-USER -i eth0 -p tcp -m conntrack --ctorigdstport 9120 -j ACCEPT
sudo iptables -I DOCKER-USER -i eth0 -p tcp -m conntrack --ctorigdstport 443 -j ACCEPT
sudo iptables -I DOCKER-USER -i eth0 -p tcp -m conntrack --ctorigdstport 80 -j ACCEPT
sudo iptables -I DOCKER-USER -i eth0 -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
sudo iptables -L DOCKER-USER -n -v --line-numbers
```

Persistencia: `sudo apt install iptables-persistent` y `sudo netfilter-persistent save`.
Deshacer una regla: `sudo iptables -D DOCKER-USER <número>`.
Agregar más `ACCEPT` por cada puerto publicado que sí deba ser público, por ejemplo los de `frp-server` en iardodev.
