---
id: KUBE-006
title: "Icelemonade: juegos, allocations, prueba y Quake 3"
url:
status: todo
depends_on: []
---

# Icelemonade: juegos, allocations, prueba y Quake 3

## Description

El nodo `icelemonade` de Pterodactyl ya funciona y falta crear los servidores de juego.
No empezar sin el visto bueno del usuario.

## Requirements

- Agregar las allocations en **Admin > Nodes > icelemonade > Allocation**, IP `45.66.136.215`, solo de los juegos que se vayan a usar.
- Abrir esos puertos en el firewall del proveedor y en ufw, con su protocolo.
- Crear un servidor de prueba con límite de disco, entre 5 y 10 GB, y de RAM acorde al juego.
- Quake 3 Arena necesita un egg propio de ioquake3, el repositorio de la comunidad solo tiene `quake_live` y `urbanterror`.
  - El script de instalación descarga el servidor y el usuario sube el `pak0.pk3` a `baseq3`.
- Evitar los puertos del stack: `6001`, `7002`, `7003`, `8000`, `8001`, `12000`, `17000` y `20000` a `20002`.

## Acceptance criteria

- [ ] Las allocations existen en el nodo y los puertos están abiertos.
- [ ] Un servidor de prueba arranca y se puede conectar desde fuera.
- [ ] El egg de Quake 3 arranca un servidor que acepta conexiones por `27960/udp`.

## Related specs

- KUBE-004
- KUBE-005

## Notes

| Juego             | Puerto      | Protocolo |
| ----------------- | ----------- | --------- |
| Minecraft Java    | `25565`     | TCP       |
| Minecraft Bedrock | `19132`     | UDP       |
| Quake 3 Arena     | `27960`     | UDP       |
| Terraria          | `7777`      | TCP       |
| Valheim           | `2456-2458` | UDP       |

Con 7 GB de RAM y 63 GB de disco caben unos 2 o 3 servidores de Minecraft y uno ligero, o un solo juego pesado.
Quake 3 consume unos 100 a 250 MB de RAM y 0.5 a 1 GB de disco.
