# Nodo 15: Call 'Consultar turnos afectados por bloqueo'

- **ID en n8n**: `6554cc59-4f3a-4035-a586-3b3140e6bb74`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Call n8n Sub-Workflow Tool (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Consultar turnos afectados por bloqueo'
- **Grupo funcional**: Tool del `AI Agent` — pipeline 3 (bloquear un horario / no atender un día), paso 2 ("preview" de a quién afecta)
- **Estado**: Productivo

- **Descripción**:
  Le permite al `AI Agent` mostrarle al dentista, antes de confirmar un
  bloqueo, exactamente qué turnos confirmados caen dentro del rango que va a
  bloquear — invocando el sub-workflow nuevo "Consultar turnos afectados por
  bloqueo".

- **Rol en el sistema**:
  Cierra el gap que motivó `today's plan/agenda-dentista-y-preview-afectados.md`:
  antes de esta tool, el pipeline 3 no tenía forma de anticiparle al
  dentista a quién iba a afectar un bloqueo (ni de contar bien los turnos
  cuando el último día del rango es parcial) — el dentista bloqueaba a
  ciegas y recién después se enteraba, indirectamente, de qué pacientes se
  habían visto afectados por la cascada de renegociación.

- **Credenciales**: N/A directamente (las tiene el sub-workflow).

- **Entradas**: ítem actual (`dentista_id`) + `fecha_inicio`, `fecha_fin`,
  `hora_inicio`, `hora_fin` decididos por el modelo.

- **Parámetros técnicos**:
  - `description`: "Dado un rango de bloqueo (fecha_inicio, fecha_fin y
    opcionalmente hora_inicio/hora_fin), devuelve cantidad y afectados: los
    turnos confirmados que realmente quedan dentro del bloqueo, respetando
    la hora de corte del primer y último día. cantidad: 0 es respuesta
    válida, no un error."
  - `workflowId`: `PNAjDFEmBDfemoZP` ("Consultar turnos afectados por
    bloqueo").
  - `workflowInputs` → `dentista_id`: `={{ $json.dentista_id }}` (fijo); los
    otros 4, en modo IA, literales:
    - `fecha_inicio`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('fecha_inicio', \`\`, 'string') }}`
    - `fecha_fin`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('fecha_fin', \`\`, 'string') }}`
    - `hora_inicio`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('hora_inicio', \`\`, 'string') }}`
    - `hora_fin`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('hora_fin', \`\`, 'string') }}`

- **Expresiones clave**:
  - `{{ $json.dentista_id }}` → fijo.

- **Comportamiento**: Se dispara en el pipeline 3, paso 2, con el rango que
  el dentista quiere bloquear — antes de que confirme nada.

- **Salidas**: `{ cantidad: number, afectados: [{ turno_id, fecha,
  hora_inicio, hora_fin, tratamiento, paciente, dia_semana }, ...] }`.

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_tool`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - El `systemMessage` (pipeline 3, paso 2) es explícito en que el agente no
    debe agregar ni sacar turnos por su cuenta del `afectados` que devuelve
    esta tool, ni tratar `cantidad: 0` como error — mismo patrón de "regla
    dura 6" que las demás tools de consulta.
  - El sub-workflow invocado calcula `dia_semana` con `Intl.DateTimeFormat`
    (mismo patrón que "Consultar agenda propia") para que el modelo nunca
    tenga que calcular el día de la semana él mismo (regla dura 3 del
    `systemMessage`).

- **Historial de cambios**:
  - 2026-09-16 (`today's plan/agenda-dentista-y-preview-afectados.md`, paso
    3): nodo creado, apuntando al sub-workflow nuevo
    `PNAjDFEmBDfemoZP`.
  - 2026-09-24 (L5): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T15:05:14.818Z).
  - 2026-09-24 (L5b, corrección post-auditoría): completados los 4
    `$fromAI(...)` literales (antes abreviados), verificado contra n8n modo
    `filtered`.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-28T20:27:48.537Z); sin cambios.
  - 2026-09-28: corrección post-auditoría (L11b): la línea de revisión contra n8n estaba al final de "Sub-workflow invocado"; movida acá.

## Sub-workflow invocado

- **Workflow invocado**: `Consultar turnos afectados por bloqueo`
  (`PNAjDFEmBDfemoZP`).
- **Tools que expone**: N/A — sub-workflow simple (Postgres + Code).
- **Input que espera**: `{ dentista_id: number, fecha_inicio: string, fecha_fin: string, hora_inicio?: string, hora_fin?: string }`.
- **Output que devuelve**: `{ cantidad: number, afectados: [...] }`.
