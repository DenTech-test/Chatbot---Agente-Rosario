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
- `13-ai-agent-renegociacion.md` → genera la negociación (systemMessage completo; prompt v7, 9 reglas — reglas 8 "el paciente quiere cancelar" y 9 "el paciente pide algo que no es este reagendo").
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
- `23-buscar-renegociacion-activa.md` → chequea si el paciente tiene una negociación abierta (`pendiente`) o una `vencida` reciente.
- `24-if-tiene-renegociacion-activa.md` → decide a qué agente va el mensaje (condición: `estado === 'pendiente'`).
- `25-call-renegociacion-de-turno-cerebro.md` → deriva **todas** las respuestas del paciente mientras la negociación esté `pendiente`, no solo la primera.
- `27-marcar-renegociacion-como-notificada-eliminado.md` → nodo que existió 2026-09-08 → 2026-09-10 (guardia de un solo pase), ya borrado.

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
  - **Lógica**: `Buscar renegociación activa` busca por `cliente_id` con `WHERE estado = 'pendiente' OR (estado = 'vencida' AND updated_at > now() - interval '7 days')`; el `If` decide según el `estado` de la fila.

  | Rama / output | Condición | Nodo destino |
  |---|---|---|
  | true | `$json.estado === 'pendiente'` | `Call 'Renegociación de turno'` (Cerebro) — **directo** |
  | false | ítem vacío, o fila `vencida` | `Edit Fields` (flujo normal de pacientes; si es `vencida`, con `notaRenegociacionVencida`) |

- **`If: ¿tiene renegociación activa?` (true) → `Call 'Renegociación de turno'`**
  - **Razón**: deriva el mensaje real del paciente al mismo agente que ya está negociando con él, en vez de al `AI Agent` normal. Aplica a **todos** los mensajes mientras la fila esté `pendiente` — reagendo multi-turno, o cancelación explícita (confirmar + "sí") — no solo al primero.
  - **Lógica**: `es_inicio = false`, `content` = mensaje real del paciente. **Sin conexión de salida** — a diferencia de `Call 'Asesor dentista'`, este nodo no necesita conectarse a la cola de envío de "Cerebro del agente" porque "Renegociación de turno" ya maneja la suya propia (decisión 5).
  - **Corte del ruteo**: cuando la fila pasa a estado terminal (`resuelta` por `Reagendar turno`, `cancelada` por el wrapper `Cancelar turno (renegociación)`, `vencida` por el barrido `Vencer renegociaciones`), el `If` da `false` y el ruteo vuelve solo al `AI Agent` normal. El anti-secuestro de filas viejas lo hace el barrido de 72 h, no este `If`.

### Auto-resolución al reagendar

- **`Actualizar evento` → `Cerrar renegociación si corresponde`** (en "Reagendar turno", patient-facing)
  - **Razón**: cerrar la negociación de forma determinística en el mismo lugar donde ya se confirma el reagendado, sin depender de que el `AI Agent` de "Renegociación de turno" se acuerde de llamar una tool aparte (decisión 6 del plan).
  - **Lógica**: `UPDATE ... WHERE turno_id = $1 AND estado = 'pendiente'` — si no había ninguna renegociación pendiente para ese turno (caso normal de un reagendo espontáneo del paciente), no afecta ninguna fila.

## Estado actual del flujo

- **Implementados**: los 5 workflows completos (extensión de Bloquear horario, Detectar turnos afectados, Renegociación de turno, enrutamiento en Cerebro del agente, auto-resolución en Reagendar turno) — todos activos y **probados de punta a punta en producción el 2026-08-11**: bloqueo real → detección del turno pisado → mensaje iniciado por el bot → negociación completa → reagendo confirmado en Supabase + Google Calendar → renegociación marcada `resuelta` (turno `38`, `renegociaciones_activas.id=12`).
- **Ampliaciones posteriores** (planes hermanos en `today's plan/plan maestro de mejora/`):
  - **Doc 4 — cancelación desde renegociación** (2026-09-09): tool `Call 'Cancelar turno (renegociación)'` + wrapper `D13joDImr3hO0bnL` + estado `cancelada` + regla 8 del prompt. Probado e2e el 2026-09-10.
  - **`renegociacion-vencida.md` — barrido de 72 h** (2026-09-09): workflow `Vencer renegociaciones` (`Lrwhqj6rgUkI7zDc`, cron horario) que pasa a `vencida` toda fila `pendiente` de más de 72 h desde `created_at`, cancela el turno y avisa al paciente. Retest propio pendiente; el ruteo post-vencimiento sí quedó probado el 2026-09-10.
  - **`ruteo-renegociacion-multiturno.md` — ruteo multi-turno** (2026-09-10): revierte la guardia de un solo pase del `If` (ver notas 24 y 27). Ahora el agente de Renegociación maneja la conversación completa mientras la fila esté `pendiente`. **Retesteado end-to-end (8 escenarios), archivado en `Archivo/Renegociación de turno/planes/2026-09-10.md`.**
