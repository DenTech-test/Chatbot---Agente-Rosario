# Índice del flujo: Renegociación de turno

## Visión global

Fase 3 del plan maestro del "Asesor Dentista": cuando un dentista bloquea una franja de agenda (workflow "Bloquear horario", Fase 1) que pisa turnos ya confirmados, el sistema avisa a cada paciente afectado y **negocia conversacionalmente** con él (ida y vuelta, no solo notifica) hasta lograr un reagendo — el bot inicia la conversación, algo que el sistema no hacía hasta ahora (siempre respondía a un mensaje entrante). Empieza en "Bloquear horario" (nodo final nuevo) y termina, del lado paciente, con el turno reagendado en Supabase + Google Calendar y la negociación marcada `resuelta`. Toca 5 workflows n8n distintos: 2 nuevos ("Detectar turnos afectados", "Renegociación de turno") y 3 existentes extendidos ("Bloquear horario", "Cerebro del agente", "Reagendar turno").

## Nodos principales

**Extensión de "Bloquear horario" (`pysarHA4RAN2DVit`)**
- `01-call-detectar-turnos-afectados.md` → dispara la cascada al terminar de bloquear.

**Workflow nuevo "Detectar turnos afectados" (`QQNHlE4sFH5Lt74l`)**
- `02-when-executed-by-another-workflow-detectar.md` → punto de entrada.
- `03-turnos-afectados.md` → detecta el solapamiento con turnos confirmados.
- `04-loop-over-items-detectar.md` → procesa los turnos afectados de a uno.
- `05-insertar-renegociaciones.md` → crea el estado `pendiente`.
- `06-buscar-contacto-en-chatwoot.md` → ubica al paciente en Chatwoot.
- `07-buscar-conversacion-vigente.md` → ubica su conversación vigente.
- `08-call-renegociacion-de-turno-detectar.md` → arranca la negociación (`es_inicio = true`).

**Workflow nuevo "Renegociación de turno" (`qaIjHARdOqVI2nIt`)**
- `09-when-executed-by-another-workflow-renegociacion.md` → punto de entrada (arranque o respuesta del paciente).
- `10-contexto-temporal.md` → fecha/hora actual para el agente.
- `11-postgres-chat-memory-renegociacion.md` → memoria de la negociación.
- `12-openai-chat-model-renegociacion.md` → modelo de lenguaje.
- `13-ai-agent-renegociacion.md` → genera la negociación (systemMessage completo, 6 reglas).
- `14-call-consultar-disponibilidad-renegociacion.md` → tool: horarios reales.
- `15-call-reagendar-turno-renegociacion.md` → tool: confirma el reagendo.
- `16-sanitizar-formato-renegociacion.md` → cola de salida propia (1/6).
- `17-dividir-respuestas-renegociacion.md` → cola de salida propia (2/6).
- `18-limpiar-mensajes-renegociacion.md` → cola de salida propia (3/6).
- `19-loop-over-items-renegociacion.md` → cola de salida propia (4/6).
- `20-esperar-2-segundos-renegociacion.md` → cola de salida propia (5/6).
- `21-http-request-renegociacion.md` → cola de salida propia (6/6, envío real).
- `22-insertar-mensaje-assistant-renegociacion.md` → guarda el historial completo.

**Enrutamiento nuevo en "Cerebro del agente" (`5ap95dap1xBGUVTw`)**
- `23-buscar-renegociacion-activa.md` → chequea si el paciente tiene una negociación pendiente.
- `24-if-tiene-renegociacion-activa.md` → decide a qué agente va el mensaje.
- `25-call-renegociacion-de-turno-cerebro.md` → deriva las respuestas del paciente durante la negociación.

**Auto-resolución en "Reagendar turno" (`ffX2QZ5G98mx0J4U`, patient-facing)**
- `26-cerrar-renegociacion-si-corresponde.md` → cierra la negociación al reagendar, sin depender del modelo.

