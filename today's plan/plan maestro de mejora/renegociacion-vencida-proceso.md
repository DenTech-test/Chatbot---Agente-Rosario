# Proceso de investigación — 2026-09-05

Un ítem por cada decisión de la sección "Decisiones" de
`renegociacion-vencida.md`, mismo orden y título.

### 1. Barrido programado (`Schedule Trigger` cada hora), no chequeo por evento

Fuente:
- `mcp__n8n-mcp__n8n_list_workflows` (48 workflows) → precedentes de tarea
  programada: `JEBhk4uylKdWfKNZ` "Limpieza - Purgar memoria n8n_chat_histories"
  (activo), `JdPyPr0gZHzYdD3z` "Limpieza - Resumir y purgar mensajes_historial"
  (activo), `UOo3hU205nVtblCs` "Recordatorios de Turnos (Polling 24h y 2h)"
  (inactivo, de marzo).
- `mcp__n8n-mcp__n8n_get_workflow` (`JEBhk4uylKdWfKNZ`, mode `full`): patrón
  confirmado → `n8n-nodes-base.scheduleTrigger` v1.3 (`rule.interval` =
  `[{field:'hours'}]`) → `n8n-nodes-base.postgres` v2.6 `executeQuery`
  (candidatos) → `n8n-nodes-base.splitInBatches` v3 ("Loop sesiones") →
  procesamiento → salida `main[1]` de vuelta al loop. Credencial Postgres
  `BxgCJtUlvqAcshZQ` ("Postgres account").
- Descarte del nodo `Wait`: conocimiento de n8n — una espera larga deja una
  ejecución persistida pero frágil ante reinicios / límites de wait, y no
  cubre limpio el "nunca contesta".
- El ruteo por evento ("interpretar cuando el paciente contesta") ya está
  cubierto por `today's plan/fix-enrutamiento-renegociacion.md` (que descartó
  a propósito el clasificador por IA por mensaje).

### 2. Dos condiciones de vencimiento: 72 h desde la creación o turno ya pasado

