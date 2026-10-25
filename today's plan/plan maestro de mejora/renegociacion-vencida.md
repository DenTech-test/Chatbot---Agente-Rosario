# Vencimiento automático de renegociaciones abandonadas

> Plan con nombre propio (no `latest.md`) porque `today's plan/latest.md` tiene
> abierta la tarea "Duración custom de turnos + gancho de cascada". Mismo
> criterio que `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`.

## Contexto

Cuando un dentista bloquea un día, la cascada (Fase 3, en producción desde
2026-08-11) contacta a cada paciente afectado y crea una fila en
`renegociaciones_activas` con `estado = 'pendiente'`. Esa fila pasa a
`resuelta` **únicamente si el paciente efectivamente reagenda** (lo hace, sin
depender del modelo, el nodo `Cerrar renegociación si corresponde` en
"Reagendar turno").

Si el paciente **nunca contesta** o **rechaza todo y abandona la charla**, la
fila queda `pendiente` para siempre. Consecuencias:

1. `Buscar renegociación activa` en "Cerebro del agente" filtra
   `estado = 'pendiente'`, así que **todos** los mensajes futuros de ese
   paciente los sigue atendiendo el bot de renegociación en vez del bot
   normal — indefinidamente.
2. El turno afectado queda `confirmado` en un día en que el dentista no va a
   atender. `Consultar mis turnos` / `Consultar agenda propia` lo siguen
   mostrando, y ese horario figura ocupado.
3. Nadie se entera de que ese paciente quedó sin turno.

