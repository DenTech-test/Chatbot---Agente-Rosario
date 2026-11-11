# Nodo 11: Call 'Sincronizar turno con Calendar'

- **ID en n8n**: `f9915d6b-620f-44ad-bbe8-0bd3a0cd95e6`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3)
- **Nombre visible**: Call 'Sincronizar turno con Calendar'
- **Grupo funcional**: Sincronización con Google Calendar
- **Estado**: Productivo

- **Descripción**:
  Invoca al sub-workflow "Sincronizar turno con Calendar" para actualizar
  el evento de Google Calendar con el nuevo horario del turno.

- **Rol en el sistema**:
  Centraliza la lógica de sincronización con Calendar en un sub-workflow
  compartido, igual que "Agendar turno" y "Cancelar turno". Reemplazó al
  nodo `Actualizar evento` (HTTP Request directo, PATCH) que este workflow
  tenía antes.

- **Credenciales**:
  N/A (las credenciales de Google Calendar viven dentro del sub-workflow
  invocado).

- **Entradas**:
  - Viene de `Actualizar turno`.

- **Parámetros técnicos**:
  - `workflowId`: `EiYAShjmkhLNSSpj` (`Sincronizar turno con Calendar`)
  - `workflowInputs` (mapeo manual, `matchingColumns: ["turno_id"]`):
    - `turno_id` = `{{ $('Reagendar turno').item.json.turno_id }}`

- **Expresiones clave**:
  - `$('Reagendar turno').item.json.turno_id` → id del turno, del trigger
    original (no del resultado de `Actualizar turno`, que no devuelve el
    id en un campo `turno_id`).

- **Comportamiento**:
  Ejecuta el sub-workflow de forma síncrona y espera su respuesta.

- **Salidas**:
  - Lo que devuelva "Sincronizar turno con Calendar" (incluye
    `sync_exitosa`).
  - Va a `¿Sync exitosa?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Actualizar turno`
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
  describe la documentación archivada (`Archivo/Reagendar turno/nodes/11-actualizar-evento.md`,
  nodo HTTP Request PATCH) — ver "Discrepancias" en el node-list.

- **Historial de cambios**:
  - Fecha no registrada (entre 2026-08-07 y 2026-08-16): se reemplazó el
    HTTP Request directo por la llamada al sub-workflow compartido.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios.
  - 2026-11-11: revisada contra n8n (`updatedAt` `2026-10-28T02:48:35.015Z`, versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador); sin cambios.
