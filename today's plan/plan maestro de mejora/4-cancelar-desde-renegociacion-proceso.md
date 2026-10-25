# Proceso de investigación — 2026-09-08

Bitácora del Documento 4 (`4-cancelar-desde-renegociacion.md`). Un ítem por
decisión de la sección "Decisiones (con el porqué)" del plan principal, mismo
orden y título corto. No se lee por defecto — sólo cuando Dueño pregunta el porqué
de una decisión.

### 0. Reconstrucción del bug

- `n8n_health_check` (diagnostic): MCP n8n conectado a PROD
  `https://<N8N_HOST>`, n8n 2.65.1.
- `n8n_executions` action=list sobre `PG4C3sSwatVgIMjx` ("Cancelar turno"): una
  sola ejecución retenida, la 7528 del 2026-09-06 → confirmó que la cancelación
  **no** se ejecutó el 2026-09-08.
- `n8n_executions` action=list + get (mode=full, includeInputData) sobre
  `5ap95dap1xBGUVTw`: ejec. 7716 ("hola quiero cancelar mi turno"), 7720
  ("quiero cancelar. no voy a poder asistir"), 7724 ("dsle muchas gracias"),
  todas de conversation_id 7, cliente 13 (Dueño). En las 3: `Buscar renegociación
  activa` devolvió `{ id: 16, turno_id: 91, dentista_id: 9, tratamiento_id: 1 }`,
  `If: ¿tiene renegociación activa?` → rama `true` → `Call 'Renegociación de
  turno'`. El `AI Agent` normal del Cerebro nunca corrió.
- `n8n_executions` get (mode=full) sobre `qaIjHARdOqVI2nIt`: ejec. 7721 → el `AI
  Agent` respondió *"Entiendo, Dueño. Queda cancelado; cuando puedas, escribinos
  y buscamos una nueva fecha."* y salió por `HTTP Request` (WhatsApp) +
  `Insertar mensaje assistant`. Ningún nodo Postgres de UPDATE de turnos, ningún
  `Call` a "Cancelar turno". Ejec. 7725 ("dsle muchas gracias") → `NO_RESPONDER`.
- `n8n_get_workflow` mode=structure sobre `qaIjHARdOqVI2nIt`: 15 nodos; como
  `ai_tool` sólo `Call 'Reagendar turno'` y `Call 'Consultar disponibilidad'`.
  Confirmado: no hay herramienta de cancelación.
- `n8n_get_workflow` mode=filtered sobre `5ap95dap1xBGUVTw`, nodo `Buscar
  renegociación activa`: query
  `WHERE r.cliente_id = $1 AND r.estado = 'pendiente' ORDER BY r.created_at DESC
  LIMIT 1`. Sin cota de tiempo ni de relación con el mensaje. `If: ¿tiene
  renegociación activa?` condiciona sobre `$json.id !== undefined`.
- Supabase `execute_sql`:
  - `turnos` últimas 30 filas → turno 91 (2026-09-15 10:00, tratamiento 1,
    `google_event_id` dcbf4pp6…) y turno 90 (2026-09-17 10:00, tratamiento 3)
    ambos `confirmado`, `updated_at` 2026-09-06 21:09 (sin tocar). Son los "2
    turnos pendientes" que ve Dueño en el calendario.
  - `renegociaciones_activas` → una sola fila: `id 16`, `turno_id 91`,
    `cliente_id 13`, `estado 'pendiente'`, `created_at 2026-09-07 18:53:31`,
    `conversation_id NULL`. Coincide con el retest de `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`
    (ejec. 7647-7672 de `5ap95dap1xBGUVTw` / `qaIjHARdOqVI2nIt` del 2026-09-07
    ~18:5x).

### 1. Herramienta real de cancelación en el agente, no guardrail solo

