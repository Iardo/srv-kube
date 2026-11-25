---
id: KUBE-003
title: Test de integración para todos los servicios, decidir el futuro de @host-test
status: todo
---

## Contexto

El test suite actual (`test.py` + `test/util/engine.py`) ya hace, para cada servicio con un `test_<service>.py`, exactamente lo que describe la idea de "montar el servicio efímeramente en la misma pc": levanta su `docker-compose.yml` real con Docker local, espera a que los contenedores estén running/healthy, y lo tumba. Son tests de integración, no unitarios.

Estado actual (verificado):

- 116 servicios en `serv/` tienen `docker-compose.yml`.
- Solo 40 tienen su `test_<service>.py` en `test/task/int/`.
- Los 76 restantes no tienen test y no corren en `test.py`.
- `test/util/generate.py` ya genera el archivo `test_<service>.py` de cualquier servicio faltante (un one-off manual, no se corre solo).

`host/@host-test/`:

- Es un host de Komodo real (tiene su propio `komodo-stk.toml`, `.env`, `.env-secrets`), pero su `docker-compose.yml` solo tiene `include: []`, no despliega nada hoy.
- La idea original (según la descripción del usuario) era tener un host real para probar el proceso de deploy de principio a fin, no solo los contenedores sueltos.
- No es necesario para lo que ya hace `test/util/engine.py`, porque ese motor ya corre cada servicio de forma aislada y efímera en la máquina local, sin pasar por Komodo ni por un host separado.

## Objetivo

1. Cerrar la brecha de cobertura: los 116 servicios deben tener su test de integración corriendo en `test.py`.
2. Decidir si `@host-test` se mantiene, se repropósita o se elimina.

## Criterios de aceptación

- GIVEN los 116 servicios en `serv/`, WHEN se corre `test.py`, THEN los 116 aparecen y corren (vía `test/util/generate.py` o equivalente para los 76 faltantes).
- GIVEN los servicios que ya fallan hoy por razones conocidas (si las hay, ej. requieren hardware/red especial como `scrypted`, `pi-alert`, `netdata`), WHEN corren, THEN su resultado (pass/fail/skip) queda documentado, no se asume que "todos deben pasar en verde" sin revisión.
- GIVEN la pregunta sobre `@host-test`, WHEN se investiga si automatizar un despliegue real de extremo a extremo (deploy vía Komodo a un host real) aporta valor sobre lo que ya da `test/util/engine.py`, THEN se documenta la conclusión y, según lo que decida el usuario, se elimina `host/@host-test/` o se define qué prueba adicional justifica mantenerlo.

## Preguntas abiertas (a resolver antes de implementar)

- ¿Vale la pena automatizar un deploy real vía Komodo a un host de prueba, o el valor marginal sobre los tests de integración locales es bajo?
- Si se mantiene `@host-test`, ¿qué validaría que los tests locales no validan ya (ej. red real, DNS real, TLS real, el propio pipeline de Komodo)?

## Notas

- No confundir "test unitarios" con lo que ya existe, el suite actual es de integración (contenedores reales), seguir ese mismo enfoque para los servicios faltantes en vez de introducir un segundo tipo de test sin que el usuario lo pida.
- Revisar `llm-code` antes de tocar el código.