## Conexiones y lógica

### Detección del solapamiento (Bloquear horario → Detectar turnos afectados)

- **`Guardar google_event_id en bloqueo` → `Call 'Detectar turnos afectados'`**
  - **Razón**: apenas se confirma un día bloqueado (evento creado en Google Calendar), hay que chequear si pisa algún turno ya confirmado.
  - **Lógica**: pasa `dentista_id`/`fecha`/`hora_inicio`/`hora_fin`/`motivo` del bloqueo recién insertado, más `account_id` fijo en `1`.

- **`When Executed by Another Workflow` → `Turnos afectados` → `Loop Over Items`**
  - **Razón**: separar "detectar" de "actuar" — la query de solapamiento corre una sola vez, después se procesa cada turno afectado de a uno.
  - **Lógica**: `Turnos afectados` filtra `turnos` por `dentista_id`/`fecha`/`estado='confirmado'` con el chequeo de solapamiento (`hora_inicio < fin_bloqueo AND hora_fin > inicio_bloqueo`). Si no hay filas, el workflow termina ahí sin mandar nada.

### Por cada turno afectado (dentro del loop)

- **`Loop Over Items` → `Insertar renegociaciones` → `Buscar contacto en Chatwoot` → `Buscar conversación vigente` → `Call 'Renegociación de turno'` → (vuelta a `Loop Over Items`)**
  - **Razón**: secuencia completa para pasar de "hay un turno pisado" a "el paciente recibió un mensaje real por WhatsApp y hay un agente esperando su respuesta".
  - **Lógica**: crea el estado `pendiente` primero (para que ya quede registrado aunque algo falle después), ubica al contacto y su conversación vigente en Chatwoot consultando en el momento (decisión 1 del plan, no reusa datos guardados), y arranca "Renegociación de turno" con `es_inicio = true` y un `content` sintético `[SISTEMA]`.

### Agente de negociación (Renegociación de turno)

- **`When Executed by Another Workflow` → `Contexto temporal` → `AI Agent`**
  - **Razón**: el agente necesita saber la fecha/hora actual antes de poder resolver cualquier fecha relativa que mencione el paciente.
  - **Lógica**: `Contexto temporal` calcula el string de fecha/hora y lo agrega al ítem.

- **`OpenAI Chat Model` / `Postgres Chat Memory` / `Call 'Consultar disponibilidad'` / `Call 'Reagendar turno'` → `AI Agent`** (vía `ai_languageModel`/`ai_memory`/`ai_tool`)
  - **Razón**: motor, memoria y las 2 únicas acciones que este agente puede tomar — nunca agenda un turno nuevo, cancela, ni deriva a la clínica (alcance mucho más chico que "Cerebro del agente").
  - **Lógica**: `dentista_id`/`tratamiento_id` van **fijos** en ambas tools (nunca los decide el modelo), el resto en modo IA.

- **`AI Agent` → `Sanitizar formato` + `Insertar mensaje assistant`** (fan-out en paralelo)
  - **Razón**: cola de salida propia (decisión 5 del plan) — este workflow no reusa el pipeline de "Cerebro del agente" porque, cuando arranca la charla, no hay ningún "Cerebro del agente" en el medio que se haga cargo del envío.
  - **Lógica**: `Sanitizar formato` alimenta la cadena de envío (mensajes cortos por WhatsApp); `Insertar mensaje assistant` guarda el texto completo en `mensajes_historial`, en paralelo, sin pasar por el resto de la cadena.

- **`Sanitizar formato` → `Dividir respuestas` → `Limpiar mensajes` → `Loop Over Items` ⇄ `Esperar 2 segundos` → `HTTP Request`**
  - **Razón**: clon exacto del tramo final de "Cerebro del agente" — mismo formato WhatsApp, mismo split en mensajes cortos, mismo ritmo de envío.
  - **Lógica**: divide por doble salto de línea, filtra vacíos, y manda cada mensaje con una pausa de 2 segundos entre uno y otro, con la credencial de Agent Bot.

