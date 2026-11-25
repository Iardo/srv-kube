---
id: KUBE-001
title: Simplificar backup.py
status: todo
---

## Contexto

`source/struct/backup.py` implementa la clase `Backup`, usada para respaldar, enlazar y restaurar datos de cada servicio en `serv/`. 123 líneas, 5 métodos estáticos.

Puntos a revisar durante la simplificación:

- Varios métodos tienen un string literal suelto justo antes del `@staticmethod` (ej. líneas 10-14, 18-22), en vez de un docstring real dentro de la función. Confirmar si esto es intencional o un error de formato arrastrado.
- Repetición del patrón `os.path.join(serv_dir, serv, 'data', 'backup', ...)` en `link`, `find_archive` y `latest_archive`.
- `restore` resuelve el script a usar (`data-restore.sh` o `data-import.sh`) con dos `os.path.exists` consecutivos, posible candidato a una sola función auxiliar.

## Objetivo

Simplificar el código sin cambiar su comportamiento observable (mismos argumentos, mismo retorno, mismos efectos secundarios en disco).

## Criterios de aceptación

- GIVEN el comportamiento actual de `Backup.run`, `Backup.link`, `Backup.restore`, `Backup.find_archive` y `Backup.latest_archive`, WHEN se aplica la simplificación, THEN el comportamiento observable de cada método se mantiene igual.
- GIVEN el código simplificado, WHEN se revisan los docstrings, THEN cada método tiene su docstring correctamente ubicado dentro de la función (no como string suelto antes del decorador), o se elimina si no aporta valor.
- GIVEN el código simplificado, WHEN se usa en algún otro lugar del repo (buscar referencias a `Backup.`), THEN ninguna de esas llamadas se rompe.

## Notas

- No agregar manejo de errores, validaciones o funcionalidad nueva, solo simplificar lo existente.
- Revisar `llm-code` antes de tocar el archivo.
