# Índice del flujo: Recepción anterior

- **ID del workflow**: `v0AU0ExcDt4flZK9`
- **Grupo**: `1-Entrada`
- **Estado**: Productivo
- **`updatedAt` documentado**: 2026-10-05T04:34:22.488Z (mantenimiento de los nodos cambiados; resto según revisión anterior)

## Visión global

Este flujo recibe cada evento que Chatwoot manda por webhook, filtra los que no son mensajes útiles, distingue entre mensajes del cliente y mensajes salientes (bot/humano) para el mecanismo de handoff, agrupa mensajes seguidos del mismo cliente con un buffer de debounce en Redis, normaliza texto y audio (transcripto) a un mismo formato, y arma el payload final que dispara el sub-workflow `Cerebro del agente`. Empieza en `Webhook` y termina invocando `Call 'Cerebro del agente'` (primer mensaje) o `Call 'Cerebro del agente'1` (mensaje de seguimiento).

A nivel workflow, `settings.errorWorkflow` apunta a `Notificación de error` (`GauPCQRT2vpzfG9C`, grupo `8-Programados`) y `callerPolicy` es `workflowsFromSameOwner`.

## Nodos principales

**Entrada y filtros iniciales**
- `01-webhook.md` → entrada de eventos de Chatwoot.
- `02-mensaje-creado.md` → filtra por `event == "message_created"`.
- `03-tiene-contenido.md` → filtra mensajes sin texto ni adjunto.
- `04-es-incoming.md` → separa mensajes del cliente (`incoming`) de los salientes (`outgoing`).

**Handoff bot-humano**
- `05-leer-flag-humano.md` → lee en Redis si un humano respondió en los últimos 15 min.
- `06-verificar-label-humano.md` → gate combinado (sin assignee Y sin flag humano) que decide si el bot puede responder.
- `26-es-agente-humano.md` → detecta, en la rama `outgoing`, si quien escribió fue un humano.
- `27-marcar-humano-activo.md` → setea el flag de silencio (TTL 15 min) en Redis.

**Normalización y buffer de Redis (debounce)**
- `07-edit-fields.md` → aplana el body de Chatwoot a campos planos.
- `08-guardar-en-buffer.md` → empuja el mensaje a la lista Redis de la conversación (LPUSH intencional).
- `08b-buscar-rol.md` → consulta el rol del remitente por teléfono.
- `09-wait.md` → espera 6 s para dentista y 10 s para el resto.
- `10-leef-buffer.md` → lee la lista completa acumulada.
- `11-verificar-debounce.md` → decide si esta ejecución es la "ganadora" que procesa el lote.
- `12-borrar-buffer.md` → borra la lista de Redis una vez confirmada la ejecución ganadora.

**Tope de 40 respuestas por hora (escalón 2 de `today's plan/reduccion-tokens-openai.md`)**
- `30-incrementar-tope.md` → suma 1 al contador de la conversación en la hora de reloj.
- `31-dentro-del-tope.md` → sigue solo si el contador es ≤ 40.
- `32-recuperar-mensajes.md` → vuelve a poner el `message` del buffer, que el `incr` pierde.
- `33-recien-paso.md` → si es justo el 41, avisa; si es más, no hace nada.
- `34-aviso-tope.md` → aviso por Telegram a Dueño.

**Procesamiento del lote acumulado**
- `13-split-out.md` → separa el array de mensajes en items individuales.
- `14-parsear-mensaje.md` → deserializa cada mensaje (string JSON → objeto).
- `15-switch1.md` → enruta cada mensaje según tipo (texto/audio/desconocido).

**Normalización de mensajes (texto/audio) y transcripción**
- `16-datos-texto.md` → normaliza un mensaje de texto a `{ content, timestamp }`.
- `17-descarga-audio.md` → descarga el binario del audio adjunto.
- `18-openai.md` → transcribe el audio (Whisper).
- `19-mensaje-audio1.md` → normaliza la transcripción a `{ content, timestamp }`.
- `20-merge.md` → junta las dos ramas (texto/audio) antes de unir mensajes.
- `21-unir-mensajes.md` → concatena en orden cronológico todos los mensajes del lote.