Fuente:
- Número 72 h: decisión de Dueño en la conversación del 2026-09-05 ("48 h
  puede ser un problema puntual, 72 h ya es una banda / abandono").
- `mcp__supabase__execute_sql` sobre `information_schema.columns` de `turnos`:
  `fecha` = `date`, `hora_inicio` = `time without time zone` → habilita
  `(t.fecha + t.hora_inicio)` como `timestamp` de hora local {{CIUDAD}}.
- Segunda condición ("turno ya pasó"): sentido común, marcada en la
  conversación como caso a cubrir sin preguntar.

### 3. Plazo fijo de 72 h desde que se crea la renegociación

Fuente:
- Corrección explícita de Dueño (2026-09-05): el reloj **no** se reinicia con
  cada respuesta del paciente; es un plazo fijo desde que la cascada le
  escribe. (Descarta la versión anterior de esta decisión, que sellaba
  `updated_at` en cada mensaje procesado por "Renegociación de turno" — ese
  nodo nuevo se eliminó del plan.)
- `mcp__supabase__execute_sql` (`information_schema.columns` de
  `renegociaciones_activas`): `created_at` = `timestamp with time zone NOT
  NULL DEFAULT now()` → sirve como ancla del plazo sin tocar ningún workflow.

### 4. Al vencer: reutilizar "Cancelar turno", no cancelar al momento del bloqueo

Fuente:
- `mcp__n8n-mcp__n8n_get_workflow` (`PG4C3sSwatVgIMjx` "Cancelar turno", mode
  `full`): trigger `executeWorkflowTrigger` v1.2 con inputs `turno_id`
  (number) + `cliente_id` (number); `Traer turno` (Postgres, `SELECT t.id,
  t.dentista_id, t.google_event_id, c.google_calendar_id FROM turnos t JOIN
  clientes c ON c.id = t.dentista_id WHERE t.id=$1 AND t.cliente_id=$2 AND
  t.estado='confirmado'`); `Update rows in a table` (turnos, `estado` =
  `cancelado`, match por `id`); `Call 'Sincronizar turno con Calendar'`
  (`executeWorkflow` → `EiYAShjmkhLNSSpj`, input `turno_id`); `¿Sync exitosa?`
  (If sobre `sync_exitosa`) → en fallo `Avisar fallo de borrado en Calendar`
  (Telegram, chatId `<TELEGRAM_CHAT_ID>`, cred `Aviso de errores` /
  `MPve2V985WcfShFv`).
- `Archivo/Renegociación de turno/planes/2026-08-11.md`, decisión 6 y paso 6:
  el turno se mantiene `confirmado` durante la negociación justamente para que
  `Reagendar turno` (patient-facing) lo pueda mover por `turno_id`; el cierre
  `resuelta` lo hace el nodo `Cerrar renegociación si corresponde` con
  `UPDATE ... WHERE turno_id=$1 AND estado='pendiente'`.
- `mcp__supabase__execute_sql` (`information_schema.columns` de `turnos`):
  confirmada la columna `google_event_id` (`text`, nullable).

### 5. El paciente recibe un WhatsApp cuando su turno se cancela

Fuente:
- Corrección de Dueño (2026-09-05): "vencimiento en silencio" descartado — al
  cancelarle el turno hay que avisarle.
- `mcp__n8n-mcp__n8n_get_workflow` (`qaIjHARdOqVI2nIt`, mode `filtered` sobre
  `HTTP Request` e `Insertar mensaje assistant`):
  - Envío a Chatwoot: `POST
    https://<CHATWOOT_HOST>/api/v1/accounts/{{accountId}}/conversations/{{conversationId}}/messages`,
    `httpHeaderAuth` genérico, header `Content-Type: application/json`, body
    param `content`, credencial `Header Auth - Agent Bot (Recepción Anterior)`
    (`FYcxpI51skYx27JV`).
  - Historial: `INSERT INTO mensajes_historial (conversation_id, telefono,
    rol, contenido) VALUES ($1, $2, 'assistant', $3)`.
- `account_id` fijo en `1`: confirmado como única cuenta de Chatwoot del
  proyecto en `Archivo/Renegociación de turno/planes/2026-08-11.md` (paso 2)
  y usado así en "Detectar turnos afectados".

### 6. Aclaración del plazo en el mensaje de apertura de la cascada

Fuente:
- `Archivo/Renegociación de turno/planes/2026-08-11.md` (decisión 4 y paso 3):
  el primer mensaje lo genera el `AI Agent` de "Renegociación de turno" a
  partir de un `content` sintético `[SISTEMA] ... Iniciá la conversación ...`
  que le pasa `Call 'Renegociación de turno'` con `es_inicio = true`.
- `mcp__n8n-mcp__n8n_get_workflow` (`QQNHlE4sFH5Lt74l`, mode `filtered`):
  confirmado el texto actual de ese `content` en el nodo `Call 'Renegociación
  de turno'`. La aclaración va en el systemMessage del `AI Agent`
  (`prompt-renegociacion-turno.md`), no en el `content`.
- Dueño en la conversación: ambivalente ("no sé si poner una aclaración...
  pero es más o menos lo mismo") → se decide incluirla por ser expectativa
  correcta y de bajo costo.

### 7. Vuelta tardía: nota de contexto al bot normal (Parte B)

Fuente:
- `mcp__n8n-mcp__n8n_get_workflow` (mode `filtered`) sobre los nodos
  `Postgres Chat Memory`:
  - `qaIjHARdOqVI2nIt`: `@n8n/n8n-nodes-langchain.memoryPostgresChat` v1.4,
    `sessionIdType: customKey`, `sessionKey = {{ $json.conversation_id }}`,
    `contextWindowLength: 25`, cred `BxgCJtUlvqAcshZQ`.
  - `5ap95dap1xBGUVTw`: misma versión, `sessionKey = {{
    $json.conversationId.toString() }}`, `contextWindowLength: 25`, misma cred.
  → mismo `session_id` efectivo (el nodo estringa la clave), memoria
  compartida entre los dos agentes.
- Elección "con nota de contexto" (sobre "mínimo, sin nota"): `AskUserQuestion`
  respondida por Dueño el 2026-09-05.
- Patrón de la nota: `today's plan/fix-enrutamiento-renegociacion.md`, campo
  `notaRenegociacionPendiente` en `Edit Fields` (mismo enfoque, distinto
  `estado`).

### 8. La Parte B se coordina con `fix-enrutamiento-renegociacion.md`

Fuente:
- `today's plan/fix-enrutamiento-renegociacion.md`, sección "Nodos,
  parámetros...": ese plan reescribe la query de `Buscar renegociación
  activa`, agrega una condición al `If: ¿tiene renegociación activa?`
  (`en_espera_primera_respuesta === true`), y agrega
  `notaRenegociacionPendiente` a `Edit Fields`.
- `mcp__n8n-mcp__n8n_get_workflow` (`5ap95dap1xBGUVTw`, mode `filtered`):
  estado actual de esos nodos —
  - `Buscar renegociación activa`: `SELECT r.id, r.turno_id, r.dentista_id,
    t.tratamiento_id FROM renegociaciones_activas r JOIN turnos t ON t.id =
    r.turno_id WHERE r.cliente_id = $1 AND r.estado = 'pendiente' ORDER BY
    r.created_at DESC LIMIT 1`, `alwaysOutputData: true`.
  - `Edit Fields`: `n8n-nodes-base.set` v3.4, assignments `conversationId` y
    `accountId` (number), leídos de `Preparar entrada`.
  → los dos planes tocan los mismos 3 nodos; se construyen juntos o este
  sobre la versión que deje el otro.