Esto se dejó **explícitamente fuera de alcance** en la Fase 3 ("a observar en
producción antes de diseñar un mecanismo"). Este plan lo diseña: un barrido
por `Schedule Trigger` cada hora que, pasadas **72 h desde que se creó la
renegociación** sin que llegue a `resuelta` (o una vez que la fecha/hora del
turno ya pasó), la marca `vencida`, cancela el turno afectado (reutilizando
"Cancelar turno", que ya borra el evento de Google Calendar) y le avisa al
paciente por WhatsApp que su turno quedó cancelado y que puede sacar otro. Si
el paciente vuelve a escribir más tarde, el bot normal reconoce la
cancelación y le ofrece agendar de cero.

## Alcance

**Incluido — Parte A (núcleo, sin dependencias de otros planes):**

- Migración: nuevo estado `vencida` en el `CHECK` de `renegociaciones_activas`
  y columna `conversation_id`.
- Workflow nuevo **"Vencer renegociaciones"** (`Schedule Trigger` cada hora):
  detecta renegociaciones `pendiente` creadas hace más de 72 h **o** cuyo
  turno ya pasó; por cada una: marca `vencida`, llama a "Cancelar turno", y
  avisa al paciente por WhatsApp (+ lo guarda en `mensajes_historial`).
- **"Detectar turnos afectados"** (`QQNHlE4sFH5Lt74l`): nodo nuevo que guarda
  el `conversation_id` de Chatwoot en la fila de `renegociaciones_activas` al
  crearla (lo necesita el barrido para poder avisarle al paciente).
- **"Renegociación de turno"** (prompt): sin cambios de nodos en ese workflow.
  El agregado que estaba previsto — que el mensaje de apertura aclarara el
  plazo (~3 días sin respuesta → el turno se cancela) — se **difirió** para
  Dentech (no trabaja con seña; ver Decisión 6). Movido a
  `futuras mejoras/avisar-plazo-de-vencimiento-en-renegociacion.md`.

**Incluido — Parte B (mejora de la "vuelta tardía", depende de coordinar con
`today's plan/fix-enrutamiento-renegociacion.md`):**

- **"Cerebro del agente"** (`5ap95dap1xBGUVTw`): `Buscar renegociación activa`,
  `If: ¿Tiene renegociación activa?` y `Edit Fields` extendidos para detectar
  una renegociación `vencida` reciente y pasarle una **nota de contexto** al
  `AI Agent` normal.
- `prompt de agentes/cerebro/prompt-cerebro.md`: regla nueva que usa esa nota
  (explicar que el turno quedó cancelado y ofrecer uno nuevo; no intentar
  `Reagendar`).

**Explícitamente fuera de esta etapa:**

- Derivación a un humano / etiqueta `necesita-dentista` / aviso a la clínica
  por Telegram al vencer una renegociación. Dueño lo bajó a propósito: v1 es
  "se vence y el paciente vuelve al circuito normal". Se puede sumar después
  si en producción se ve que hace falta que alguien de la clínica recontacte
  activamente a esos pacientes. (El único Telegram que este plan usa es el
  aviso de fallo de borrado en Calendar que **ya trae** "Cancelar turno", más
  un aviso de caso borde sin `conversation_id`.)
- Cancelar el turno **en el momento del bloqueo** en vez de al vencerse la
  renegociación — ver Decisión 4.
- Timeout configurable por clínica / distinto por dentista. 72 h fijas.
- Segundo turno del mismo paciente afectado por el mismo bloqueo: sigue
  valiendo lo de Fase 3 (se procesan de a uno).

## Decisiones (con el porqué)

### 1. Barrido programado (`Schedule Trigger` cada hora), no chequeo por evento

El vencimiento lo detecta un workflow nuevo que corre solo cada hora y busca
en la tabla las renegociaciones que se pasaron de plazo.

**Por qué**: el caso que se está tapando es el del paciente que **no vuelve a
escribir**. Un disparador "cuando el paciente manda un mensaje" nunca se
activaría para alguien que fantasmea, que es justamente el agujero. Un chequeo
por evento solo cubre "contestó tarde" (y eso ya lo resuelve el ruteo de
`fix-enrutamiento-renegociacion.md`). El nodo `Wait` de n8n para "esperar 72 h
adentro del flujo de renegociación" deja una ejecución colgada por días por
cada paciente y se pierde si n8n reinicia. El `Schedule Trigger` es el patrón
que el proyecto ya usa para tareas de mantenimiento (los workflows
`Limpieza -` corren así, cada hora) y es una consulta chica que el 99 % de las
veces no hace nada.

### 2. Dos condiciones de vencimiento: 72 h desde la creación **o** turno ya pasado

Una renegociación `pendiente` se da por vencida si se cumple **cualquiera** de
las dos:

- `now() - created_at > 72 h` (72 h desde que se creó la renegociación), **o**
- la fecha/hora del turno afectado ya pasó.

**Por qué**: 72 h es el número que fijó Dueño — 48 h todavía puede ser un
problema puntual del paciente, 72 h ya es abandono. La segunda condición es
sentido común: no tiene sentido seguir esperando por un turno cuya hora ya
pasó; si el bloqueo se hizo con poca anticipación y el paciente no contestó,
igual hay que cerrar y cancelar.

### 3. Plazo fijo de 72 h desde que se crea la renegociación (no se reinicia con cada respuesta)

El barrido compara contra `created_at`: el paciente tiene **72 h desde que la
cascada le escribió** para cerrar el reagendo. Contestar un mensaje **no**
reinicia el reloj. Si a las 72 h la renegociación sigue `pendiente` (no llegó
a `resuelta`), se vence y el turno se cancela, aunque haya habido idas y
vueltas por chat.

**Por qué**: es lo que pidió Dueño — un plazo claro y acotado ("tenés 3 días,
después sacás uno nuevo"), no una ventana deslizante que un paciente pueda
estirar indefinidamente contestando una palabra cada tanto. Más simple y más
predecible, y no hace falta tocar los nodos de "Renegociación de turno" (un
workflow ya probado en producción) para sellar timestamps.

### 4. Al vencer: marcar `vencida` y cancelar el turno (reutilizando "Cancelar turno"), no al momento del bloqueo

El turno afectado se cancela **cuando la renegociación vence**, no cuando el
dentista bloquea. Y se cancela llamando al workflow "Cancelar turno"
(`PG4C3sSwatVgIMjx`) como sub-workflow, no con SQL a mano.

**Por qué**: durante la negociación el turno tiene que seguir `confirmado`
porque "Reagendar turno" funciona **moviendo un turno existente** con ese
`turno_id`; cancelarlo antes obligaría a rehacer ese tramo, que ya está
probado en producción. Y "Cancelar turno" ya hace todo el trabajo correcto
(verifica que esté `confirmado`, lo pasa a `cancelado`, llama a "Sincronizar
turno con Calendar" para borrar el evento, y avisa por Telegram si el borrado
de Calendar falla) — reimplementar esos pasos sería duplicar algo ya testeado.
Contrapartida asumida: durante la ventana de ≤ 72 h el turno sigue visible en
"consultar mis turnos" / "consultar agenda propia" en un día que se va a
bloquear. Es un gap menor y transitorio.

### 5. El paciente recibe un WhatsApp cuando su turno se cancela

Al vencer, además de marcar `vencida` y cancelar el turno, el barrido le manda
al paciente un mensaje por WhatsApp: no se pudo coordinar, el turno del
[fecha] quedó cancelado porque el dentista no atiende ese día, y puede escribir
cuando quiera para sacar otro. El mensaje se guarda en `mensajes_historial`
como el resto del sistema.

**Por qué**: se le está cancelando un turno confirmado; enterarse no es
opcional. Dejarlo en visto después de que el bot le estuvo ofreciendo horarios
es peor que un cierre claro. Es un texto fijo (no pasa por IA) porque es una
notificación transaccional, no una negociación.

### 6. Aclaración del plazo en el mensaje de apertura de la cascada — DIFERIDO para Dentech (2026-09-08)

Estaba previsto que el primer mensaje que manda el bot ("[dentista] tuvo que
cancelar tu turno, ¿para cuándo lo reprogramamos?") sumara una línea: si no
hay respuesta en unos días, el turno queda cancelado y hay que sacar uno
nuevo.

**Decisión de Dueño (2026-09-08): no se aplica para Dentech.** La clínica no
trabaja con seña, así que perder el turno no tiene ningún costo concreto para
el paciente; avisarle el plazo de entrada suena a presión innecesaria sin
aportar nada, y el vencimiento igual ocurre a las 72 h con la notificación de
cierre (Decisión 5). El agregado tiene sentido para una clínica **con seña**
(o con política de cancelación estricta), donde el vencimiento tiene
consecuencia económica y el paciente necesita saberlo desde el arranque.
Guardado en `futuras mejoras/avisar-plazo-de-vencimiento-en-renegociacion.md`
con la condición de cuándo aplicarlo. El resto del plan (barrido,
vencimiento, notificación de cierre) no cambia.

### 7. Vuelta tardía: nota de contexto al bot normal (Parte B)

Cuando el paciente vuelve a escribir después de que la renegociación venció,
`Buscar renegociación activa` en "Cerebro del agente" también mira si hay una
fila `vencida` reciente (últimos 7 días) y, si la hay, le arma al `AI Agent`
normal una nota interna: "el turno del [fecha] con [dentista] se canceló por
un bloqueo y la reprogramación venció; si el cliente pregunta, explicale que
quedó cancelado y ofrecele agendar uno nuevo".

**Por qué**: "Renegociación de turno" y "Cerebro del agente" **comparten la
memoria de conversación** (los dos usan el `conversation_id` como
`sessionKey`, ventana 25). Así que después del vencimiento el bot normal
todavía tiene en memoria los mensajes de la renegociación y podría contestar
de forma incoherente ("dale, ¿a qué hora te lo muevo?") sobre un turno que ya
no existe. La nota lo ancla. Sin la Parte B el sistema igual funciona (la fila
deja de estar `pendiente`, el paciente cae al bot normal, que por `Consultar
mis turnos` ve que no tiene turno activo y ofrece agendar) — solo que sin el
reconocimiento explícito de la cancelación.

### 8. La Parte B se coordina con `fix-enrutamiento-renegociacion.md`

Los cambios de la Parte B tocan exactamente los 3 nodos que ese otro plan
también reescribe (`Buscar renegociación activa`, `If: ¿Tiene renegociación
activa?`, `Edit Fields`). Son compatibles: ese plan agrega una guarda
`en_espera_primera_respuesta` para el caso `pendiente`; este agrega una rama
`vencida` con nota. Se construyen juntos, o este después, sobre la versión de
esos nodos que deje `fix-enrutamiento`.

**Por qué**: hacer dos cirugías separadas sobre los mismos 3 nodos, en dos
sesiones distintas, es como se meten regresiones. Mejor una sola pasada.

> **Addendum (2026-09-09):** la guarda `en_espera_primera_respuesta` que aportó
> `fix-enrutamiento-renegociacion.md` **se revierte** en
> `ruteo-renegociacion-multiturno.md` (Opción B). El `If` queda con **una sola**
> condición, `estado === 'pendiente'` — exactamente la que define esta Parte B.
> La rama `vencida` con `notaRenegociacionVencida` no se toca; sigue igual.

### 9. El nodo `Guardar conversation_id en renegociación` es no-bloqueante (2026-09-08)

El nodo que persiste el `conversation_id` lleva `RETURNING id` en la query y
`onError: continueRegularOutput`. Si el UPDATE falla (blip de DB, o la
expresión de `$1` no resuelve porque el contacto no tiene conversación en
Chatwoot — riesgo pre-existente que el `Call 'Renegociación de turno'` ya
tiene igual), el item **igual sigue** hacia `Call 'Renegociación de turno'`:
el paciente se contacta en tiempo real lo mismo, solo se pierde el
`conversation_id` guardado.

**Por qué**: contactar al paciente vale más que persistir el
`conversation_id`. La degradación es elegante y tiene red de contención: si
ese paciente después abandona la renegociación, el barrido la vence igual a
las 72 h y, al ver `conversation_id` NULL, cierra por la vía
`Avisar gap por Telegram` (Verificación, caso 8) en vez de la vía WhatsApp.
Mismo criterio que `Bloquear horario` con su nodo de Google Calendar (Riesgo
B). `RETURNING id` además garantiza que el camino feliz emita una fila real
(con `pairedItem`), para que el `Call` de abajo no se quede sin item.

## Nodos, parámetros, credenciales y servicios definidos

### Migración de base (Dueño corre en el SQL Editor de Supabase)

```sql
-- 1. permitir el estado 'vencida'
ALTER TABLE public.renegociaciones_activas
  DROP CONSTRAINT renegociaciones_activas_estado_check;
ALTER TABLE public.renegociaciones_activas
  ADD CONSTRAINT renegociaciones_activas_estado_check
  CHECK (estado IN ('pendiente', 'resuelta', 'vencida'));

-- 2. guardar la conversación de Chatwoot para poder avisar al paciente al vencer
ALTER TABLE public.renegociaciones_activas
  ADD COLUMN conversation_id bigint;
```

El índice único parcial `renegociaciones_activas_turno_pendiente_uk` es
`WHERE estado = 'pendiente'`: pasar una fila a `vencida` la saca del índice, y
ese turno podría recibir una renegociación `pendiente` nueva más adelante si
el dentista lo vuelve a bloquear. Es el comportamiento deseado, no hace falta
tocar el índice.

---

### PARTE A

#### Workflow nuevo: "Vencer renegociaciones"

Skeleton igual a `Limpieza - Purgar memoria n8n_chat_histories`
(`JEBhk4uylKdWfKNZ`): `Schedule Trigger` → SELECT de candidatos →
`splitInBatches` → procesamiento por item → vuelta al loop.

##### Nodo: `Schedule Trigger` (`n8n-nodes-base.scheduleTrigger`, v1.3)

**Parámetros simples:**

| Campo (caja en n8n) | Valor |
|---|---|
| Trigger Rules → Trigger Interval | `Hours` |
| Hours Between Triggers | `1` |

**Conecta a:** `Renegociaciones a vencer`.

##### Nodo: `Renegociaciones a vencer` (`n8n-nodes-base.postgres`, v2.6)

**Ubicación en n8n:** operación `Execute Query`.

**Campo: Query**
```sql
SELECT r.id            AS renegociacion_id,
       r.turno_id,
       r.cliente_id,
       r.conversation_id,
       to_char(t.fecha, 'YYYY-MM-DD') AS turno_fecha,
       t.hora_inicio    AS turno_hora,
       cli.nombre       AS paciente_nombre,
       cli.numero       AS paciente_telefono,
       den.nombre       AS dentista_nombre
FROM renegociaciones_activas r
JOIN turnos    t   ON t.id  = r.turno_id
JOIN clientes  cli ON cli.id = r.cliente_id
JOIN clientes  den ON den.id = r.dentista_id
WHERE r.estado = 'pendiente'
  AND (
        now() - r.created_at > interval '72 hours'
     OR (t.fecha + t.hora_inicio) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')
  )
```

- `cli.numero` es la columna de teléfono (mismo alias `telefono` que usa
  `Turnos afectados` en "Detectar turnos afectados").
- `(t.fecha + t.hora_inicio)` es un `timestamp` sin zona = hora de pared en
  {{CIUDAD}}; `now() AT TIME ZONE '...'` lo convierte a hora de pared en esa
  zona → se comparan pared contra pared. Argentina es UTC-3 sin DST, pero se
  usa el nombre de zona por prolijidad.
- Si devuelve 0 filas, el resto del workflow no corre.

**Credencial/servicio:** `Postgres account` (`BxgCJtUlvqAcshZQ`).
**Conecta a:** `Loop Over Items`.

##### Nodo: `Loop Over Items` (`n8n-nodes-base.splitInBatches`, v3)

Batch size default (1). Igual que `Loop sesiones` del workflow de limpieza.
Cada fila hace escrituras en DB + una llamada a sub-workflow + una a la API de
Chatwoot — serializar es más seguro y no hay apuro.

**Conecta a:**
- salida `done` (main[0]): nada (fin).
- salida `loop` (main[1]): `Marcar renegociación vencida`.

##### Nodo: `Marcar renegociación vencida` (`n8n-nodes-base.postgres`, v2.6)

**Campo: Query**
```sql
UPDATE renegociaciones_activas
SET estado = 'vencida', updated_at = now()
WHERE id = $1 AND estado = 'pendiente'
RETURNING id
```
**Query Replacement:** `={{ [$json.renegociacion_id] }}`

- El `AND estado = 'pendiente'` es la guarda de carrera: si el paciente
  resolvió la renegociación entre el SELECT y ahora, no la piso.
- `RETURNING id`: si vuelve vacío, el item no tiene salida y su rama termina
  acá (no se cancela el turno ni se avisa). Comportamiento nativo de n8n con
  0 items.

**Credencial/servicio:** `Postgres account` (`BxgCJtUlvqAcshZQ`).
**Conecta a:** `Call 'Cancelar turno'`.

##### Nodo: `Call 'Cancelar turno'` (`n8n-nodes-base.executeWorkflow`, v1.3)

Llama a "Cancelar turno" (`PG4C3sSwatVgIMjx`), que ya verifica que el turno
esté `confirmado`, lo pasa a `cancelado`, borra el evento de Google Calendar
vía "Sincronizar turno con Calendar", y avisa por Telegram si ese borrado
falla. Se ignora su salida.

**Workflow Inputs:**

| Campo | Valor |
|---|---|
| `turno_id` | `={{ $('Renegociaciones a vencer').item.json.turno_id }}` |
| `cliente_id` | `={{ $('Renegociaciones a vencer').item.json.cliente_id }}` |

**Conecta a:** `¿Tiene conversación?`.

##### Nodo: `¿Tiene conversación?` (`n8n-nodes-base.if`, v2.3)

**Condición:** `={{ $('Renegociaciones a vencer').item.json.conversation_id }}`
→ operador `is not empty`.

**Conecta a:**
- `true` → `Avisar al paciente`.
- `false` → `Avisar gap por Telegram`.

##### Nodo: `Avisar al paciente` (`n8n-nodes-base.httpRequest`, v4.4)

Misma config que el nodo `HTTP Request` de "Renegociación de turno".

**Parámetros simples:**

| Campo (caja en n8n) | Valor |
|---|---|
| Method | `POST` |
| URL | `=https://<CHATWOOT_HOST>/api/v1/accounts/1/conversations/{{ $('Renegociaciones a vencer').item.json.conversation_id }}/messages` |
| Authentication | Generic Credential Type → Header Auth |
| Send Headers | On — `Content-Type: application/json` |
| Send Body | On |

**Campo: Body Parameters → `content`**
```
=Hola {{ $('Renegociaciones a vencer').item.json.paciente_nombre }}, no llegamos a coordinar un nuevo horario para tu turno del {{ $('Renegociaciones a vencer').item.json.turno_fecha }} a las {{ $('Renegociaciones a vencer').item.json.turno_hora }}. Como {{ $('Renegociaciones a vencer').item.json.dentista_nombre }} no va a atender ese día, ese turno quedó cancelado. Cuando quieras sacar uno nuevo, escribinos por acá y lo agendamos.
```

**Credencial/servicio:** `Header Auth - Agent Bot (Recepción Anterior)`
(`FYcxpI51skYx27JV`). `account_id` fijo en `1` (única cuenta de Chatwoot del
proyecto).
**Conecta a:** `Guardar aviso en historial`.

##### Nodo: `Guardar aviso en historial` (`n8n-nodes-base.postgres`, v2.6)

Mismo INSERT que `Insertar mensaje assistant` de "Renegociación de turno".

**Campo: Query**
```sql
INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido)
VALUES ($1, $2, 'assistant', $3)
```
**Query Replacement:**
```
={{ [
  $('Renegociaciones a vencer').item.json.conversation_id,
  $('Renegociaciones a vencer').item.json.paciente_telefono,
  'Hola ' + $('Renegociaciones a vencer').item.json.paciente_nombre + ', no llegamos a coordinar un nuevo horario para tu turno del ' + $('Renegociaciones a vencer').item.json.turno_fecha + ' a las ' + $('Renegociaciones a vencer').item.json.turno_hora + '. Como ' + $('Renegociaciones a vencer').item.json.dentista_nombre + ' no va a atender ese día, ese turno quedó cancelado. Cuando quieras sacar uno nuevo, escribinos por acá y lo agendamos.'
] }}
```
*(RESUELTO en modo profesor 2026-09-08: se calcula una vez en el nodo `Set`
`Preparar mensaje de cierre` (campo `mensajeCierre`, `includeOtherFields:
true`), colgado de la salida `true` de `¿Tiene conversación?` antes de
`Avisar al paciente`. Tanto `Avisar al paciente` (body `content`) como este
nodo referencian `$('Preparar mensaje de cierre').item.json.mensajeCierre` —
una sola fuente del texto.)*

**Credencial/servicio:** `Postgres account` (`BxgCJtUlvqAcshZQ`).
**Conecta a:** vuelta a `Loop Over Items`.

##### Nodo: `Avisar gap por Telegram` (`n8n-nodes-base.telegram`, v1.2)

Solo se ejecuta si la fila no tiene `conversation_id` (caso borde: filas
viejas creadas antes de la migración, o si "Detectar turnos afectados" no
llegó a guardarlo). Marca `vencida` + cancela el turno igual; solo no puede
avisar al paciente, y deja registro.

**Parámetros simples:**

| Campo | Valor |
|---|---|
| Chat ID | `<TELEGRAM_CHAT_ID>` |
| Text | `=No pude avisar al paciente del vencimiento de la renegociación {{ $('Renegociaciones a vencer').item.json.renegociacion_id }} (turno {{ $('Renegociaciones a vencer').item.json.turno_id }}, {{ $('Renegociaciones a vencer').item.json.paciente_nombre }}): la fila no tiene conversation_id. El turno se canceló igual. Contactar al paciente a mano.` |

**Credencial/servicio:** `Aviso de errores` (`telegramApi`, `MPve2V985WcfShFv`).
**Conecta a:** vuelta a `Loop Over Items`.

---

#### "Detectar turnos afectados" (`QQNHlE4sFH5Lt74l`) — nodo nuevo

##### Nodo: `Guardar conversation_id en renegociación` (`n8n-nodes-base.postgres`) — ✅ APLICADO 2026-09-08

Guarda en la fila recién creada el `conversation_id` de Chatwoot que el
workflow ya calcula un nodo después, para que el barrido pueda avisarle al
paciente al vencer.

**Ubicación:** entre `Buscar conversación vigente` y `Call 'Renegociación de
turno'` (antes conectados directo). No se reordenó nada más —
`Insertar renegociaciones` sigue siendo el primer nodo del loop, así que se
mantiene la garantía de "la fila queda registrada aunque algo falle después".

**Campo: Query** (con `RETURNING id` — ver Decisión 9)
```sql
UPDATE renegociaciones_activas
SET conversation_id = $1
WHERE id = $2
RETURNING id
```
**Query Parameters (`options.queryReplacement`):**
```
={{ [$('Buscar conversación vigente').item.json.payload.sort((a,b) => b.last_activity_at - a.last_activity_at)[0].id, $('Insertar renegociaciones').item.json.id] }}
```
*(la expresión de `$1` es la misma, byte a byte, que ya usa `Call
'Renegociación de turno'` en su campo `conversation_id`.)*

**On Error:** `Continue (using regular output)` (`onError: continueRegularOutput`)
— ver Decisión 9.

**Credencial/servicio:** `Postgres account` (`BxgCJtUlvqAcshZQ`).
**Conecta a:** `Call 'Renegociación de turno'`.

**Estado:** creado y cableado por Dueño el 2026-09-08. `n8n_validate_workflow`
sobre `QQNHlE4sFH5Lt74l`: 8/8 conexiones válidas, 15 expresiones OK, 0
warnings. Único "error": `typeVersion 2.7 exceeds maximum supported version
2.6` — **falso positivo**: n8n 2.65.1 crea el nodo Postgres en v2.7 y el
catálogo del MCP solo llega a 2.6. El nodo funciona; no hay nada que
corregir.

---

#### "Renegociación de turno" (prompt) — aclaración del plazo — DIFERIDO (ver Decisión 6)

No se aplica para Dentech (no trabaja con seña). El texto previsto —
agregar en el párrafo "[SISTEMA]" de `## Identidad y rol` de
`prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md`
(mensaje de apertura, `es_inicio = true`) que si el paciente no responde en
~3 días el turno queda cancelado y hay que sacar uno nuevo — quedó
registrado en `futuras mejoras/avisar-plazo-de-vencimiento-en-renegociacion.md`
para clínicas con seña.

Nota: la v5 de ese prompt (2026-09-08) **sí** trae otros dos cambios que se
aplicaron en esta misma pasada, pero son de otro origen (fixes C y D del plan
maestro de mejora), no de este plan.

---

### PARTE B — "Cerebro del agente" (`5ap95dap1xBGUVTw`), coordinar con `fix-enrutamiento-renegociacion.md`

##### Nodo: `Buscar renegociación activa` (`n8n-nodes-base.postgres`, v2.6) — query ampliada

**Campo: Query** (reemplaza la actual)
```sql
SELECT r.id, r.turno_id, r.dentista_id, t.tratamiento_id, r.estado,
       to_char(t.fecha, 'YYYY-MM-DD') AS turno_fecha,
       t.hora_inicio AS turno_hora,
       den.nombre    AS dentista_nombre
FROM renegociaciones_activas r
JOIN turnos   t   ON t.id  = r.turno_id
JOIN clientes den ON den.id = r.dentista_id
WHERE r.cliente_id = $1
  AND (
        r.estado = 'pendiente'
     OR (r.estado = 'vencida' AND r.updated_at > now() - interval '7 days')
  )
ORDER BY r.created_at DESC
LIMIT 1
```
`alwaysOutputData: true` sin cambios. Query Replacement sin cambios
(`={{ [$('Preparar entrada').item.json.clienteId] }}`).

##### Nodo: `If: ¿Tiene renegociación activa?` (`n8n-nodes-base.if`, v2.3) — condición

Cambiar la condición de `$json.id !== undefined` a
**`$json.estado === 'pendiente'`**.

- `true` (renegociación en curso) → `Call 'Renegociación de turno'` (como hoy).
- `false` (sin fila, **o** fila `vencida`) → `Edit Fields` (como hoy).

*(2026-09-09: `ruteo-renegociacion-multiturno.md` deja el `If` con **esta única
condición**. La segunda condición `AND $json.en_espera_primera_respuesta ===
true` que había agregado `fix-enrutamiento-renegociacion.md` se quita, y el nodo
`Marcar renegociación como notificada` se elimina.)*

##### Nodo: `Edit Fields` (`n8n-nodes-base.set`, v3.4) — assignment nuevo

Sumar (junto a `conversationId` / `accountId` existentes):

| Campo | Tipo | Valor |
|---|---|---|
| `notaRenegociacionVencida` | String | ver expresión |

**Campo: Value**
```
={{ $('Buscar renegociación activa').item.json.estado === 'vencida'
  ? `Nota interna: el turno de este cliente del ${$('Buscar renegociación activa').item.json.turno_fecha} a las ${$('Buscar renegociación activa').item.json.turno_hora} con ${$('Buscar renegociación activa').item.json.dentista_nombre} fue cancelado porque el dentista bloqueó ese día, y la reprogramación por chat venció sin acordar un horario nuevo. Si el cliente pregunta por ese turno o pide reprogramarlo, explicale que quedó cancelado y ofrecele agendar uno nuevo — ese turno ya no existe para reagendar.`
  : '' }}
```

##### `prompt de agentes/cerebro/prompt-cerebro.md` — regla nueva

Regla / pointer: si en el input viene una `Nota interna` sobre una
renegociación vencida, seguirla — explicar que el turno quedó cancelado y
ofrecer agendar uno nuevo, sin intentar `Reagendar` ese turno. Copia de
referencia primero; Dueño la pega en el `AI Agent` de "Cerebro del agente".

**Pendiente a confirmar en modo profesor** (igual que en
`fix-enrutamiento-renegociacion.md`): dónde exactamente el `AI Agent` arma el
texto que recibe el modelo, para saber dónde interpolar
`notaRenegociacionVencida` (probablemente cerca de `contextoTemporal`).

## Próximos pasos

1. ✅ **Migración** (Dueño, SQL Editor de Supabase): estado `vencida` +
   columna `conversation_id`. Confirmado por MCP el 2026-09-08:
   `renegociaciones_activas_estado_check` = `CHECK (estado IN
   ('pendiente','resuelta','vencida'))` y columna `conversation_id bigint`
   creada.
2. ✅ **"Detectar turnos afectados"** (modo profesor): nodo
   `Guardar conversation_id en renegociación` entre `Buscar conversación
   vigente` y `Call 'Renegociación de turno'`, con `RETURNING id` +
   `onError: continueRegularOutput` (Decisión 9). Hecho el 2026-09-08;
   `n8n_validate_workflow` limpio salvo el falso positivo de typeVersion.
3. ~~**Prompt "Renegociación de turno"**: aclaración del plazo en el mensaje
   de apertura~~ → **DIFERIDO** (Decisión 6): Dentech no trabaja con seña.
   Movido a `futuras mejoras/avisar-plazo-de-vencimiento-en-renegociacion.md`.
4. 🟡 **Workflow nuevo "Vencer renegociaciones"** (`Lrwhqj6rgUkI7zDc`, modo
   profesor): armado por Dueño el 2026-09-08 con **10 nodos** (los 9 del plan
   + `Preparar mensaje de cierre`, el `Set` con el texto compartido). Revisado
   por MCP nodo por nodo: queries, expresiones, credenciales y cableado
   coinciden con la spec; los dos ramales (`true`/`false` de
   `¿Tiene conversación?`) vuelven a `Loop Over Items`.
   `n8n_validate_workflow`: 11/11 conexiones válidas, 14 expresiones OK, 0
   warnings; los 6 "errores" son todos el falso positivo de typeVersion
   (n8n 2.65.1 crea scheduleTrigger 1.4 / postgres 2.7 / set 3.5 /
   httpRequest 4.5 y el catálogo del MCP va una menor atrás).
   **Estado (2026-09-08):** el workflow está **inactivo** (confirmado por
   MCP) — se reactiva solo para la prueba controlada del paso 6. La fila
   `id=16` (turno 91) se **borró** el 2026-09-08 (`DELETE ... WHERE id = 16`);
   `renegociaciones_activas` quedó vacía.
5. ✅ **Parte B + `fix-enrutamiento-renegociacion.md`** — aplicados juntos en
   una sola pasada por Dueño el 2026-09-08 (los dos planes tocaban los mismos
   3 nodos):
   - Migración: columna `en_espera_primera_respuesta boolean NOT NULL DEFAULT
     true` en `renegociaciones_activas` (de `fix-enrutamiento`).
   - `Buscar renegociación activa`: query combinada (columnas de los dos
     planes + `WHERE` ampliado a `pendiente` **o** `vencida` reciente < 7 días
     + JOIN a `clientes den` para `dentista_nombre`).
   - `If: ¿tiene renegociación activa?`: condición nueva
     `estado === 'pendiente' AND en_espera_primera_respuesta === true`.
   - Nodo nuevo `Marcar renegociación como notificada` (Postgres, `UPDATE ...
     SET en_espera_primera_respuesta = false WHERE id = $1`,
     `onError: continueRegularOutput`) entre la rama `true` del `If` y
     `Call 'Renegociación de turno'`.
   - `Edit Fields`: campos string nuevos `notaRenegociacionPendiente` (guarda
     `estado === 'pendiente'`) y `notaRenegociacionVencida` (guarda
     `estado === 'vencida'`).
   - `AI Agent` System Message: bloque `## Contexto de esta conversación` con
     las 2 interpolaciones + pointer de uso. Copia de referencia:
     `prompt-cerebro.md` v31.
   - `n8n_validate_workflow` (`5ap95dap1xBGUVTw`): 53 conexiones válidas, 0
     inválidas, 40 expresiones OK. Único "error" = falso positivo de
     `typeVersion 2.7` del Postgres nuevo (n8n 2.65.1 vs catálogo MCP 2.6).
   - **Pendiente:** `AI Agent(reintento)` tiene su propia copia del System
     Message y la estructura lo muestra cableado (el handoff del 06/09 decía
     que la cadena de reintento estaba desconectada — confirmar). Si aplica,
     espejar las 2 líneas + pointer ahí. Refuerzo de un caso raro, no bloquea
     el retest.
6. **Retest.** Dos tandas independientes:
   - **Routing del Cerebro (Parte B + enrutamiento)** → ver "## Retest —
     Parte B + enrutamiento del Cerebro" abajo: SQL de setup por caso +
     mensaje + resultado esperado. Fila `id=16` ya borrada (2026-09-08),
     `renegociaciones_activas` vacía.
   - **Barrido "Vencer renegociaciones"** → ver "## Verificación" abajo.
     Requiere reactivar ese workflow (hoy inactivo) para la prueba
     controlada.
7. Con todo probado: notas de nodo (`nodos/nodos-Renegociación de turno/` —
   el nodo nuevo de "Detectar turnos afectados" + el workflow nuevo; decidir
   si el barrido va como flujo propio o dentro de esa carpeta),
   `index/index-Renegociación de turno.md` (sección "Pendientes" → mover a
   "Implementados", agregar el barrido a "Nodos principales" y "Conexiones"),
   `Acciones esperadas del agente.md` si corresponde. Recién ahí archivar el
   plan.

## Retest — Parte B + enrutamiento del Cerebro (2026-09-08, casos 2-3 reescritos 2026-09-09)

Prueba la pasada combinada del paso 5: cómo `5ap95dap1xBGUVTw` rutea según el
estado de la fila de `renegociaciones_activas`. Es **aparte** del retest del
barrido de "## Verificación" (ese prueba el workflow "Vencer renegociaciones").

> **2026-09-09 — el ruteo cambió.** Con `ruteo-renegociacion-multiturno.md`
> aplicado, el `If` mira **solo** `estado === 'pendiente'`: mientras la fila
> siga `pendiente`, **todos** los mensajes del paciente derivan a "Renegociación
> de turno" — no solo el primero. Deja de derivar recién cuando la fila pasa a
> un estado terminal (`resuelta` / `cancelada` / `vencida`). Ya no hay "guardia
> de un solo pase": la columna `en_espera_primera_respuesta` quedó vestigial y
> los casos de abajo no la tocan. Correr esta tanda **después** de aplicar ese
> plan en n8n.

**Cómo se corre:** secuencial. Por cada caso → correr su bloque SQL en el SQL
Editor de Supabase → mandar el mensaje de prueba por WhatsApp como **cliente 13**
(Dueño, `<tel-redactado>`) → mirar la respuesta del bot + cruzar con
`n8n_executions` de `5ap95dap1xBGUVTw` (¿hubo o no `Call 'Renegociación de
turno'`?) → siguiente caso.

**Ancla:** todos los casos apuntan al **turno 91** (cliente 13, dentista 9 =
Dentista A, tratamiento 1 = Limpieza, 2026-09-15 10:00, `confirmado`). No hay que
crear turnos.

**Estado de partida (2026-09-08):** `renegociaciones_activas` vacía (fila
`id=16` borrada).

### Caso 1 — fila `pendiente`, mensaje on-topic → **deriva**

```sql
DELETE FROM renegociaciones_activas WHERE cliente_id = 13;
INSERT INTO renegociaciones_activas
  (turno_id, cliente_id, dentista_id, motivo, estado, conversation_id)
VALUES (91, 13, 9, 'Dentista A bloqueó ese día (prueba)', 'pendiente', NULL);
```

Mensaje: "dale, ¿para cuándo lo pasamos?" (algo que retome la reprogramación).

Esperado: lo atiende **"Renegociación de turno"** (`Call 'Renegociación de
turno'` en la ejecución del Cerebro). La fila sigue `pendiente` — no cambia
ningún flag.

### Caso 2 — fila `pendiente`, mensaje off-topic → **deriva igual** (regla 9 v7)

Mismo SQL que el caso 1 (correlo de nuevo para resetear la fila a `pendiente`).

Mensaje: de otro tema, ej. "quiero sacar un turno nuevo con Dentista B".

Esperado: **igual deriva** a "Renegociación de turno" — mientras la fila esté
`pendiente`, el `If` no mira el contenido del mensaje. Lo que se verifica acá es
el **comportamiento del agente**, no el ruteo: con la regla 9 (prompt v7) el
agente de Renegociación reconoce el pedido con cortesía, le dice que eso lo
puede ver en un rato / que escriba de nuevo puntualmente para ese tema, y **no**
intenta agendar nada. Sigue enfocado en el turno movido. La fila sigue
`pendiente`. *(Limitación conocida v1: no hay hand-back automático del mensaje
puntual al Cerebro normal — diferido a `futuras mejoras/`.)*

### Caso 3 — segundo mensaje, fila sigue `pendiente` → **también deriva** (fix principal)

```sql
DELETE FROM renegociaciones_activas WHERE cliente_id = 13;
INSERT INTO renegociaciones_activas
  (turno_id, cliente_id, dentista_id, motivo, estado, conversation_id)
VALUES (91, 13, 9, 'Dentista A bloqueó ese día (prueba)', 'pendiente', NULL);
```

Mensajes: mandá **dos seguidos** en la misma conversación (ej. "el jueves no
puedo" y después "¿y el viernes?").

Esperado: **los dos** derivan a "Renegociación de turno" (`Call 'Renegociación
de turno'` en las dos ejecuciones del Cerebro). Antes del fix, el 2º caía en el
`AI Agent` normal. El ruteo deja de derivar recién cuando la fila pasa a
terminal — eso es el caso 4 (`vencida`) acá y el caso 5 del retest del doc 4
(`cancelada`).

Chequeo tras 1-3 (la fila no debería haber cambiado de estado):
```sql
SELECT id, estado, updated_at FROM renegociaciones_activas WHERE cliente_id = 13;
```

### Caso 4 — renegociación vencida → **NO deriva** (nota de vencida)

```sql
DELETE FROM renegociaciones_activas WHERE cliente_id = 13;
INSERT INTO renegociaciones_activas
  (turno_id, cliente_id, dentista_id, motivo, estado, conversation_id, updated_at)
VALUES (91, 13, 9, 'Dentista A bloqueó ese día (prueba)', 'vencida', NULL, now());
```

Mensaje: "hola, quería reagendar el turno que tenía con Dentista A".

Esperado: **NO** deriva. El `AI Agent` normal reconoce que ese turno quedó
cancelado (por la `notaRenegociacionVencida`) y ofrece agendar uno nuevo,
**sin** intentar `Reagendar` ese turno.

### Caso 5 — sin renegociación (regresión)

```sql
DELETE FROM renegociaciones_activas WHERE cliente_id = 13;
```

Mensaje: cualquier consulta normal. Esperado: comportamiento idéntico al
anterior a este cambio.

### Limpieza final

```sql
DELETE FROM renegociaciones_activas WHERE cliente_id = 13;
```

### Regresión general

- `n8n_validate_workflow` sobre `5ap95dap1xBGUVTw` en verde (salvo el falso
  positivo de `typeVersion 2.7` del Postgres nuevo).
- Sin ejecuciones nuevas `status: error` en `5ap95dap1xBGUVTw`.
- Pendiente aparte (no bloquea): espejar las 2 líneas de nota + el pointer en
  el System Message de `AI Agent(reintento)` si se confirma que esa cadena
  está activa en prod.

## Verificación

Escenario base: Dueño crea 1-2 turnos de prueba futuros para el dentista 9 con
clientes de prueba, y bloquea ese día haciéndose pasar por el dentista (su
script). Instancia única PROD.

1. **Vencimiento por los 72 h.**
   - Bloquear el día → la cascada crea la fila `pendiente`, el paciente
     recibe el mensaje de apertura, y la fila tiene `conversation_id` no nulo
     (verificar en Supabase).
   - Para no esperar 72 h reales: `UPDATE renegociaciones_activas SET
     created_at = now() - interval '73 hours' WHERE id = <id>` a mano.
   - Ejecutar "Vencer renegociaciones" manualmente (o esperar la corrida del
     `Schedule Trigger`).
   - Confirmar: la fila pasó a `vencida`; el turno pasó a `cancelado`
     (Supabase) y su evento de Google Calendar se borró; el paciente recibió
     el WhatsApp de cierre; hay una fila `assistant` nueva en
     `mensajes_historial` con ese texto. Cruzar con `n8n_executions` de
     "Vencer renegociaciones", "Cancelar turno" y "Sincronizar turno con
     Calendar".
2. **Vencimiento porque el turno ya pasó.** Fila `pendiente` con `created_at`
   reciente (< 72 h) pero cuyo turno tiene `fecha`/`hora_inicio` en el
   pasado → la corrida del barrido igual la vence y cancela.
3. **Guarda de carrera.** Fila `pendiente` que cumple los 73 h; entre el
   SELECT y el UPDATE, marcarla `resuelta` a mano (simular que el paciente
   reagendó) → `Marcar renegociación vencida` devuelve 0 filas y **no**
   cancela el turno ni avisa.
4. **Plazo fijo, no deslizante (Decisión 3).** Renegociación `pendiente`
   creada hace 73 h en la que el paciente **sí** venía respondiendo (dejar
   1-2 mensajes de prueba en la conversación, sin cerrar el reagendo) → el
   barrido igual la vence: contestar no estira el plazo.
5. **Vuelta tardía (Parte B).** Con la fila ya `vencida`, el paciente de
   prueba escribe "hola, quería reagendar el turno que tenía" → el mensaje lo
   atiende el `AI Agent` **normal** (no "Renegociación de turno"), y la
   respuesta reconoce que el turno quedó cancelado y ofrece agendar uno nuevo
   (no intenta reagendar). Cruzar con `n8n_executions` de "Cerebro del
   agente" que no hubo `Call 'Renegociación de turno'` en ese turno.
6. **Regresión: renegociación que sí se resuelve.** Bloqueo → cascada →
   paciente negocia y reagenda dentro de las 72 h → la fila queda `resuelta`
   (por `Cerrar renegociación si corresponde`), el barrido nunca la toca, el
   paciente no recibe ningún mensaje de vencimiento.
7. **Regresión: sin renegociaciones.** Correr "Vencer renegociaciones" con la
   tabla sin filas `pendiente` vencidas → 0 filas, no hace nada, sin errores.
8. **Caso sin `conversation_id`.** Fila `pendiente` vencida con
   `conversation_id` nulo a mano → se marca `vencida`, se cancela el turno, y
   llega el aviso a Telegram (`Avisar gap por Telegram`) en vez del WhatsApp.
   Este mismo camino cubre el modo de falla del nodo
   `Guardar conversation_id en renegociación` (Decisión 9): si ese UPDATE
   falla, la fila queda `pendiente` con `conversation_id` NULL y el paciente
   igual fue contactado en su momento por el `Call` (que corre gracias al
   `onError: continueRegularOutput`).
9. **Nodo de persistencia no-bloqueante (Decisión 9).** En una corrida de la
   cascada, forzar que `Guardar conversation_id en renegociación` falle (ej.
   un `WHERE id = -1` temporal, o cortar la credencial) → confirmar con
   `n8n_executions` de `QQNHlE4sFH5Lt74l` que la ejecución **no** queda en
   `error`, que `Call 'Renegociación de turno'` corre igual y el paciente
   recibe el mensaje de apertura, y que la fila queda `pendiente` con
   `conversation_id` NULL. Revertir el forzado después.

Cruces: `n8n_executions` sobre "Vencer renegociaciones", `qaIjHARdOqVI2nIt`,
`QQNHlE4sFH5Lt74l`, `5ap95dap1xBGUVTw`, `PG4C3sSwatVgIMjx`,
`EiYAShjmkhLNSSpj`; SQL sobre `renegociaciones_activas`, `turnos`,
`mensajes_historial`.
