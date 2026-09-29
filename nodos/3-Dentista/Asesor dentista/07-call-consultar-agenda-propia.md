# Nodo 07: Call 'Consultar agenda propia'

- **ID en n8n**: `7ab992b9-6440-4e55-a184-0036ea41308e`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Call n8n Sub-Workflow Tool (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Consultar agenda propia'
- **Grupo funcional**: Tool del `AI Agent` — pipeline 1 (consultar agenda propia)
- **Estado**: Productivo. Reconectada desde "Cerebro del agente" sin cambios en su contenido.

- **Descripción**:
  Le permite al `AI Agent` traer los turnos vigentes del dentista que
  escribe (id, fecha, hora, tratamiento, paciente).

- **Rol en el sistema**:
  Es la única fuente de datos reales de turnos del dentista — sin ella, el
  agente tendría que inventar la agenda, algo explícitamente prohibido en
  el `systemMessage`. También es un prerrequisito de los pipelines 4 y 5
  (cancelar/reagendar), que la llaman primero para identificar el `turno_id`
  real antes de actuar.

- **Credenciales**: N/A directamente (las tiene el sub-workflow).

- **Entradas**: recibe el ítem actual del `AI Agent` (`$json.dentista_id`).

- **Parámetros técnicos**:
  - `description`: "Devuelve los turnos vigentes del dentista que está
    escribiendo (id, fecha, hora, tratamiento, paciente). Usar solo cuando
    quien escribe es rol=dentista y pregunta por su propia agenda/turnos. No
    pedir dentista_id, se completa solo."
  - `workflowId`: `OiYh8KSPIoyxcnIX` ("Consultar agenda propia").
  - `workflowInputs` → `dentista_id`: `={{ $json.dentista_id }}` (fijo, no
    `$fromAI` — el modelo nunca decide este valor).

- **Expresiones clave**:
  - `{{ $json.dentista_id }}` → toma el `dentista_id` real del trigger del
    workflow, no algo que el modelo pueda inventar o confundir.

- **Comportamiento**: Se dispara cuando el modelo decide que corresponde
  (pipeline 1, o como paso previo de los pipelines 4/5), ejecuta el sub-workflow
  con `dentista_id` fijo, y devuelve el resultado al `AI Agent` como
  contexto de la tool call.

- **Salidas**: lista de turnos vigentes del dentista (shape del sub-workflow
  `Consultar agenda propia`, sin cambios respecto al que ya usaba "Cerebro
  del agente").

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, se conecta por `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_tool`).

- **Manejo de errores (configuración)**: N/A (default de n8n).

- **Notas / gotchas**:
  - El sub-workflow en sí (`OiYh8KSPIoyxcnIX`) no se tocó en esta
    iniciativa — ya estaba construido y probado con datos reales desde el
    2026-08-07 (ver contexto en `asesor-dentista.md`). El único cambio acá
    es "quién la llama": antes era una tool de "Cerebro del agente", ahora
    de "Asesor dentista".
  - Reforzado en el `systemMessage` (pipelines 4 y 5) que hay que volver a
    llamar a esta tool en cada pedido de cancelar/reagendar, aunque ya se
    haya llamado antes en la misma conversación — el agente llegó a confiar
    en memoria vieja y no vio turnos nuevos creados después (hallazgo
    2026-08-11, ver `04-ai-agent-asesor-dentista.md`).

- **Historial de cambios**:
  - 2026-08-09/10: nodo creado (paso 6.3), apuntando al sub-workflow ya
    existente, `dentista_id` fijo.
  - 2026-09-24 (L5): nota revisada, renumerada de 05 a 07 (el `systemMessage`
    pasó de 6 reglas a 10 pipelines numerados; sin cambios de contenido en
    este nodo). Verificado contra n8n (updatedAt
    2026-09-23T15:05:14.818Z): `description` y mapeo sin cambios.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-28T20:27:48.537Z); sin cambios.
  - 2026-09-28: corrección post-auditoría (L11b): la línea de revisión contra n8n estaba al final de "Sub-workflow invocado"; movida acá.

## Sub-workflow invocado

- **Workflow invocado**: `Consultar agenda propia` (`OiYh8KSPIoyxcnIX`).
- **Tools que expone**: N/A — es un sub-workflow simple (Postgres query), no
  actúa como un agente con múltiples tools propias.
- **Input que espera**: `{ dentista_id: number }`.
- **Output que devuelve**: lista de turnos vigentes del dentista (id, fecha,
  hora, nombre del tratamiento, nombre del paciente) — no un `{ output: <texto> }`,
  es una tool intermedia, no la respuesta final.
