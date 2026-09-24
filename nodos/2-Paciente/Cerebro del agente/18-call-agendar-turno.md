# Nodo 18: Call 'Agendar turno'

- **ID en n8n**: `d99228bd-ae31-4ee5-81ba-7e107d327d35`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Call n8n Sub-Workflow Tool (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Agendar turno'
- **Grupo funcional**: Tool del `AI Agent` de pacientes — agendar un turno nuevo
- **Estado**: Productivo

- **Descripción**:
  Le permite al `AI Agent` agendar un turno nuevo para el paciente que
  escribe, una vez que ya eligió dentista, tratamiento, fecha y horario y
  los confirmó.

- **Rol en el sistema**:
  Es la única forma en que el bot puede crear un turno real — sin esta
  tool, el agente no tendría manera de convertir una conversación en un
  registro en `turnos`.

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**: `cliente_id` fijo del ítem actual, más 4 parámetros que
  decide el modelo.

- **Parámetros técnicos**:
  - `description`: "Agenda un turno nuevo para el paciente que está
    escribiendo, una vez que ya eligió dentista, tratamiento, fecha y
    horario y los confirmó. Usar solo después de haber consultado
    disponibilidad para ese horario. Parámetros: dentista_id (número),
    tratamiento_id (número), fecha (YYYY-MM-DD), hora_inicio (HH:MM). El
    cliente_id se completa solo. Devuelve si el turno quedó confirmado o
    si el horario ya no está disponible."
  - `workflowId`: `mzjO31ZGj9opz0d4` ("Agendar turno").
  - `workflowInputs` (`mappingMode: defineBelow`):
    - `cliente_id`: `={{ $('Preparar entrada').item.json.clienteId }}` (fijo, no `$fromAI`).
    - `tratamiento_id`: `={{ $fromAI('tratamiento_id', ``, 'number') }}`.
    - `dentista_id`: `={{ $fromAI('dentista_id', ``, 'number') }}`.
    - `fecha`: `={{ $fromAI('fecha', ``, 'string') }}`.
    - `hora_inicio`: `={{ $fromAI('hora_inicio', ``, 'string') }}`.
  - `matchingColumns`: `[]`.

- **Expresiones clave**:
  - `{{ $('Preparar entrada').item.json.clienteId }}` → el `cliente_id`
    nunca lo decide el modelo, siempre viene del ítem real.
  - `$fromAI('tratamiento_id', ``, 'number')` (y los otros 3) → los 4
    parámetros de negocio los completa el modelo, tipados.

- **Comportamiento**: Se dispara cuando el modelo decide que corresponde
  (pipeline "2. Agendar un turno" del prompt), ejecuta "Agendar turno" con
  el `cliente_id` fijo y los 4 datos del modelo.

- **Salidas**: confirmación del turno agendado, o aviso de que el horario
  ya no está disponible (shape del sub-workflow "Agendar turno").

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` **y** `AI Agent(reintento)` (vía
    `ai_tool`, a los dos).

- **Manejo de errores (configuración)**: N/A (default de n8n).

- **Notas / gotchas**:
  - `matchingColumns: []` (vacío) — a diferencia de otras tools de este
    workflow que sí declaran una columna de match (ver `19-call-consultar-mis-turnos.md`).

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).

---

## Sub-workflow invocado

- **Workflow invocado**: `Agendar turno` (`mzjO31ZGj9opz0d4`).
- **Tools que expone**: N/A — se documenta en el L3 (`2-Paciente`, las 5
  tools del paciente).
- **Input que espera**: `{ cliente_id, tratamiento_id, dentista_id, fecha,
  hora_inicio }`.
- **Output que devuelve**: confirmación del turno agendado o aviso de
  horario no disponible (detalle en la doc del L3).
