# Índice del flujo: Recepción de mensajes

## Visión global

Este flujo recibe cada evento que Chatwoot manda por webhook, filtra los que no son mensajes útiles, distingue entre mensajes del cliente y mensajes salientes (bot/humano) para el mecanismo de handoff, agrupa mensajes seguidos del mismo cliente con un buffer de debounce en Redis, normaliza texto y audio (transcripto) a un mismo formato, y arma el payload final que dispara el sub-workflow `Cerebro del agente`. Empieza en `Webhook` y termina invocando `Call 'Cerebro del agente'` (primer mensaje) o `Call 'Cerebro del agente'1` (mensaje de seguimiento).

Fuente de verdad: `flows/Recepción de mensajes/Recepción anterior(1).json`. El otro JSON de esa carpeta (`Recepción de mensajes(3).json`) no se documenta acá — ver `nodos/nodos-recepción-de-mensajes/` para el detalle nodo por nodo.

## Nodos principales

**Entrada y filtros iniciales**
- `01-webhook.md` → entrada de eventos de Chatwoot.
- `02-mensaje-creado.md` → filtra por `event == "message_created"`.
- `03-tiene-contenido.md` → filtra mensajes sin texto ni adjunto.
- `04-es-incoming.md` → separa mensajes del cliente (`incoming`) de los salientes (`outgoing`).

**Handoff bot-humano**
- `05-leer-flag-humano.md` → lee en Redis si un humano respondió en los últimos 15 min.
- `06-verificar-label-humano.md` → gate combinado (sin assignee Y sin flag humano) que decide si el bot puede responder.
- `25-es-agente-humano.md` → detecta, en la rama `outgoing`, si quien escribió fue un humano.
- `26-marcar-humano-activo.md` → setea el flag de silencio (TTL 15 min) en Redis.

**Normalización y buffer de Redis (debounce)**
- `07-edit-fields.md` → aplana el body de Chatwoot a campos planos.
- `08-guardar-en-buffer.md` → empuja el mensaje a la lista Redis de la conversación.
- `09-wait.md` → espera 10s a que lleguen mensajes adicionales.
- `10-leef-buffer.md` → lee la lista completa acumulada.
- `11-verificar-debounce.md` → decide si esta ejecución es la "ganadora" que procesa el lote.
- `12-borrar-buffer.md` → borra la lista de Redis una vez confirmada la ejecución ganadora.

**Procesamiento del lote acumulado**
- `13-split-out.md` → separa el array de mensajes en items individuales.
- `14-parsear-mensaje.md` → deserializa cada mensaje (string JSON → objeto).
- `15-switch1.md` → enruta cada mensaje según tipo (texto/audio/desconocido).

**Normalización de mensajes (texto/audio) y transcripción**
- `16-datos-texto.md` → normaliza un mensaje de texto a `{ content, timestamp }`.
- `17-descarga-audio.md` → descarga el binario del audio adjunto.
- `18-openai.md` → transcribe el audio (Whisper).
- `19-mensaje-audio1.md` → normaliza la transcripción a `{ content, timestamp }`.
- `19b-merge.md` → junta las dos ramas (texto/audio) antes de unir mensajes.
- `20-unir-mensajes.md` → concatena en orden cronológico todos los mensajes del lote.

**Persistencia — historial de conversación**
- `21-contar-mensajes-previos.md` → cuenta mensajes previos guardados en Postgres.
- `22-es-primer-mensaje.md` → decide si es el primer contacto de la conversación.

**Salida hacia el flujo principal (Cerebro del agente)**
- `23-datos-para-flujo-principal.md` → arma el payload con `es_primer_mensaje: true`.
- `24-datos-para-flujo-principal-no.md` → arma el payload con `es_primer_mensaje: false`.
- `29-call-cerebro-del-agente.md` → invoca `Cerebro del agente` (rama primer mensaje).
- `30-call-cerebro-del-agente1.md` → invoca `Cerebro del agente` (rama mensaje de seguimiento).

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

