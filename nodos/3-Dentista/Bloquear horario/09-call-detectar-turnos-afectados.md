# Nodo 09: Call 'Detectar turnos afectados'

- **ID en n8n**: `08b33556-b68d-4a36-be61-253dc49c531f`
- **Workflow / archivo**: "Bloquear horario" (`pysarHA4RAN2DVit`).
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3) — ejecución directa, no una tool del `AI Agent`.
- **Nombre visible**: Call 'Detectar turnos afectados'
- **Grupo funcional**: Disparador de la cascada de renegociación (Fase 3)
- **Estado**: Productivo

- **Descripción**:
  Dispara el workflow "Detectar turnos afectados" una vez por cada tramo del
  bloqueo insertado (`mode: each`). Ya **no** es el nodo final de "Bloquear
  horario" — su salida sigue hacia `Responder resultado del bloqueo`.

- **Rol en el sistema**:
  Es el punto de enganche entre "escribir un bloqueo de agenda" (Fase 1) y
  "avisar a los pacientes afectados" (Fase 3) — mantiene esas dos
  responsabilidades en workflows separados (decisión 3 del plan).

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**: ítem de `Guardar google_event_id en bloqueo` (uno por tramo
  del rango bloqueado).

- **Parámetros técnicos**:
  - Source: Database → workflow "Detectar turnos afectados" (`QQNHlE4sFH5Lt74l`).
  - `mode`: `each` — el sub-workflow se ejecuta una vez por cada ítem de
    entrada, no una sola vez con todos los ítems juntos.
  - Workflow Inputs (`mappingMode: defineBelow`):
    - `dentista_id`: `={{ $('Insertar bloqueo').item.json.dentista_id.toNumber() }}`
    - `fecha`: `={{ $('Insertar bloqueo').item.json.fecha }}`
    - `hora_inicio`: `={{ $('Insertar bloqueo').item.json.hora_inicio }}`
    - `hora_fin`: `={{ $('Insertar bloqueo').item.json.hora_fin }}`
    - `motivo`: `={{ $('Insertar bloqueo').item.json.motivo }}`
    - `account_id`: `1` (fijo — única cuenta de Chatwoot del proyecto).

- **Expresiones clave**:
  - `.toNumber()` en `dentista_id` — `n8n-nodes-base.executeWorkflow` valida
    tipos estricto contra el schema, y el campo viene de una columna
    `bigint` de Supabase que el driver devuelve como string.
  - `$('Insertar bloqueo').item.json.*` → sigue leyendo por nombre de nodo
    de "Insertar bloqueo" (no de "Guardar google_event_id en bloqueo", que
    es el nodo inmediatamente anterior pero solo devuelve `{ id }`).

- **Comportamiento**: Ejecuta "Detectar turnos afectados" con los 6 inputs
  mapeados, una vez por tramo (`mode: each`).

- **Salidas**: Salida del sub-workflow a `Responder resultado del bloqueo` (Output 0).
  Si no devuelve ítems (por ejemplo, sin turnos afectados), `alwaysOutputData: true`
  emite `{}` para que la respuesta del bloqueo se arme igualmente.

- **Conexiones**:
  - Nodo(s) anterior(es): `Guardar google_event_id en bloqueo`.
  - Nodo(s) siguiente(s): `Responder resultado del bloqueo`.

- **Manejo de errores (configuración)**: `alwaysOutputData: true`; sin `onError` ni reintentos.
  Una salida vacía continúa; una excepción del sub-workflow detiene la ejecución.

- **Notas / gotchas**:
  - Corre una vez por cada tramo del bloqueo (`mode: each`), igual que los 3
    nodos de Google Calendar que le preceden — un bloqueo multi-día (o con
    varios tramos por cobertura parcial) dispara "Detectar turnos
    afectados" tantas veces como tramos haya.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 2 de `today's plan/renegociacion-turnos.md`),
    `n8n_validate_workflow`: 0 errores. Probado en producción el mismo día
    (ejecución `3409`) — nodo final del workflow en ese momento.
  - 2026-09-2x (`plan maestro de mejora/cobertura-parcial-bloqueo.md`, paso
    2e): conectado a `Responder resultado del bloqueo` (nodo nuevo), dejó de
    ser el nodo final.
  - 2026-09-24 (L5): nota revisada, renumerada de 01 (Renegociación) a 09;
    documentado explícitamente el parámetro `mode: each`, que la nota
    anterior no mencionaba (solo inferido en la descripción). Verificado
    contra n8n (updatedAt 2026-09-11T23:19:35.699Z).
  - 2026-10-06 (tanda 1): `alwaysOutputData: true` evita quedar sin respuesta cuando no hay turnos afectados; `mode: each` y conexiones sin cambios. Verificado contra la versión publicada
    `018529e4-f98d-4f68-9375-34c1a67deeeb` (updatedAt 2026-10-06T22:18:21.984Z).
