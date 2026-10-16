# Nodo 19: Call 'Consultar mis turnos'

- **ID en n8n**: `b47a735d-792d-4e37-845a-6cd8a3692034`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Call n8n Sub-Workflow Tool (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Consultar mis turnos'
- **Grupo funcional**: Tool del `AI Agent` de pacientes — traer los turnos vigentes del paciente
- **Estado**: Productivo

- **Descripción**:
  Le permite al `AI Agent` traer los turnos vigentes del paciente que
  escribe, incluidos `id`, `dentista_id` y `tratamiento_id` numéricos.

- **Rol en el sistema**:
  Es la fuente real de `turno_id` que necesitan `Call 'Cancelar turno'` y
  `Call 'Reagendar turno'` antes de actuar — sin ella, el agente tendría
  que inventar o adivinar cuál turno tocar.

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**: `cliente_id` fijo del ítem actual.

- **Parámetros técnicos**:
  - `description` (literal):
    ```text
    Devuelve los turnos vigentes del paciente que está escribiendo (id, fecha, hora, tratamiento, dentista, dentista_id y tratamiento_id). Usar siempre antes de cancelar o reagendar un turno, para conseguir el turno_id real. Al reagendar, el dentista_id y el tratamiento_id de ese turno son los que se pasan a Consultar disponibilidad, y su id va como excluir_turno_id.
    ```
  - `workflowId`: `SuvpnwCy2yUryDpF` ("Consultar mis turnos").
  - `workflowInputs` (`mappingMode: defineBelow`):
    - `cliente_id`: `={{ $('Preparar entrada').item.json.clienteId }}` (fijo).
  - `matchingColumns`: `["cliente_id"]`.

- **Expresiones clave**:
  - `{{ $('Preparar entrada').item.json.clienteId }}` → único input, fijo,
    el modelo no decide nada acá.

- **Comportamiento**: Se dispara antes de cancelar/reagendar (regla del
  prompt), o cuando el paciente pregunta directamente por sus turnos.

- **Salidas**: lista de turnos futuros confirmados con `id`, `fecha`,
  `hora_inicio`, `hora_fin`, `dentista_id`, `tratamiento_id`, `tratamiento`,
  `dentista` y `dia_semana`. Los tres IDs son números (`::int` en la query).
  Sin turnos: `{ sin_turnos: true, mensaje: "No tenés turnos confirmados a futuro." }`.

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` **y** `AI Agent(reintento)` (vía
    `ai_tool`, a los dos).

- **Manejo de errores (configuración)**: N/A (default de n8n).

- **Notas / gotchas**:
  - Único input, sin ningún `$fromAI` — el modelo no puede pasar ningún
    parámetro propio, siempre trae todos los turnos vigentes del
    `cliente_id` real.

- **Historial de cambios**:
  - 2026-10-16: `Archivo/cerebro del agente/planes/2026-10-16-reagendar-sin-ids.md` (tema 48); description publicado y salida con `dentista_id` y `tratamiento_id`; los tres IDs son números. Nodo leído del respaldo `respaldos-n8n/5ap95dap1xBGUVTw-2026-10-16-1328.json`, igual al publicado según el encargo; `updatedAt` de n8n-nativo: 2026-10-16T16:27:20.540Z.
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).

---

## Sub-workflow invocado

- **Workflow invocado**: `Consultar mis turnos` (`SuvpnwCy2yUryDpF`).
- **Tools que expone**: N/A — workflow simple (se documenta en el L3).
- **Input que espera**: `{ cliente_id: number }`.
- **Output que devuelve**: las filas o el item `sin_turnos` descritos en
  **Salidas**; contrato completo en `nodos/2-Paciente/Consultar mis turnos/workflow.md`.
  Para reagendar, `dentista_id`, `tratamiento_id` y `excluir_turno_id = id`
  se toman del turno devuelto en este mismo mensaje.
