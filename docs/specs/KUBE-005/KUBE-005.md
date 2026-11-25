---
id: KUBE-005
title: "Icelemonade: probar el backup de los juegos"
url:
status: todo
depends_on: [KUBE-006]
---

# Icelemonade: probar el backup de los juegos

## Description

`serv/pterodactyl-wings/task/data-backup.sh` copia a `data/backup` los backups que el panel de Pterodactyl hizo en el último día.
Desde ahí siguen el flujo normal, `/var/backups/srv-kube` guarda 14 días y restic los sube.
El script está hecho pero no se ha probado, porque aún no hay un servidor con backup.

## Dependencies

- [ ] KUBE-006, hace falta al menos un servidor de juego creado.

## Requirements

- Programar en el panel un backup diario antes de las 03:00 en cada servidor.
- Poner un límite de backups por servidor, 2 o 3, usan el mismo disco que los juegos.

## Acceptance criteria

- [ ] `python3 backup.py --host iardo-vps-icelemonade --only pterodactyl-wings` copia el backup del panel a `serv/pterodactyl-wings/data/backup` con el prefijo de fecha.
- [ ] El DAG `restic-icelemonade` corre en verde y el archivo aparece en `docker exec restic restic ls latest --long`.
- [ ] Una segunda corrida deja en `data/backup` solo la última y la anterior sigue en `/var/backups/srv-kube`.

## Related specs

- KUBE-006

## Notes

Los volúmenes completos de los juegos no se copian, solo los backups del panel.
