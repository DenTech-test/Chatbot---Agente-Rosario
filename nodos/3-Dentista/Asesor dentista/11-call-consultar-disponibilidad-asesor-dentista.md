# Nodo 11: Call 'Consultar disponibilidad' (Asesor dentista)

- **ID en n8n**: `c43594dc-d83d-4b86-a0b3-c95f1c528e8e`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Call n8n Sub-Workflow Tool (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Consultar disponibilidad'
- **Grupo funcional**: Tool del `AI Agent` — apoyo de los pipelines 5 (reagendar) y 6 (agendar)
- **Estado**: Productivo. El gap de `hora_deseada` que tenía esta tool (ver
  historial) está cerrado.

- **Descripción**:
  Le permite al `AI Agent` chequear los horarios libres del dentista antes
  de reagendar o agendar un turno, reusando el sub-workflow compartido
  `Consultar disponibilidad` (el mismo que usan los pacientes).

- **Rol en el sistema**:
  Evita que el agente asuma que un horario está libre sin comprobarlo — es
  el mismo principio de "nunca inventar disponibilidad" que ya aplica del
  lado paciente.

- **Credenciales**: N/A directamente (las tiene el sub-workflow).

- **Entradas**: ítem actual (`dentista_id`) + `tratamiento_id`, `fecha`,
  `hora_deseada` decididos por el modelo.

- **Parámetros técnicos**:
  - `description`: "Devuelve los horarios libres del dentista que está
    escribiendo para un tratamiento en una fecha puntual. Usar SIEMPRE antes
    de reagendar, para ofrecer horarios reales — nunca inventar
    disponibilidad. Parámetros: tratamiento_id, fecha (YYYY-MM-DD), y
    opcionalmente hora_deseada (HH:MM) cuando el dentista/paciente propuso
    una hora puntual ese día.

    Si mandás hora_deseada, la respuesta incluye el campo
    hora_deseada_disponible (true/false): usá SIEMPRE ese campo para decidir
    si esa hora puntual está libre o no, nunca lo infieras vos mirando la
    lista de slots — ya viene calculado. Si se propusieron varias horas
    puntuales (mismo día o días distintos), llamá a esta herramienta una vez
    por cada hora, con su fecha y hora_deseada correspondiente, y citá el
    hora_deseada_disponible de cada llamada por separado — nunca asumas que
    una hora está disponible porque otra del mismo pedido lo esté.

    El campo slots sigue trayendo horarios alternativos libres ese día, para
    ofrecer opciones cuando la hora propuesta no está disponible o cuando no
    se pidió una hora puntual."
  - `workflowId`: `O0HPAy2gzbT3uveh` ("Consultar disponibilidad").
  - `workflowInputs` → `dentista_id`: `={{ $json.dentista_id }}` (fijo); los
    otros 3, en modo IA, literales:
    - `tratamiento_id`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('tratamiento_id', \`\`, 'number') }}`
    - `fecha`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('fecha', \`\`, 'string') }}`
    - `hora_deseada`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('hora_deseada', \`\`, 'string') }}`

- **Expresiones clave**:
  - `{{ $json.dentista_id }}` → fijo, nunca decidido por el modelo.
  - `$fromAI('hora_deseada', ``, 'string')` (ver "Parámetros técnicos") →
    nuevo respecto a la versión documentada por el L0: hoy sí mapea este
    campo.

- **Comportamiento**: Se dispara en los pipelines 5 (reagendar) y 6 (agendar
  un turno nuevo), antes de confirmar el horario nuevo con el dentista.

- **Salidas**: `{ fecha, hora_deseada, hora_deseada_disponible, slots: [...] }`
  — a diferencia de la versión anterior, `hora_deseada` ya no llega siempre
  `null`: refleja lo que mandó el modelo.

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_tool`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Gap cerrado**: el L0 heredó una nota que documentaba esta tool sin
    mapear `hora_deseada` (gap detectado el 2026-08-11, pendiente desde
    entonces). Confirmado contra n8n real (24/09): el gap ya no existe — la
    tool mapea `hora_deseada` vía `$fromAI` y la `description` instruye
    explícitamente sobre `hora_deseada_disponible`. No hay ningún plan en el
    repo que documente cuándo se cerró (no aparece en
    `agenda-dentista-y-preview-afectados.md` ni en
    `cobertura-parcial-bloqueo.md`, los dos planes de fuente de este lote).

- **Historial de cambios**:
  - 2026-08-09/10: nodo creado (paso 6.7), apuntando al sub-workflow compartido.
  - 2026-08-11: el sub-workflow invocado (`Consultar disponibilidad`) se
    extendió con `hora_deseada`/`hora_deseada_disponible`; esta tool **no**
    se actualizó para usarlo en ese momento (gap documentado por el L0).
  - 2026-09-2x (fecha exacta sin registro en el repo): `hora_deseada`
    agregada al mapeo de `workflowInputs` y a la `description`, cerrando el
    gap.
  - 2026-09-24 (L5): nota reescrita, renumerada de 09 a 11. Verificado
    contra n8n (updatedAt 2026-09-23T15:05:14.818Z): gap cerrado.
  - 2026-09-24 (L5b, corrección post-auditoría): completados los 3
    `$fromAI(...)` literales de `tratamiento_id`/`fecha`/`hora_deseada`
    (antes abreviados), verificado contra n8n modo `filtered`; sacada la
    referencia a una fila de "A confirmar con Dueño" que no existía en el
    node-list.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-28T20:27:48.537Z); sin cambios.
  - 2026-09-28: corrección post-auditoría (L11b): la línea de revisión contra n8n estaba al final de "Sub-workflow invocado"; movida acá.

## Sub-workflow invocado

- **Workflow invocado**: `Consultar disponibilidad` (`O0HPAy2gzbT3uveh`) — compartido con "Cerebro del agente", no exclusivo de este agente.
- **Tools que expone**: N/A — sub-workflow de cálculo (Postgres + Code), no un agente con tools propias.
- **Input que espera**: `{ dentista_id: number, tratamiento_id: number, fecha: string, hora_deseada?: string }`.
- **Output que devuelve**: `{ fecha, hora_deseada, hora_deseada_disponible, slots: [{hora_inicio, hora_fin}, ...] }`.