**Persistencia — historial de conversación**
- `22-contar-mensajes-previos.md` → cuenta mensajes previos guardados en Postgres.
- `23-es-primer-mensaje.md` → decide si es el primer contacto de la conversación.

**Salida hacia el flujo principal (Cerebro del agente)**
- `24-datos-para-flujo-principal.md` → arma el payload con `es_primer_mensaje: true`.
- `25-datos-para-flujo-principal-no.md` → arma el payload con `es_primer_mensaje: false`.
- `28-call-cerebro-del-agente.md` → invoca `Cerebro del agente` (rama primer mensaje).
- `29-call-cerebro-del-agente1.md` → invoca `Cerebro del agente` (rama mensaje de seguimiento).

## Conexiones y lógica

### Entrada y filtros iniciales

- **`Webhook` → `Mensaje Creado`**
  - **Razón**: única puerta de entrada del flujo; hay que filtrar el tipo de evento antes de asumir que es un mensaje.
  - **Lógica**: pasa el body crudo sin modificar.

- **`Mensaje Creado` → `¿Tiene contenido?`**
  - **Razón**: descartar eventos de Chatwoot que no sean `message_created` (rama FALSE sin conectar, descarte silencioso).
  - **Lógica**: `body.event == "message_created"` → TRUE sigue.

- **`¿Tiene contenido?` → `¿es incoming?`**
  - **Razón**: descartar mensajes "vacíos" (sin texto ni adjunto) antes de seguir procesando.
  - **Lógica**: hay `content` o hay al menos un adjunto → TRUE sigue.

`¿es incoming?` es el punto de bifurcación entre las dos lógicas del flujo:

| Rama / output | Condición | Nodo destino |
|---|---|---|
| TRUE | `message_type == "incoming"` (mensaje del cliente) | `Leer flag humano` |
| FALSE | `message_type == "outgoing"` (bot o agente humano) | `¿Es agente humano?` |

### Handoff bot-humano — rama `outgoing` (detección de humano)

- **`¿es incoming?` (FALSE) → `¿Es agente humano?`**
  - **Razón**: distinguir si un mensaje saliente lo mandó un agente humano (para silenciar al bot) o el propio bot (no hacer nada).
  - **Lógica**: `sender.type == "user"` → TRUE (humano) sigue; cualquier otro valor (ej. `agent_bot`) → FALSE, sin conectar.

- **`¿Es agente humano?` (TRUE) → `Marcar humano activo`**
  - **Razón**: registrar en Redis que un humano está atendiendo, para que el gate de la rama `incoming` calle al bot.
  - **Lógica**: `SET {conversation_id}_humano = "1"` con TTL 900s (15 min); si ya existía, el TTL se reinicia. Nodo final de esta rama.

### Handoff bot-humano — rama `incoming` (gate antes de procesar)

- **`¿es incoming?` (TRUE) → `Leer flag humano`**
  - **Razón**: antes de dejar que el bot procese el mensaje del cliente, hay que chequear si un humano está atendiendo.
  - **Lógica**: `GET {conversation_id}_humano` → `flag_humano` (vacío/null si no hay silencio activo).

- **`Leer flag humano` → `Verificar label humano`**
  - **Razón**: gate único que combina las dos condiciones de handoff antes de dejar avanzar el flujo.
  - **Lógica**: TRUE solo si NO hay `assignee` en Chatwoot Y `flag_humano` está vacío. FALSE (cualquiera de las dos falla) → rama sin conectar, el bot se calla.

- **`Verificar label humano` (TRUE) → `Edit Fields`**
  - **Razón**: recién acá se confirma que el bot tiene permiso de responder; empieza la normalización de datos.
  - **Lógica**: pasa el body sin modificar.

### Buffer de Redis (debounce)

- **`Edit Fields` → `Guardar en buffer`**
  - **Razón**: aplanar el body de Chatwoot a campos simples antes de serializarlo al buffer.
  - **Lógica**: mapeo directo (`Contenido`, `account_id`, `conversation_id`, teléfono, `created_at`, nombre, `source_id`, `file_type`/adjunto si existe).

- **`Guardar en buffer` → `Buscar rol`** (salida 0 → entrada 0, `main`)
  - **Razón**: acumular todos los mensajes que el cliente mande en una ventana corta antes de procesarlos como uno solo.
  - **Lógica**: `LPUSH {conversation_id}_buffer` con el JSON serializado del mensaje (LPUSH intencional, ver gotcha del proyecto en `08-guardar-en-buffer.md`).

