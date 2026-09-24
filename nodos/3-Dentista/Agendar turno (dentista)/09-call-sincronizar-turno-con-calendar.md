# Nodo 09: Call 'Sincronizar turno con Calendar'

- **ID en n8n**: `1576d324-392c-46e6-93f3-bcb9227dbcf2`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3)
- **Nombre visible**: Call 'Sincronizar turno con Calendar'
- **Grupo funcional**: Sincronización con Google Calendar
- **Estado**: Productivo.

- **Descripción**:
  Invoca al sub-workflow compartido que crea/actualiza el evento del turno en
  el Google Calendar del dentista.

- **Rol en el sistema**:
  Centraliza la integración con Google Calendar en un único sub-workflow
  (`documentado en index/6-Calendar/Sincronizar turno con Calendar.md`), en
  vez de que cada flujo de turnos tenga su propia lógica de HTTP Request
  directo — mismo patrón que "Agendar turno" (paciente), "Reagendar turno
  (dentista)" y "Cancelar turno (dentista)".

- **Credenciales**: N/A directamente (las tiene el sub-workflow).

- **Entradas**: `{ id }`. Viene de: `Preparar id para sync`.

- **Parámetros técnicos**:
  - `workflowId`: `EiYAShjmkhLNSSpj` ("Sincronizar turno con Calendar").
  - `workflowInputs` → `turno_id`: `={{Number($json.id)}}`.

- **Expresiones clave**:
  - `{{Number($json.id)}}` → castea explícitamente a número el `id` que viene
    de `Preparar id para sync`.

- **Comportamiento**: Ejecuta el sub-workflow y espera su resultado.

- **Salidas**: `{ sync_exitosa: boolean, ... }` (shape del sub-workflow). Va a: `¿Sync exitosa?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Preparar id para sync`.
  - Nodo(s) siguiente(s): `¿Sync exitosa?`.

- **Manejo de errores (configuración)**: N/A (default de n8n — sin
  `alwaysOutputData` propio en este nodo; ver gotcha del tema 2 de
  `today's plan/hallazgos-documentacion.md` sobre el sub-workflow invocado).

## Sub-workflow invocado

- **Workflow invocado**: `Sincronizar turno con Calendar` (`EiYAShjmkhLNSSpj`).
- **Tools que expone**: N/A — sub-workflow lineal, no un agente con tools propias.
- **Input que espera**: `{ turno_id: number }`.
- **Output que devuelve**: `{ sync_exitosa: boolean, ... }`.

- **Notas / gotchas**: Idéntico en configuración al nodo homónimo de "Agendar turno" (paciente).

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