- **`Guardar en buffer` → `Wait`**
  - **Razón**: acumular todos los mensajes que el cliente mande en una ventana corta antes de procesarlos como uno solo.
  - **Lógica**: `LPUSH {conversation_id}_buffer` con el JSON serializado del mensaje.

- **`Wait` → `Leef buffer`**
  - **Razón**: dar tiempo (10s) a que lleguen mensajes adicionales antes de leer el buffer.
  - **Lógica**: pausa fija, sin condición.

- **`Leef buffer` → `Verificar debounce`**
  - **Razón**: cada mensaje dispara su propia ejecución completa del workflow (con su propio `Wait`); hace falta decidir cuál de todas esas ejecuciones procesa el lote.
  - **Lógica**: `GET {conversation_id}_buffer` → array de mensajes acumulados.

- **`Verificar debounce` → `Borrar buffer`** (rama `Seguir`)
  - **Razón**: solo la ejecución cuyo mensaje coincide con el más reciente del buffer es la "ganadora"; las demás mueren silenciosamente.
  - **Lógica**: `source_id` del primer elemento del buffer (más reciente, por el `LPUSH`) == `source_id` de esta ejecución → sigue. Si no coincide → fallback sin conectar.

### Procesamiento del lote acumulado

- **`Borrar buffer` → `Split Out`**
  - **Razón**: limpiar el estado antes de procesar, para que la próxima tanda de mensajes empiece de cero.
  - **Lógica**: `DELETE {conversation_id}_buffer`, sin condición.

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
| Audio | `attachment_content_type == "audio/opus"` | `Descarga Audio` |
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
  - **Razón**: evitar el anti-patrón de conectar dos nodos distintos al mismo input de `Unir mensajes` — eso causaba una ejecución duplicada de `Unir mensajes` por lote (bug corregido 2026-07-21, ver `19b-merge.md` y `20-unir-mensajes.md`). Ambas ramas son mutuamente excluyentes por ejecución (vía `Switch1`), pero `Merge` espera a que ambas queden resueltas antes de emitir una única salida.
  - **Lógica**: modo `Append`, 2 inputs, sin transformar los datos.

- **`Merge` → `Unir mensajes`**
  - **Razón**: convertir los N items individuales del lote en un solo item con todo el contenido concatenado, para mandar al cerebro del bot como un solo mensaje.
  - **Lógica**: ordena los items por `timestamp` ascendente (fix del 2026-07-22, ya que el buffer usa `LPUSH` intencional para el debounce y no se puede reordenar ahí — ver [[project_buffer_lpush_debounce]]), concatena `content` con salto de línea, y toma los metadatos de conversación (`conversation_id`, teléfono, nombre, `account_id`) de `Edit Fields`.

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

Ver `index/index-cerebro-del-agente.md` para lo que hace `Cerebro del agente` con estos datos.

## Estado actual del flujo

- **Implementados**: todos los bloques descritos arriba (filtros iniciales, handoff bot-humano, buffer de Redis, normalización texto/audio, persistencia de historial, salida hacia el cerebro) — 30 nodos funcionales documentados en `nodos/nodos-recepción-de-mensajes/` (más 3 Sticky Notes en el canvas sin nota propia, solo anotaciones visuales).
- **En desarrollo**: N/A.
- **Pendientes**: el guardado real del mensaje del usuario en `mensajes_historial` no ocurre en este flujo — pasa en `Cerebro del agente` (nodo `Guardar mensaje del usuario`). Si eso cambiara, revisar este índice.

## Historial de cambios

- 2026-07-24: Reescrito desde cero siguiendo la plantilla de `guías de escritura/2. index/readme-index.md`, reemplazando el índice viejo (`Chatbot Clínica Dental`, desactualizado y con nombres de nodo que no coincidían con `nodos/`). Fuente de verdad: `flows/Recepción de mensajes/Recepción anterior(1).json`, según indicación explícita de Dueño (no `Recepción de mensajes(3).json`).