- **`Buscar rol` → `Wait`** (salida 0 → entrada 0, `main`)
  - **Razón**: ajustar la espera según quien escribe.
  - **Lógica**: consulta `SELECT rol FROM clientes WHERE numero = $1 LIMIT 1` con el teléfono de `Edit Fields.first()`. Con 0 filas emite un item vacío (`alwaysOutputData: true`); con error continúa por salida regular.

- **`Wait` → `Leef buffer`** (salida 0 → entrada 0, `main`)
  - **Razón**: dar tiempo a que lleguen mensajes adicionales antes de leer el buffer.
  - **Lógica**: `={{ $json.rol === 'dentista' ? 6 : 10 }}` segundos; rol ausente u otro valor mantiene 10 s.

- **`Leef buffer` → `Verificar debounce`** (salida 0 → entrada 0, `main`)
  - **Razón**: cada mensaje dispara su propia ejecución completa del workflow (con su propio `Wait`); hace falta decidir cuál de todas esas ejecuciones procesa el lote.
  - **Lógica**: `GET` con clave `={{ $('Edit Fields').first().json.conversation_id }}_buffer` → array de mensajes acumulados; no depende del item de `Buscar rol`.

- **`Verificar debounce` → `Borrar buffer`** (salida 0, `Seguir` → entrada 0, `main`)
  - **Razón**: solo la ejecución cuyo mensaje coincide con el más reciente del buffer es la "ganadora"; las demás mueren silenciosamente.
  - **Lógica**: `body.id` del primer elemento del buffer (más reciente, por `LPUSH`) == `body.id` de `Edit Fields.first()`, ambos convertidos a texto (tema 26). La guarda usa string vacío si falta `message` o el id del buffer. Si no coincide → salida 1, `No hacer nada`, sin conectar.

### Procesamiento del lote acumulado

- **`Borrar buffer` → `Incrementar tope`**
  - **Razón**: limpiar el estado antes de procesar, para que la próxima tanda de mensajes empiece de cero; recién después se cuenta la respuesta.
  - **Lógica**: `DELETE {conversation_id}_buffer`, sin condición.

### Tope de 40 respuestas por hora

- **`Incrementar tope` → `¿Dentro del tope?`**
  - **Razón**: freno de gasto por conversación (escalón 2): al pasar 40 respuestas en una hora de reloj, el bot se calla hasta la hora siguiente.
  - **Lógica**: Redis `incr` sobre `{conversation_id}_tope_{yyyyMMddHH}`, vence en 3600 s. Cuenta una vez por respuesta porque solo llega la ejecución que ganó el debounce.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | contador ≤ 40 | `Recuperar mensajes` |
| Output 1 (false) | contador > 40 | `¿Recién pasó?` |

- **`Recuperar mensajes` → `Split Out`**
  - **Razón**: el `incr` devuelve solo el contador; hay que volver a poner la lista de mensajes.
  - **Lógica**: `message = $('Borrar buffer').item.json.message`.

- **`¿Recién pasó?` → `Aviso tope`** (rama true, contador == 41)
  - **Razón**: avisar una sola vez por conversación y hora. La rama false queda sin conectar: el mensaje se descarta sin respuesta.
  - **Lógica**: Telegram al chat de Dueño, con la misma credencial que `Notificación de error`.

- **`Split Out` → `Parsear mensaje`**
  - **Razón**: el buffer devuelve un único array; hay que convertirlo en items individuales para procesar cada mensaje por separado.
  - **Lógica**: split del campo `message`.

- **`Parsear mensaje` → `Switch1`**
  - **Razón**: cada mensaje viaja serializado desde Redis; hay que deserializarlo antes de poder enrutarlo por tipo.
  - **Lógica**: `JSON.parse(message)` + normaliza `file_type` a `null` si no existe.

`Switch1` enruta cada mensaje individual del lote:

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Texto | `file_type` vacío | `Datos texto` |
| Audio | `attachment_content_type` empieza con `audio/` | `Descarga Audio` |
| Fallback (none) | ningún adjunto reconocido | (sin conectar — se descarta) |