- Comparación de las 3 opciones (guardrail solo / tool ya / híbrido) contra la
  queja textual de Dueño ("no sé qué turno cancelé porque en el calendario siguen
  mis 2 turnos pendientes"). Criterio de resultado: la respuesta del bot tiene
  que ser verdadera en el momento en que la da y el estado del sistema correcto
  al instante. Guardrail solo / híbrido dejan una ventana de hasta 72 h (hasta
  que corre el barrido de `renegociacion-vencida.md`) con el turno `confirmado`
  en un día bloqueado. Dueño eligió "tool de cancelar ya" (mensaje del
  2026-09-08).

### 2. Reutilizar "Cancelar turno" (`PG4C3sSwatVgIMjx`) como sub-workflow, sin tocarlo

- `today's plan/renegociacion-vencida.md` decisión 4: mismo criterio ("Cancelar
  turno" ya verifica `confirmado`, pasa a `cancelado`, borra el evento de
  Calendar vía "Sincronizar turno con Calendar", avisa por Telegram si falla).
- `n8n_get_workflow` mode=structure sobre `PG4C3sSwatVgIMjx`: 9 nodos. Su input
  es `turno_id` + `cliente_id`. Ya lo llama el barrido `Lrwhqj6rgUkI7zDc`
  ("Vencer renegociaciones") con esa misma firma.

### 3. Wrapper "Cancelar turno (renegociación)", no colgar el cierre dentro de `PG4C3sSwatVgIMjx`

- `PG4C3sSwatVgIMjx` es consumido por el Cerebro (cancelación directa del
  paciente, `n8n_list_workflows` + rol en `project status/inventario-flujos-2026-09-06.md`),
  el barrido `renegociacion-vencida.md` y el lado dentista (`Cancelar turno
  (dentista)` `dOYqA4iAM1OVenKT` es otro workflow, pero el patrón de "no acoplar
  lógica de un dominio dentro de una capacidad compartida" aplica igual).
- Patrón "un sub-workflow por capacidad": `AGENTS.md` → "Flujos activos en
  paralelo" + `REFERENCES.md` (patrón de sub-agentes/sub-workflows separados).

### 4. El cierre de la fila lo hace un nodo determinístico, no el modelo

- `n8n_get_workflow` mode=structure sobre `ffX2QZ5G98mx0J4U` ("Reagendar
  turno"): nodo `Cerrar renegociación si corresponde` (Postgres) colgado de la
  rama de sync exitosa, cierra la fila sin depender del modelo.
- `today's plan/renegociacion-vencida.md` nodo `Marcar renegociación vencida`:
  `UPDATE ... WHERE id = $1 AND estado = 'pendiente' RETURNING id` como guarda de
  carrera. Se replica el mismo patrón acá con `WHERE turno_id = $1`.
- `today's plan/fix-enrutamiento-renegociacion.md` decisión 1: el proyecto
  resuelve el control de flujo con nodos determinísticos, no con la memoria del
  modelo.

### 5. Estado nuevo `cancelada` en `renegociaciones_activas`, no reusar `resuelta`

- Supabase `execute_sql` sobre `pg_constraint` / `pg_get_constraintdef` de
  `renegociaciones_activas`: `renegociaciones_activas_estado_check` =
  `CHECK (estado = ANY (ARRAY['pendiente','resuelta','vencida']))`. `vencida` ya
  está (lo agregó la migración de `renegociacion-vencida.md`, confirmado en su
  paso 1). Falta `cancelada`.
- `today's plan/renegociacion-vencida.md` migración + nota del índice único
  parcial `renegociaciones_activas_turno_pendiente_uk` (`WHERE estado =
  'pendiente'`): pasar una fila fuera de `pendiente` la saca del índice y libera
  el turno — comportamiento deseado, no se toca el índice.

### 6. Prompt de Renegociación → v6

- Lectura de `prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md`
  v5 (vivo en n8n = v4; v5 en cola): `## Identidad y rol` enmarca todo como
  "reprogramar un turno suyo que se tuvo que mover"; `## Reglas` 1-7 son todas
  sobre ofrecer/confirmar un horario nuevo o cerrar la charla; regla 4
  "priorizá no perderlo como paciente". No hay ninguna regla para "el paciente
  quiere cancelar del todo" ni prohibición de afirmar acciones sin herramienta.
- El encabezado del prompt ya lista un patrón de "requisito antes de pegar"
  (inputs `dentista_id`/`tratamiento_id` fijos en `Call 'Consultar
  disponibilidad'`) que se replica para la tool nueva.

### 7. El defecto 1 se cierra con los planes que ya existen + limpieza inmediata

- `today's plan/fix-enrutamiento-renegociacion.md`: guarda
  `en_espera_primera_respuesta` (columna nueva, default `true`, el Cerebro la
  apaga tras usarla una vez). Como la fila 16 se creó en el retest de ayer y ya
  disparó "Renegociación de turno" entonces, su pase ya estaría gastado → con
  esta guarda aplicada, los 3 mensajes de hoy habrían ido al Cerebro normal.
- `today's plan/renegociacion-vencida.md` "Próximos pasos" paso 4: ya lista
  explícitamente "limpiar / repurposar la fila `pendiente` `id=16` (turno 91,
  data vieja del retest de `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`, sin
  `conversation_id`): hoy no matchea el WHERE [del barrido], pero cruza las 72 h
  el 2026-09-10 ~15:53". El paso 0 de este plan adelanta esa limpieza.
- `AGENTS.md` "Caso especial — cambios de estructura": agregar un 4º documento a
  `plan maestro de mejora/` (cuyo `_LEEME.md` enumera 3 hermanos) es cambio de
  estructura → se consultó a Dueño; eligió "Documento 4 nuevo".

### Patrón sub-workflow sin respuesta (nodo `Respuesta OK`)

- Memoria del proyecto `project_patron_subworkflow_sin_respuesta`: un
  `toolWorkflow` que devuelve 0 filas → "The workflow did not return a response"
  → el agente lo lee como "error del sistema". Fix estándar: `alwaysOutputData`
  en el nodo previo + un nodo que siempre emite un item explícito. Acá el
  `UPDATE ... WHERE estado = 'pendiente'` puede tocar 0 filas (carrera), así que
  el wrapper cierra con un `Set` `Respuesta OK` (`{ cancelado: true }`).
