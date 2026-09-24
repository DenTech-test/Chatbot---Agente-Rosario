# Nodo 05: Call 'Sincronizar turno con Calendar'

- **ID en n8n**: `99bf8004-94fc-4d86-a678-8e69a0f79e0d`
- **Workflow / archivo**: `"Cancelar turno"` (`PG4C3sSwatVgIMjx`)
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3)
- **Nombre visible**: Call 'Sincronizar turno con Calendar'
- **Grupo funcional**: Sincronización con Google Calendar
- **Estado**: Productivo

- **Descripción**:
  Invoca al sub-workflow "Sincronizar turno con Calendar" para borrar el
  evento de Google Calendar del turno cancelado.

- **Rol en el sistema**:
  Centraliza la lógica de sincronización con Calendar en un sub-workflow
  compartido, igual que "Agendar turno" y "Reagendar turno". Reemplazó al
  nodo `Borrar turno en Google Calendar` (HTTP Request directo, DELETE)
  que este workflow tenía antes.

- **Credenciales**:
  N/A (las credenciales de Google Calendar viven dentro del sub-workflow
  invocado).

- **Entradas**:
  - Viene de `Update rows in a table`.

- **Parámetros técnicos**:
  - `workflowId`: `EiYAShjmkhLNSSpj` (`Sincronizar turno con Calendar`)
  - `workflowInputs` (mapeo manual, `matchingColumns: ["turno_id"]`):
    - `turno_id` = `{{ $('When Executed by Another Workflow').item.json.turno_id }}`

- **Expresiones clave**:
  - `$('When Executed by Another Workflow').item.json.turno_id` → id del
    turno, tomado del trigger original.

- **Comportamiento**:
  Ejecuta el sub-workflow de forma síncrona y espera su respuesta. Con el
  turno ya en `estado = 'cancelado'`, el sub-workflow debe interpretar eso
  como "borrar el evento" (detalle de su propia lógica, documentado en el
  L4).

- **Salidas**:
  - Lo que devuelva "Sincronizar turno con Calendar" (incluye
    `sync_exitosa`).
  - Va a `¿Sync exitosa?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Update rows in a table`
  - Nodo(s) siguiente(s): `¿Sync exitosa?`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Sub-workflow invocado**:
  - **Workflow invocado**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`, grupo `6-Calendar`, documentado en el L4).
  - **Tools que expone**: N/A (`Execute Workflow` normal, no lo invoca un AI Agent).
  - **Input que espera**: `{ turno_id: number }`.
  - **Output que devuelve**: incluye al menos `sync_exitosa` (boolean). Detalle completo en el índice del grupo `6-Calendar` (L4).

- **Notas / gotchas**:
  Reemplaza al bloque directo contra la API de Google Calendar que
  describe la documentación archivada (`Archivo/Cancelar turno/nodes/06-borrar-turno-google-calendar.md`,
  nodo HTTP Request DELETE) — ver "Discrepancias" en el node-list.

- **Historial de cambios**:
  - Fecha no registrada (entre 2026-08-07 y 2026-08-15): se reemplazó el
    HTTP Request directo por la llamada al sub-workflow compartido.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
