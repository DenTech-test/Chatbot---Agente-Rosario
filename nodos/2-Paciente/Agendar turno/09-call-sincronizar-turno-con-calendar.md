# Nodo 09: Call 'Sincronizar turno con Calendar'

- **ID en n8n**: `60cff8fb-c5f5-4640-969b-991ff768f265`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3)
- **Nombre visible**: Call 'Sincronizar turno con Calendar'
- **Grupo funcional**: Sincronización con Google Calendar
- **Estado**: Productivo

- **Descripción**:
  Invoca al sub-workflow "Sincronizar turno con Calendar" para crear o
  actualizar el evento de Google Calendar del turno recién confirmado.

- **Rol en el sistema**:
  Centraliza la lógica de sincronización con Calendar en un único
  sub-workflow compartido (grupo `4-Compartidas`/`6-Calendar`, documentado
  en el L4), en vez de tener a "Agendar turno" llamando directo a la API de
  Google. Reemplazó a los nodos de creación de evento que este workflow
  tenía antes (ver "Notas / gotchas").

- **Credenciales**:
  N/A (las credenciales de Google Calendar viven dentro del sub-workflow
  invocado, no en este nodo).

- **Entradas**:
  - `id` — viene de `Preparar id para sync`.

- **Parámetros técnicos**:
  - `workflowId`: `EiYAShjmkhLNSSpj` (`Sincronizar turno con Calendar`)
  - `workflowInputs` (mapeo manual, `matchingColumns: ["turno_id"]`):
    - `turno_id` = `{{Number($json.id)}}`

- **Expresiones clave**:
  - `{{Number($json.id)}}` → castea el id a número explícitamente antes de
    pasarlo al sub-workflow.

- **Comportamiento**:
  Ejecuta el sub-workflow de forma síncrona y espera su respuesta antes de
  continuar.

- **Salidas**:
  - Lo que devuelva "Sincronizar turno con Calendar" (incluye
    `sync_exitosa`, evaluado por el nodo siguiente).
  - Va a `¿Sync exitosa?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Preparar id para sync`
  - Nodo(s) siguiente(s): `¿Sync exitosa?`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Sub-workflow invocado**:
  - **Workflow invocado**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`, grupo `6-Calendar`, documentado en el L4).
  - **Tools que expone**: N/A (no es un `toolWorkflow`, es un `Execute Workflow` normal — no lo invoca un AI Agent).
  - **Input que espera**: `{ turno_id: number }`.
  - **Output que devuelve**: incluye al menos `sync_exitosa` (boolean), consumido por `¿Sync exitosa?`. Detalle completo en el índice del grupo `6-Calendar` (L4).

- **Notas / gotchas**:
  Este nodo reemplaza al bloque de nodos que "Agendar turno" tenía antes
  para crear el evento directamente contra la API de Google Calendar
  (`Buscar calendario del dentista`, `Buscar nombre del paciente`, `Crear
  turno en Google Calendar`, `Guardar google_event_id`, más el nodo nativo
  deprecado `Create an event`) — ver "Discrepancias" en el node-list: la
  documentación archivada (`Archivo/Agendar turno/`) describe ese bloque
  directo, que ya no existe en el workflow real.

- **Historial de cambios**:
  - Fecha exacta no registrada en el proyecto (entre 2026-08-07, última
    documentación del bloque directo de Calendar, y 2026-08-23,
    `updatedAt` actual): se extrajo la integración con Google Calendar a un
    sub-workflow compartido.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
