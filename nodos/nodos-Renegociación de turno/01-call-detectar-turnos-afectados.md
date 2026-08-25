# Nodo 01: Call 'Detectar turnos afectados'

- **ID en n8n**: `08b33556-b68d-4a36-be61-253dc49c531f`
- **Workflow / archivo**: "Bloquear horario" (`pysarHA4RAN2DVit`).
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3) — ejecución directa, no una tool del `AI Agent`.
- **Nombre visible**: Call 'Detectar turnos afectados'
- **Grupo funcional**: Disparador de la cascada de renegociación (Fase 3)
- **Estado**: Productivo, probado en producción el 2026-08-11 (ejecución `3409` → `3410`).

- **Descripción**:
  Nodo final de "Bloquear horario" (antes terminaba en `Guardar google_event_id en bloqueo`). Dispara el workflow "Detectar turnos afectados" una vez por cada fila del bloqueo insertado (un día del rango bloqueado).

- **Rol en el sistema**:
  Es el punto de enganche entre "escribir un bloqueo de agenda" (Fase 1, ya probado) y "avisar a los pacientes afectados" (Fase 3, nuevo) — mantiene esas dos responsabilidades en workflows separados (decisión 3 del plan).

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**: ítem de `Guardar google_event_id en bloqueo` (una fila por día del rango bloqueado).

- **Parámetros técnicos**:
  - Source: Database → workflow "Detectar turnos afectados" (`QQNHlE4sFH5Lt74l`).
  - Workflow Inputs (`mappingMode: defineBelow`):
    - `dentista_id`: `={{ $('Insertar bloqueo').item.json.dentista_id.toNumber() }}`
    - `fecha`: `={{ $('Insertar bloqueo').item.json.fecha }}`
    - `hora_inicio`: `={{ $('Insertar bloqueo').item.json.hora_inicio }}`
    - `hora_fin`: `={{ $('Insertar bloqueo').item.json.hora_fin }}`
    - `motivo`: `={{ $('Insertar bloqueo').item.json.motivo }}`
    - `account_id`: `1` (fijo — única cuenta de Chatwoot del proyecto, confirmado contra la ejecución real `3142` de "Cerebro del agente")

- **Expresiones clave**:
  - `.toNumber()` en `dentista_id` — mismo patrón ya visto en Fase 1 (`Call 'Asesor dentista'`): `n8n-nodes-base.executeWorkflow` valida tipos estricto contra el schema, y el campo viene de una columna `bigint` de Supabase que el driver devuelve como string.

- **Comportamiento**: Ejecuta "Detectar turnos afectados" con los 6 inputs mapeados. No espera ni usa la respuesta (nodo final, sin salida).

- **Salidas**: `{ success: true }` (no se consume, ver Conexiones).

- **Conexiones**:
  - Nodo(s) anterior(es): `Guardar google_event_id en bloqueo`.
  - Nodo(s) siguiente(s): ninguno — nodo final de "Bloquear horario".

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Corre una vez por cada fila del bloqueo (un día), igual que los 3 nodos de Google Calendar que ya corren así — un bloqueo multi-día dispara "Detectar turnos afectados" tantas veces como días tenga el rango.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 2 de `today's plan/renegociacion-turnos.md`), `n8n_validate_workflow`: 0 errores. Probado en producción el mismo día (ejecución `3409`).