### Normalización de mensajes (texto/audio) y unión

- **`Switch1` (Texto) → `Datos texto`**
  - **Razón**: normalizar un mensaje de texto a la misma forma `{ content, timestamp }` que va a usar la unión de mensajes.
  - **Lógica**: mapeo directo desde `Contenido`/`created_at`.

- **`Switch1` (Audio) → `Descarga Audio`**
  - **Razón**: el mensaje de audio necesita descargarse y transcribirse antes de poder tratarse como texto.
  - **Lógica**: `GET {attachment_url}` con auth por header, devuelve el binario.

- **`Descarga Audio` → `OpenAI`**
  - **Razón**: transcribir el binario descargado a texto.
  - **Lógica**: `resource: audio`, `operation: transcribe` (Whisper) → `text`.

- **`OpenAI` → `Mensaje Audio1`**
  - **Razón**: normalizar la transcripción a la misma forma `{ content, timestamp }` que la rama de texto, para que ambas converjan.
  - **Lógica**: `content = text`, `timestamp` recuperado de `Parsear mensaje` (no se propaga por `Descarga Audio`/`OpenAI`).

- **`Datos texto` (input 1) y `Mensaje Audio1` (input 2) → `Merge`**
  - **Razón**: evitar el anti-patrón de conectar dos nodos distintos al mismo input de `Unir mensajes` — eso causaba una ejecución duplicada de `Unir mensajes` por lote (bug corregido 2026-07-21, ver `20-merge.md` y `21-unir-mensajes.md`). Ambas ramas son mutuamente excluyentes por ejecución (vía `Switch1`), pero `Merge` espera a que ambas queden resueltas antes de emitir una única salida.
  - **Lógica**: modo `Append`, 2 inputs, sin transformar los datos.

- **`Merge` → `Unir mensajes`**
  - **Razón**: convertir los N items individuales del lote en un solo item con todo el contenido concatenado, para mandar al cerebro del bot como un solo mensaje.
  - **Lógica**: ordena los items por `timestamp` ascendente (fix del 2026-07-22, ya que el buffer usa `LPUSH` intencional para el debounce y no se puede reordenar ahí), concatena `content` con salto de línea, y toma los metadatos de conversación (`conversation_id`, teléfono, nombre, `account_id`) de `Edit Fields`.

### Persistencia — historial de conversación

- **`Unir mensajes` → `Contar Mensajes Previos`**
  - **Razón**: saber si esta conversación ya tiene historial guardado, para decidir cómo debe presentarse el bot.
  - **Lógica**: `SELECT COUNT(*) FROM mensajes_historial WHERE conversation_id = $1`.

- **`Contar Mensajes Previos` → `Es Primer Mensaje`**
  - **Razón**: traducir el conteo (string desde Postgres) a una decisión booleana simple.
  - **Lógica**: `Number(total) == 0` → TRUE (primer contacto).

`Es Primer Mensaje` decide qué payload arma el flujo para el cerebro:

| Rama / output | Condición | Nodo destino |
|---|---|---|
| TRUE | `total == 0` (primer contacto) | `Datos para Flujo Principal` |
| FALSE | `total > 0` (ya hay historial) | `Datos para Flujo Principal (No es primer mensaje)` |

### Salida hacia el flujo principal (Cerebro del agente)

- **`Datos para Flujo Principal` → `Call 'Cerebro del agente'`**
  - **Razón**: entregar el control al sub-workflow que decide qué responder, marcando explícitamente que es el primer mensaje de la conversación.
  - **Lógica**: arma `{ content, conversation_id, telefono, nombre, account_id, es_primer_mensaje: true }` y llama a `Cerebro del agente` (`waitForSubWorkflow: true`).

- **`Datos para Flujo Principal (No es primer mensaje)` → `Call 'Cerebro del agente'1`**
  - **Razón**: mismo mecanismo que el nodo anterior, pero para conversaciones en curso.
  - **Lógica**: arma el mismo payload con `es_primer_mensaje: false` y llama al mismo sub-workflow `Cerebro del agente`.

Ver `index/2-Paciente/Cerebro del agente.md` (se escribe en el L2) para lo que hace `Cerebro del agente` con estos datos.

## Notas del canvas