- **En desarrollo**: ninguno.
- **Pendientes**:
  - Retest propio de `renegociacion-vencida.md` (2 tandas) + retest del doc 4 (casos 1-2) — buena parte quedó cubierta de rebote el 2026-09-10.
  - Bug en el barrido `Vencer renegociaciones`, nodo `¿Tiene conversación?`: `If` con operador boolean/strict sobre `conversation_id` (un string) → tiraba `Wrong type: '7' is a string but was expecting a boolean`. **Corregido por Dueño el 2026-09-10** (rama del aviso al paciente confirmada funcionando). Queda anotado para el retest de ese plan.
  - Nota de robustez en `Sincronizar turno con Calendar` (`EiYAShjmkhLNSSpj`): trata el `410 Gone` de Google ("evento ya borrado") como fallo y dispara aviso por Telegram. Idempotencia deseable (tratar `410`/`404` en el borrado como éxito). No urge.
  - Bug cosmético: el mapeo de `nombre` en `Call 'Renegociación de turno'` del Cerebro tiene doble `=` → el sub-workflow recibe `=Dueño` (ver nota 25).
  - `en_espera_primera_respuesta` en `renegociaciones_activas` quedó vestigial (dropearla = migración trivial); `notaRenegociacionPendiente` en `prompt-cerebro.md` llega siempre vacío (limpieza diferida).
  - (De la etapa original) qué pasa si la negociación se rechaza sin cerrar dentro de las 72 h; recordatorios 24h/2h; renegociación de más de un turno por paciente en la misma corrida.

## Historial de cambios

- 2026-08-11: diseño completo del plan (`today's plan/renegociacion-turnos.md`).
- 2026-08-11: construcción completa de los 5 workflows (pasos 1-7 del plan), incluyendo el fix en cadena de `dentista_id`/`tratamiento_id` faltantes entre "Detectar turnos afectados" y "Renegociación de turno".
- 2026-08-11: prueba end-to-end en producción exitosa (paso 8) — bloqueo real, negociación completa por WhatsApp, turno reagendado y renegociación resuelta, verificado contra Supabase.
- 2026-08-11: documentación final (este índice, notas de nodo, node-list, `Acciones esperadas del agente.md`).
- 2026-09-08 (`fix-enrutamiento-renegociacion.md`): `If: ¿tiene renegociación activa?` pasó a 2 condiciones (`estado === 'pendiente'` AND `en_espera_primera_respuesta === true`) + nodo nuevo `Marcar renegociación como notificada`, para cotar en el tiempo el secuestro de mensajes por filas viejas.
- 2026-09-09 (doc 4): tool `Call 'Cancelar turno (renegociación)'` + wrapper `D13joDImr3hO0bnL` + estado `cancelada` + prompt v6 (regla 8).
- 2026-09-09 (`renegociacion-vencida.md`): workflow `Vencer renegociaciones` (`Lrwhqj6rgUkI7zDc`) activado — barrido horario de 72 h.
- 2026-09-10 (`ruteo-renegociacion-multiturno.md`): `If` revertido a una sola condición (`estado === 'pendiente'`), `Marcar renegociación como notificada` borrado, prompt de Renegociación → v7 (regla 9). Retest end-to-end de 8 escenarios OK. Notas 24 y 25 actualizadas, nota 27 nueva (nodo borrado). Plan archivado en `Archivo/Renegociación de turno/planes/2026-09-10.md`.
