# Nodo 12: Call 'Consultar bloqueos propios'

- **ID en n8n**: `2051fd34-78d6-4ff7-830c-75824e5e1f4b`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Call n8n Sub-Workflow Tool (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Consultar bloqueos propios'
- **Grupo funcional**: Tool del `AI Agent` — pipeline 2 (consultar bloqueos activos) y prerrequisito de pasos condicionales de los pipelines 3, 5 y 6
- **Estado**: Productivo

- **Descripción**:
  Le permite al `AI Agent` traer los bloqueos de agenda vigentes del
  dentista que escribe (vacaciones, licencias, imprevistos), invocando el
  sub-workflow simple `Consultar bloqueos propios`.

- **Rol en el sistema**:
  Es la fuente de datos de bloqueos: sin ella el agente no podría contestar
  "¿qué bloqueos tengo?" ni chequear un solapamiento antes de bloquear un
  rango nuevo (pipeline 3, paso 4), ni explicarle al dentista por qué un día
  no tiene disponibilidad cuando la causa es un bloqueo propio en vez de
  agenda llena (regla dura "Explicar bloqueo propio cuando no hay
  disponibilidad", referida desde los pipelines 5 y 6).

- **Credenciales**: N/A directamente (las tiene el sub-workflow).

- **Entradas**: recibe el ítem actual del `AI Agent` (`$json.dentista_id`).

- **Parámetros técnicos**:
  - `description`: "Devuelve los bloqueos activos (licencia/vacaciones/
    imprevisto) del dentista que está escribiendo, desde hoy en adelante
    (id, fecha, hora, motivo). Usar cuando pregunta qué bloqueos/licencias
    tiene, o si un día puntual ya está bloqueado. No pedir dentista_id, se
    completa solo."
  - `workflowId`: `939oGHOgnuYil45K` ("Consultar bloqueos propios").
  - `workflowInputs` → `dentista_id`: `={{ $json.dentista_id }}` (fijo, no
    `$fromAI`).

- **Expresiones clave**:
  - `{{ $json.dentista_id }}` → fijo, no lo decide el modelo.

- **Comportamiento**: Se dispara en el pipeline 2 (consulta directa), en el
  pipeline 3 paso 4 (chequear solapamiento antes de confirmar un bloqueo
  nuevo), y como paso condicional de los pipelines 5 y 6 cuando "Consultar
  disponibilidad" no devuelve ningún horario libre.

- **Salidas**: lista de bloqueos vigentes del dentista (id, fecha,
  hora_inicio, hora_fin, motivo), o `{ sin_bloqueos: true, mensaje }` si no
  tiene ninguno.

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, se conecta por `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_tool`).

- **Manejo de errores (configuración)**: N/A (default de n8n).

- **Notas / gotchas**:
  - El `systemMessage` refuerza explícitamente (regla dura 6) que
    `sin_bloqueos: true` o lista vacía **no** es un error del sistema, sino
    la respuesta normal de "no tiene ningún bloqueo" — ver
    `04-ai-agent-asesor-dentista.md`.

- **Historial de cambios**:
  - 2026-09-16 (`today's plan/agenda-dentista-y-preview-afectados.md` /
    `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`, según los "Próximos pasos" ambos planes
    listan a "Asesor dentista" con esta tool ya agregada): nodo creado —
    fecha exacta no registrada en ningún plan del repo consultado en este
    lote, reconectada desde un diseño anterior donde la tool ya existía para
    otro propósito (ver `939oGHOgnuYil45K` en la sección "3-Dentista" del
    node-list, creada el 2026-08-11).
  - 2026-09-24 (L5): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T15:05:14.818Z).
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-28T20:27:48.537Z); sin cambios.
  - 2026-09-28: corrección post-auditoría (L11b): la línea de revisión contra n8n estaba al final de "Sub-workflow invocado"; movida acá.

## Sub-workflow invocado

- **Workflow invocado**: `Consultar bloqueos propios` (`939oGHOgnuYil45K`).
- **Tools que expone**: N/A — sub-workflow simple (Postgres + Code), no un
  agente con tools propias.
- **Input que espera**: `{ dentista_id: number }`.
- **Output que devuelve**: lista de bloqueos (`id`, `fecha`, `hora_inicio`,
  `hora_fin`, `motivo`), o `{ sin_bloqueos: true, mensaje }`.
