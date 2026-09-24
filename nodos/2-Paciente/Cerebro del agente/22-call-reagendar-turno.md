# Nodo 22: Call 'Reagendar turno'

- **ID en n8n**: `946340a9-cd17-49c7-a62f-9d3965d3bca9`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Call n8n Sub-Workflow Tool (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Reagendar turno'
- **Grupo funcional**: Tool del `AI Agent` de pacientes — reagendar un turno existente
- **Estado**: Productivo

- **Descripción**:
  Le permite al `AI Agent` reagendar (cambiar fecha/hora de) un turno
  existente del paciente que escribe, y actualizar el evento del
  calendario asociado.

- **Rol en el sistema**:
  Junto con `Call 'Consultar mis turnos'` y `Call 'Consultar
  disponibilidad'`, cierra el flujo completo de reagendamiento sin que el
  agente tenga que inventar el turno ni el horario nuevo.

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**: `turno_id`, `nueva_fecha`, `nueva_hora_inicio` (decididos
  por el modelo) + `cliente_id` fijo.

- **Parámetros técnicos**:
  - `description`: "Reagenda (cambia fecha/hora de) un turno existente y
    actualiza el evento del calendario. Usar solo después de llamar a
    Consultar mis turnos y de que el paciente confirme cuál turno
    reagendar y a qué fecha/hora nueva. Si la nueva fecha/hora no fue
    chequeada antes, primero llamar a Consultar disponibilidad con el
    mismo dentista_id. Parámetros: turno_id (de Consultar mis turnos,
    nunca inventado), nueva_fecha (YYYY-MM-DD), nueva_hora_inicio
    (HH:MM)."
  - `workflowId`: `ffX2QZ5G98mx0J4U` ("Reagendar turno").
  - `workflowInputs` (`mappingMode: defineBelow`):
    - `turno_id`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('turno_id', ``, 'number') }}`.
    - `cliente_id`: `={{ $('Preparar entrada').item.json.clienteId }}` (fijo).
    - `nueva_fecha`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('nueva_fecha', ``, 'string') }}`.
    - `nueva_hora_inicio`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('nueva_hora_inicio', ``, 'string') }}`.
  - `matchingColumns`: `[]`.

- **Expresiones clave**:
  - `{{ $('Preparar entrada').item.json.clienteId }}` → único campo fijo,
    los otros 3 los decide el modelo.

- **Comportamiento**: Se dispara solo después de que el paciente confirmó
  turno y horario nuevo (regla del prompt, pipeline "4. Reagendar/cambiar
  un turno").

- **Salidas**: confirmación del turno reagendado (shape del sub-workflow
  "Reagendar turno").

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` **y** `AI Agent(reintento)` (vía
    `ai_tool`, a los dos).

- **Manejo de errores (configuración)**: N/A (default de n8n).

- **Notas / gotchas**: ninguna encontrada al documentar (nodo sin
  particularidades respecto al patrón general de las tools del workflow).

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).

---

## Sub-workflow invocado

- **Workflow invocado**: `Reagendar turno` (`ffX2QZ5G98mx0J4U`).
- **Tools que expone**: N/A — se documenta en el L3.
- **Input que espera**: `{ turno_id, cliente_id, nueva_fecha,
  nueva_hora_inicio }`.
- **Output que devuelve**: confirmación del reagendamiento — detalle en la
  doc del L3.
