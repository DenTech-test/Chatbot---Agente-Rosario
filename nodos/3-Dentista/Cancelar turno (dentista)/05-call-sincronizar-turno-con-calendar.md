# Nodo 05: Call 'Sincronizar turno con Calendar' (Cancelar turno (dentista))

- **ID en n8n**: `c113a265-13b6-4171-9a7c-e402c000a861`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3)
- **Nombre visible**: Call 'Sincronizar turno con Calendar'
- **Grupo funcional**: Sincronización con Google Calendar
- **Estado**: Productivo.

- **Descripción**:
  Invoca al sub-workflow compartido para borrar el evento del turno
  cancelado en el Google Calendar del dentista.

- **Rol en el sistema**:
  Reemplazó el `HTTP Request` directo (`Borrar turno en Google Calendar`, ver
  `_eliminados/`) por el sub-workflow compartido que también usan "Agendar
  turno"/"Reagendar turno" (paciente y dentista) — centraliza la integración
  con Calendar en un único lugar.

- **Credenciales**: N/A directamente (las tiene el sub-workflow).

- **Entradas**: ítem de `Traer turno` (vía `Update rows in a table`). Viene
  de: `Update rows in a table` (en paralelo con `Buscar contacto en Chatwoot
  (cancelar dentista)`).

- **Parámetros técnicos**:
  - `workflowId`: `EiYAShjmkhLNSSpj` ("Sincronizar turno con Calendar").
  - `workflowInputs` → `turno_id`: `={{ $('When Executed by Another Workflow').item.json.turno_id }}`.

- **Expresiones clave**:
  - `$('When Executed by Another Workflow').item.json.turno_id` → referencia
    directa al trigger, no al ítem actual.

- **Comportamiento**: Ejecuta el sub-workflow, que detecta que el turno está
  `cancelado` y borra el evento de Calendar correspondiente.

- **Salidas**: `{ sync_exitosa: boolean, ... }`. Va a: `¿Sync exitosa?`.

## Sub-workflow invocado

- **Workflow invocado**: `Sincronizar turno con Calendar` (`EiYAShjmkhLNSSpj`).
- **Tools que expone**: N/A — sub-workflow lineal.
- **Input que espera**: `{ turno_id: number }`.
- **Output que devuelve**: `{ sync_exitosa: boolean, ... }`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Update rows in a table`.
  - Nodo(s) siguiente(s): `¿Sync exitosa?`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: A diferencia de "Agendar turno (dentista)" y
  "Reagendar turno (dentista)", acá la sincronización corre en paralelo al
  aviso al paciente (no antes) — si falla, el paciente igual se entera de la
  cancelación (decisión 3 de `notificacion-acciones-dentista.md`).

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado, reemplazando el `HTTP Request`
    directo original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
