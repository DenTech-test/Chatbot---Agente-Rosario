# Nodo 20: Call 'Cancelar turno'

- **ID en n8n**: `eaac70f3-da5a-4aee-9b81-15833093701e`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Call n8n Sub-Workflow Tool (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Cancelar turno'
- **Grupo funcional**: Tool del `AI Agent` de pacientes — cancelar un turno existente
- **Estado**: Productivo

- **Descripción**:
  Le permite al `AI Agent` cancelar un turno existente del paciente que
  escribe, y borrar el evento del calendario asociado.

- **Rol en el sistema**:
  Es la única vía real de cancelación — sin ella, el agente solo podría
  prometer una cancelación sin ejecutarla (mismo patrón de bug que motivó
  `today's plan/plan maestro de mejora/4-cancelar-desde-renegociacion.md`
  del lado de Renegociación).

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**: `turno_id` decidido por el modelo (tomado de `Call
  'Consultar mis turnos'`) + `cliente_id` fijo.

- **Parámetros técnicos**:
  - `description`: "Cancela un turno existente y borra el evento del
    calendario. Usar solo después de llamar a Consultar mis turnos y de
    que el paciente confirme cuál cancelar. Parámetro: turno_id, tomado de
    la respuesta de Consultar mis turnos, nunca inventado."
  - `workflowId`: `PG4C3sSwatVgIMjx` ("Cancelar turno").
  - `workflowInputs` (`mappingMode: defineBelow`):
    - `turno_id`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('turno_id', ``, 'number') }}`.
    - `cliente_id`: `= {{ $('Preparar entrada').item.json.clienteId }}` (fijo).
  - `matchingColumns`: `["turno_id"]`.

- **Expresiones clave**:
  - `$fromAI('turno_id', ``, 'number')` → el único dato que decide el
    modelo, siempre tomado de una llamada previa a "Consultar mis turnos".

- **Comportamiento**: Se dispara solo después de que el paciente confirmó
  cuál turno cancelar (regla del prompt, pipeline "3. Cancelar un turno").

- **Salidas**: confirmación de cancelación (shape del sub-workflow
  "Cancelar turno").

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` **y** `AI Agent(reintento)` (vía
    `ai_tool`, a los dos).

- **Manejo de errores (configuración)**: N/A (default de n8n).

- **Notas / gotchas**:
  - **Detalle cosmético**: el campo `cliente_id` está mapeado como `= {{
    $('Preparar entrada').item.json.clienteId }}` — con un espacio entre
    el `=` y `{{`, a diferencia de otras tools de este mismo workflow que
    no tienen ese espacio. Se cita literal tal cual está en n8n; no cambia
    el comportamiento.

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).

---

## Sub-workflow invocado

- **Workflow invocado**: `Cancelar turno` (`PG4C3sSwatVgIMjx`).
- **Tools que expone**: N/A — se documenta en el L3.
- **Input que espera**: `{ turno_id: number, cliente_id: number }`.
- **Output que devuelve**: confirmación de cancelación — detalle en la
  doc del L3.
