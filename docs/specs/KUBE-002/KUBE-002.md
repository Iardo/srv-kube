---
id: KUBE-002
title: Simplificar el test suite, especialmente test/util
status: todo
---

## Contexto

El test suite vive en `test/` y `test.py`:

- `test/util/engine.py`: motor compartido de los tests de integración, levanta cada `serv/<service>` con Docker Compose real, espera a que los contenedores estén healthy, y lo tumba. Incluye reservas de puertos, resolución de variables faltantes contra `host/@host-sample/.env`, manejo de conflictos con despliegues reales, etc.
- `test/util/generate.py`: generador manual (no se ejecuta como parte del suite) de los `test_<service>.py` en `test/task/int/`.
- `test/task/int/test_<service>.py`: un archivo por servicio, solo fija `service = '<nombre>'`.
- `test.py`: corredor raíz, descubre servicios por los `test_*.py` existentes, corre en paralelo con `--jobs`, imprime progreso.

## Objetivo

Simplificar `test/util/engine.py` (y el resto de `test/util` si aplica) sin reducir la cobertura ni las garantías de seguridad que ya implementa (aislamiento por proyecto, liberación tardía de puertos reservados, etc).

## Criterios de aceptación

- GIVEN el comportamiento actual documentado en el docstring de `engine.py` (reglas de seguridad, concurrencia), WHEN se simplifica el código, THEN todas esas reglas se preservan sin cambios de comportamiento.
- GIVEN una corrida completa de `test.py` antes del cambio, WHEN se corre después del cambio, THEN los resultados (pass/fail/skip por servicio) son los mismos.
- GIVEN el código simplificado, WHEN se revisa, THEN no quedan funciones o ramas muertas ni duplicación evitable entre `engine.py` y el resto de `test/util`.

## Notas

- No se toca `test/task/int/test_<service>.py` individualmente, salvo que la simplificación cambie la forma esperada de esos archivos (por ejemplo si `generate.py` cambia su plantilla).
- No agregar nuevas validaciones ni funcionalidad, solo simplificar lo existente.
- Revisar `llm-code` antes de tocar el código.