### Enrutamiento en Cerebro del agente (rama paciente)

- **`If: ¿es dentista?` (rama false) → `Buscar renegociación activa` → `If: ¿tiene renegociación activa?`**
  - **Razón**: antes de que cualquier mensaje de un paciente llegue al `AI Agent` normal, hay que chequear si está a mitad de una renegociación — el estado vive en la base de datos (decisión 2 del plan), no en la memoria del LLM.
  - **Lógica**: `Buscar renegociación activa` busca por `cliente_id` + `estado='pendiente'`; el `If` decide según si encontró fila.

  | Rama / output | Condición | Nodo destino |
  |---|---|---|
  | true | `$json.id !== undefined` | `Call 'Renegociación de turno'` (Cerebro) |
  | false | sin renegociación pendiente | `Edit Fields` (flujo normal de pacientes) |

- **`If: ¿tiene renegociación activa?` (true) → `Call 'Renegociación de turno'`**
  - **Razón**: deriva el mensaje real del paciente al mismo agente que ya está negociando con él, en vez de al `AI Agent` normal.
  - **Lógica**: `es_inicio = false`, `content` = mensaje real del paciente. **Sin conexión de salida** — a diferencia de `Call 'Asesor dentista'`, este nodo no necesita conectarse a la cola de envío de "Cerebro del agente" porque "Renegociación de turno" ya maneja la suya propia (decisión 5).

### Auto-resolución al reagendar

- **`Actualizar evento` → `Cerrar renegociación si corresponde`** (en "Reagendar turno", patient-facing)
  - **Razón**: cerrar la negociación de forma determinística en el mismo lugar donde ya se confirma el reagendado, sin depender de que el `AI Agent` de "Renegociación de turno" se acuerde de llamar una tool aparte (decisión 6 del plan).
  - **Lógica**: `UPDATE ... WHERE turno_id = $1 AND estado = 'pendiente'` — si no había ninguna renegociación pendiente para ese turno (caso normal de un reagendo espontáneo del paciente), no afecta ninguna fila.

## Estado actual del flujo

- **Implementados**: los 5 workflows completos (extensión de Bloquear horario, Detectar turnos afectados, Renegociación de turno, enrutamiento en Cerebro del agente, auto-resolución en Reagendar turno) — todos activos y **probados de punta a punta en producción el 2026-08-11**: bloqueo real → detección del turno pisado → mensaje iniciado por el bot → negociación completa → reagendo confirmado en Supabase + Google Calendar → renegociación marcada `resuelta` (turno `38`, `renegociaciones_activas.id=12`).
- **En desarrollo**: ninguno.
- **Pendientes** (explícitamente fuera de esta etapa, ver plan):
  - Qué pasa si la negociación nunca se cierra (paciente no contesta, o rechaza todo) — sin timeout ni derivación automática todavía, a observar en producción antes de diseñar un mecanismo.
  - Recordatorios automáticos 24h/2h antes del turno (roadmap aparte).
  - Renegociación de más de un turno a la vez para el mismo paciente en la misma corrida (se negocian uno por uno).

## Historial de cambios

- 2026-08-11: diseño completo del plan (`today's plan/renegociacion-turnos.md`).
- 2026-08-11: construcción completa de los 5 workflows (pasos 1-7 del plan), incluyendo el fix en cadena de `dentista_id`/`tratamiento_id` faltantes entre "Detectar turnos afectados" y "Renegociación de turno".
- 2026-08-11: prueba end-to-end en producción exitosa (paso 8) — bloqueo real, negociación completa por WhatsApp, turno reagendado y renegociación resuelta, verificado contra Supabase.
- 2026-08-11: documentación final (este índice, notas de nodo, node-list, `Acciones esperadas del agente.md`).