- **Sticky Note** (`0d5a8608-2242-4c8f-bbab-9f3c408b701b`): "Por qué se usa '?' dentro del json" — explica el uso de `?.` (optional chaining) para no romper cuando el escalón `attachments` no existe (mensajes de texto). Relevante para `Switch1` y `¿Tiene contenido?`.
- **Sticky Note1** (`5d7e334d-1c69-4a1e-a446-cad34896d412`): "por qué no usar .conversation" — aclara que `conversation.created_at` describe cuándo nació la conversación completa, no el mensaje puntual; el flujo usa `body.created_at`/`body.id` del mensaje disparador. Relevante para `¿Tiene contenido?` y `Edit Fields`.
- **Sticky Handoff** (`26e655ed-81fa-434f-aa4c-e94b29ab51a7`): "Handoff bot -> humano (Opción A + C)" — resume el mecanismo completo: Opción A (assignee de Chatwoot) + Opción C (timeout Redis 15 min). Relevante para `¿es incoming?`, `Leer flag humano`, `Verificar label humano`, `¿Es agente humano?` y `Marcar humano activo`.

## Llamadas a otros workflows

| Nodo | Workflow llamado (ID) | Para qué |
|---|---|---|
| `Call 'Cerebro del agente'` | Cerebro del agente (`5ap95dap1xBGUVTw`) | Entregar el control al cerebro del bot cuando es el primer mensaje de la conversación |
| `Call 'Cerebro del agente'1` | Cerebro del agente (`5ap95dap1xBGUVTw`) | Entregar el control al cerebro del bot cuando ya hay historial de conversación |

## Estado actual del flujo

- **Implementados**: todos los bloques descritos arriba (filtros iniciales, handoff bot-humano, buffer de Redis, normalización texto/audio, persistencia de historial, salida hacia el cerebro) — 35 nodos funcionales documentados en `nodos/1-Entrada/Recepción anterior/` (más 3 Sticky Notes en el canvas, resumidas arriba). Incluye el tope de 40 respuestas por hora (escalón 2, 2026-09-29).
- **En desarrollo**: N/A.
- **Pendientes**: el guardado real del mensaje del usuario en `mensajes_historial` no ocurre en este flujo — pasa en `Cerebro del agente` (nodo `Guardar mensaje del usuario`, se documenta en el L2). Si eso cambiara, revisar este índice.

## Historial de cambios

- 2026-07-24: Reescrito desde cero siguiendo la plantilla de `guías de escritura/2. index/readme-index.md`, reemplazando el índice viejo (desactualizado). Fuente de verdad: `Recepción anterior(1).json` (nombre del flujo activo elegido por Dueño, no "Recepción de mensajes", que está archivado en n8n).
- 2026-09-24 (L1, operación `documentacion-flujos.md`): índice reescrito en `index/1-Entrada/` con el formato nuevo agrupado por función. Verificado nodo por nodo contra `n8n_get_workflow` (updatedAt 2026-08-17T16:28:05.740Z): estructura, conexiones y 29 nodos funcionales sin cambios respecto a la versión anterior de este índice. Se agregó la referencia a `settings.errorWorkflow` (Notificación de error) y se detalló la guarda ternaria de `Verificar debounce` (ver `11-verificar-debounce.md` y "Discrepancias" en `project status/node-list-sistema.md`).
- 2026-10-01: revisado contra n8n (updatedAt 2026-09-29T17:47:46.865Z). Escalón 2 del plan de tokens: 5 nodos nuevos entre `Borrar buffer` y `Split Out` (notas 30-34); escalón 0: credencial `OpenAI Agente rosario` en `OpenAI` (Whisper). 37 nodos en n8n (34 funcionales + 3 Sticky Notes); 34 conexiones.

- 2026-10-05: respuesta-rapida-dentista: cadena `Guardar en buffer → Buscar rol → Wait`, espera 6/10 s, clave de lectura desde `Edit Fields.first()` y debounce por `body.id`. Verificados los nodos cambiados y sus conexiones en la versión publicada `509ac926-1672-4249-b45d-ad4127cf264f`, igual al borrador; 38 nodos (35 funcionales + 3 Sticky Notes), 35 conexiones. Llamadas entre workflows sin cambios en este trabajo.
