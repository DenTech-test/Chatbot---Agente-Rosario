> Plan con nombre propio (no `latest.md`) porque `today's plan/latest.md` tiene
> abierta la tarea "Duración custom de turnos + gancho de cascada". Mismo
> criterio que `renegociacion-vencida.md`.

# Aviso al paciente cuando el dentista agenda, cancela o reagenda su turno

## Contexto

Hoy el sistema solo le avisa al paciente en un caso: cuando el dentista
bloquea un rango de horario que pisa turnos ya confirmados (Fase 3,
"Detectar turnos afectados" → "Renegociación de turno"). Las otras 3
acciones que el dentista ya puede hacer sobre la agenda de un paciente
puntual — agendarle un turno nuevo por nombre, cancelárselo o reagendárselo
— no avisan nada: el paciente se entera (o no) por su cuenta.

Esto ya está descripto como comportamiento esperado en
`resultados esperados/Comportamiento esperado del bot.md` (lado dentista,
puntos 2 y 3), pero nunca se implementó. Dueño pidió cerrarlo ahora: avisar
en los 3 casos y, para cancelar/reagendar, dejar la puerta abierta a que el
paciente pida un turno nuevo si el resultado no le sirve (ej. lo reagendás
para el jueves y a ese paciente no le queda bien).

## Alcance

**Incluido:**
- Aviso por WhatsApp al paciente en las 3 acciones del dentista: agendarle
  un turno nuevo por nombre, cancelarle un turno, reagendarle un turno.
- Para cancelar y reagendar, el aviso deja abierta la posibilidad de que el
  paciente pida un turno nuevo — lo resuelve el Cerebro normal cuando el
  paciente escribe, sin mecanismo nuevo de por medio.
- Clonado de "Agendar turno" → "Agendar turno (dentista)" (para poder
  agregar el aviso sin tocar el flujo que usan los pacientes al agendarse
  solos) y recableo de la tool correspondiente en "Asesor dentista".

**Explícitamente fuera de esta etapa:**
- **No se usa "Renegociación de turno" (tercer cerebro) para ninguna de
  estas 3 acciones** — ver Decisión 2. Bloqueo de horario sigue siendo el
  único disparador de ese mecanismo, sin cambios.
- Ninguna columna/tabla nueva en Supabase — se reutiliza `mensajes_historial`
  tal cual ya la usa "Vencer renegociaciones".
- El caso borde "el paciente no tiene ninguna conversación en Chatwoot
  todavía" (nunca escribió antes de que el dentista actúe sobre su turno) no
  se maneja de forma especial — mismo alcance que ya tiene hoy "Detectar
  turnos afectados" (tampoco lo contempla).
- La Función B de `today's plan/latest.md` (cascada por duración custom) es
  un plan aparte, sin relación con este.

## Decisiones (con el porqué)

### 1. Clonar "Agendar turno" en vez de agregar un flag al workflow compartido

"Agendar turno" (`mzjO31ZGj9opz0d4`) hoy lo usan tanto los pacientes
(agendándose solos, vía "Cerebro del agente") como el dentista (agendando
para un paciente por nombre, vía "Asesor dentista", pipeline 6) — es el
mismo workflow. Para que el aviso solo dispare en el segundo caso, se
clona a "Agendar turno (dentista)" y el aviso se agrega solo en la copia;
la tool de "Asesor dentista" pasa a apuntar a esa copia.

**Por qué**: el resultado es idéntico al de agregar un input booleano
(`notificar_paciente`) al workflow único con una rama condicional — la
diferencia es solo de implementación. Clonar es la opción más simple de
ejecutar en n8n (duplicar el workflow es una acción de un clic, y el aviso
se agrega en una copia aislada, sin tocar nada del camino que ya usan los
pacientes); el flag exige editar con cuidado un workflow compartido y ya
productivo, con más superficie para introducir un error que afecte también
el agendado de pacientes. Mismo patrón que ya está aplicado en "Cancelar
turno (dentista)" y "Reagendar turno (dentista)" (que también son clones
del original, por la misma razón de no mezclar dos caminos distintos en el
mismo workflow — ver decisión 4 de `asesor-dentista.md`).

### 2. Aviso simple por WhatsApp, sin IA y sin abrir fila de renegociación — no se reusa "Renegociación de turno"

Para las 3 acciones, el aviso es un mensaje de texto fijo (no lo redacta un
agente de IA), enviado directo a Chatwoot, igual que ya hace "Vencer
renegociaciones" al avisar que un turno quedó cancelado. Si el paciente
responde pidiendo un cambio, ese mensaje cae en el "Cerebro del agente"
normal — no hay ninguna fila nueva en `renegociaciones_activas` ni se
dispara "Renegociación de turno" (el "tercer cerebro").

**Por qué**: se evaluó reusar el mismo mecanismo que ya usa el bloqueo de
horario (`Detectar turnos afectados` → `Renegociación de turno`,
`es_inicio = true`) para cancelar/reagendar, pero tiene un problema real:
la única herramienta de cierre de "Renegociación de turno" es
`Call 'Reagendar turno'`, que necesita que el turno original siga
`estado = 'confirmado'` para poder moverlo. "Cancelar turno (dentista)" ya
deja el turno en `cancelado` de forma inmediata (comportamiento probado
desde 2026-08-10, no conviene tocarlo) — si se dispara "Renegociación de
turno" apuntando a ese `turno_id`, su intento de reagendar fallaría
("Ese turno ya no está disponible para reagendar"), el mismo tipo de bug de
grounding que ya se corrigió varias veces en este proyecto. Arreglarlo bien
significaría sumarle a "Renegociación de turno" una herramienta nueva
("Agendar turno", para cuando no hay turno existente que mover) — viable,
pero es cirugía extra sobre un agente de producción ya afinado con 9 reglas
iterativas a fuerza de bugs reales. El aviso simple + seguimiento por el
Cerebro normal da un resultado equivalente (el paciente se entera y puede
pedir un turno nuevo) sin ese riesgo: el Cerebro ya sabe agendar un turno
desde cero y ya negocia ofreciendo horarios/dentistas alternativos cuando
el pedido puntual no está libre (`Acciones esperadas del agente.md`, fila
1). Se aplica el mismo criterio a "agendar" por prolijidad — ahí ni
siquiera hace falta reagendar nada, es solo un aviso.

### 3. El aviso de agendar/reagendar espera la sincronización con Calendar; el de cancelar no

En "Agendar turno (dentista)" y "Reagendar turno (dentista)", el aviso
cuelga de la rama `true` de `¿Sync exitosa?` (en paralelo con `Responder
éxito`), no antes. En "Cancelar turno (dentista)" cuelga de `Update rows in
a table`, en paralelo con `Call 'Sincronizar turno con Calendar'`, sin
esperar su resultado.

**Por qué**: en agendar/reagendar, si la sincronización con Google Calendar
falla, el cambio se revierte (`Reagendar turno (dentista)`) o el turno
queda marcado `error` (`Agendar turno (dentista)`) — avisarle al paciente
ahí sería confirmarle un cambio que en los hechos no quedó aplicado. En
cancelar, la baja en la base ya es efectiva e irreversible en ese punto (no
hay ningún nodo que "revierta" una cancelación); si specifically el borrado
del evento de Calendar falla, ya existe un aviso aparte a Dueño por
Telegram (`Send a text message`, ya productivo) — no hay motivo para
demorarle el aviso al paciente por un detalle de sincronización visual que
no cambia que su turno ya no existe.

### 4. `account_id` fijo en `1`, no se agrega como input nuevo

Los nodos HTTP que apuntan a Chatwoot usan `.../accounts/1/...` fijo en la
URL, igual que "Vencer renegociaciones", en vez de sumar un input
`account_id` a los triggers (como sí hace "Detectar turnos afectados").

**Por qué**: es la única cuenta de Chatwoot del proyecto — agregar el input
y pasarlo desde "Asesor dentista" en las 3 tools sería plomería sin
beneficio real. Si el día de mañana hay más de una cuenta (ver alcance
SaaS multi-clínica), se revisa junto con el resto de los IDs fijos del
proyecto, no antes.

## Nodos, parámetros, credenciales y servicios definidos

### Función 1 — Agendar turno para un paciente (dentista)

#### Workflow nuevo: "Agendar turno (dentista)"

Se crea duplicando "Agendar turno" (`mzjO31ZGj9opz0d4`) tal cual (los 15
nodos existentes, sin tocar ninguno) y agregando los 6 nodos de abajo. Los
nombres de nodo existentes (`Agendar turno` el trigger, `¿Sync exitosa?`,
`Responder éxito`, etc.) se mantienen — las expresiones nuevas los
referencian igual que el resto del workflow ya lo hace.

##### Nodo nuevo: `Traer datos de contacto` (`n8n-nodes-base.postgres`, v2.6)

Trae teléfono/nombre del paciente y nombre del dentista — el workflow
original nunca los necesitó, solo trabaja con los `id` numéricos.

**Ubicación en n8n:** Operation → Execute Query.

**Campo: Query**
```sql
SELECT cli.numero AS telefono_paciente, cli.nombre AS nombre_paciente,
       den.nombre AS nombre_dentista
FROM clientes cli, clientes den
WHERE cli.id = $1 AND den.id = $2
```

**Campo: Query Replacement**
```
={{ [$('Agendar turno').item.json.cliente_id, $('Agendar turno').item.json.dentista_id] }}
```

**Credencial/servicio:** `Postgres account` (`BxgCJtUlvqAcshZQ`).
**Conecta a:** `Buscar contacto en Chatwoot (agendar dentista)`.
**Cuelga de:** salida `true` de `¿Sync exitosa?` (en paralelo con
`Responder éxito`, sin reemplazarlo).

##### Nodo nuevo: `Buscar contacto en Chatwoot (agendar dentista)` (`n8n-nodes-base.httpRequest`, v4.4, GET)

Mismo patrón que el nodo homónimo de "Detectar turnos afectados".

**Parámetros simples:**

| Campo | Valor |
|---|---|
| Method | GET |
| URL | `=https://<CHATWOOT_HOST>/api/v1/accounts/1/contacts/search?q={{ $('Traer datos de contacto').item.json.telefono_paciente }}` |
| Authentication | Generic Credential Type → Header Auth |

**Credencial/servicio:** `Header Auth - Agente (chatwoot admin)`.
**Conecta a:** `Buscar conversación vigente (agendar dentista)`.

##### Nodo nuevo: `Buscar conversación vigente (agendar dentista)` (`n8n-nodes-base.httpRequest`, v4.4, GET)

**Parámetros simples:**

| Campo | Valor |
|---|---|
| Method | GET |
| URL | `=https://<CHATWOOT_HOST>/api/v1/accounts/1/contacts/{{ $json.payload[0].id }}/conversations` |
| Authentication | Generic Credential Type → Header Auth |

**Credencial/servicio:** `Header Auth - Agente (chatwoot admin)`.
**Conecta a:** `Preparar mensaje de agendado`.

##### Nodo nuevo: `Preparar mensaje de agendado` (`n8n-nodes-base.set`, v3.4)

Calcula una sola vez el texto y la conversación destino, para que el envío
y el guardado en historial referencien lo mismo (mismo patrón que
`Preparar mensaje de cierre` en "Vencer renegociaciones"). `Include Other
Fields`: On.

**Parámetros extensos:**

**Campo: Assignments**

| Nombre | Tipo | Valor |
|---|---|---|
| `conversationId` | Number | `={{ $json.payload.sort((a,b) => b.last_activity_at - a.last_activity_at)[0].id }}` |
| `mensajeAgendado` | String | `=Hola {{ $('Traer datos de contacto').item.json.nombre_paciente }}, {{ $('Traer datos de contacto').item.json.nombre_dentista }} te agendó un turno para el {{ $('Agendar turno').item.json.fecha }} a las {{ $('Agendar turno').item.json.hora_inicio }}hs. Cualquier cosa, escribinos por acá.` |

**Conecta a:** `Avisar al paciente (agendar dentista)`.

##### Nodo nuevo: `Avisar al paciente (agendar dentista)` (`n8n-nodes-base.httpRequest`, v4.4, POST)

**Parámetros simples:**

| Campo | Valor |
|---|---|
| Method | POST |
| URL | `=https://<CHATWOOT_HOST>/api/v1/accounts/1/conversations/{{ $json.conversationId }}/messages` |
| Send Headers | On — `Content-Type: application/json` |
| Send Body | On |

**Campo: Body Parameters → `content`**
```
={{ $json.mensajeAgendado }}
```

**Credencial/servicio:** `Header Auth - Agent Bot (Recepción Anterior)` (`FYcxpI51skYx27JV`).
**Conecta a:** `Guardar aviso en historial (agendar dentista)`.

##### Nodo nuevo: `Guardar aviso en historial (agendar dentista)` (`n8n-nodes-base.postgres`, v2.6)

**Campo: Query**
```sql
INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido)
VALUES ($1, $2, 'assistant', $3)
```

**Campo: Query Replacement**
```
={{ [$json.conversationId, $('Traer datos de contacto').item.json.telefono_paciente, $json.mensajeAgendado] }}
```

**Credencial/servicio:** `Postgres account` (`BxgCJtUlvqAcshZQ`).
**Conecta a:** nada (nodo final de esta rama).

#### Edición en "Asesor dentista" (`ATCmt3cnHKezcwZw`)

##### Nodo: `Call 'Agendar turno'` (tool del `AI Agent`, pipeline 6)

Cambiar el `workflowId` de `mzjO31ZGj9opz0d4` ("Agendar turno") al de la
copia nueva "Agendar turno (dentista)" (el id lo asigna n8n al duplicar).
Ningún otro campo de este nodo cambia (sigue mandando `cliente_id`,
`dentista_id`, `tratamiento_id`, `fecha`, `hora_inicio` igual que hoy).

---

### Función 2 — Cancelar turno de un paciente (dentista)

Todo dentro de "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`). No se toca
"Cancelar turno" (el de pacientes, `PG4C3sSwatVgIMjx`).

#### Nodo existente a editar: `Traer turno`

Se amplía el `SELECT` para traer los datos que hoy no trae (`cliente_id`,
`tratamiento_id`, `fecha`, `hora_inicio` del turno, y nombre/teléfono del
paciente + nombre del dentista). La condición `WHERE` y el `Query
Replacement` no cambian.

**Campo: Query** (reemplaza la actual)
```sql
SELECT t.id, t.dentista_id, t.cliente_id, t.tratamiento_id, t.fecha, t.hora_inicio,
       t.google_event_id, c.google_calendar_id, c.nombre AS nombre_dentista,
       cli.numero AS telefono_paciente, cli.nombre AS nombre_paciente
FROM turnos t
JOIN clientes c ON c.id = t.dentista_id
JOIN clientes cli ON cli.id = t.cliente_id
WHERE t.id = $1 AND t.dentista_id = $2 AND t.estado = 'confirmado'
```

#### Nodo nuevo: `Buscar contacto en Chatwoot (cancelar dentista)` (`n8n-nodes-base.httpRequest`, v4.4, GET)

**Parámetros simples:**

| Campo | Valor |
|---|---|
| Method | GET |
| URL | `=https://<CHATWOOT_HOST>/api/v1/accounts/1/contacts/search?q={{ $('Traer turno').item.json.telefono_paciente }}` |
| Authentication | Generic Credential Type → Header Auth |

**Credencial/servicio:** `Header Auth - Agente (chatwoot admin)`.
**Conecta a:** `Buscar conversación vigente (cancelar dentista)`.
**Cuelga de:** `Update rows in a table` (en paralelo con `Call 'Sincronizar
turno con Calendar'`, ya existente — no lo reemplaza).

#### Nodo nuevo: `Buscar conversación vigente (cancelar dentista)` (`n8n-nodes-base.httpRequest`, v4.4, GET)

**Parámetros simples:**

| Campo | Valor |
|---|---|
| Method | GET |
| URL | `=https://<CHATWOOT_HOST>/api/v1/accounts/1/contacts/{{ $json.payload[0].id }}/conversations` |

**Credencial/servicio:** `Header Auth - Agente (chatwoot admin)`.
**Conecta a:** `Preparar mensaje de cancelación`.

#### Nodo nuevo: `Preparar mensaje de cancelación` (`n8n-nodes-base.set`, v3.4)

`Include Other Fields`: On.

**Campo: Assignments**

| Nombre | Tipo | Valor |
|---|---|---|
| `conversationId` | Number | `={{ $json.payload.sort((a,b) => b.last_activity_at - a.last_activity_at)[0].id }}` |
| `mensajeCancelacion` | String | `=Hola {{ $('Traer turno').item.json.nombre_paciente }}, {{ $('Traer turno').item.json.nombre_dentista }} tuvo que cancelar tu turno del {{ $('Traer turno').item.json.fecha }} a las {{ $('Traer turno').item.json.hora_inicio }}hs. Escribinos cuándo te quedaría bien reagendarlo y vemos los horarios disponibles.` |

**Conecta a:** `Avisar al paciente (cancelar dentista)`.

#### Nodo nuevo: `Avisar al paciente (cancelar dentista)` (`n8n-nodes-base.httpRequest`, v4.4, POST)

**Parámetros simples:**

| Campo | Valor |
|---|---|
| Method | POST |
| URL | `=https://<CHATWOOT_HOST>/api/v1/accounts/1/conversations/{{ $json.conversationId }}/messages` |
| Send Headers | On — `Content-Type: application/json` |
| Send Body | On |

**Campo: Body Parameters → `content`**
```
={{ $json.mensajeCancelacion }}
```

**Credencial/servicio:** `Header Auth - Agent Bot (Recepción Anterior)` (`FYcxpI51skYx27JV`).
**Conecta a:** `Guardar aviso en historial (cancelar dentista)`.

#### Nodo nuevo: `Guardar aviso en historial (cancelar dentista)` (`n8n-nodes-base.postgres`, v2.6)

**Campo: Query**
```sql
INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido)
VALUES ($1, $2, 'assistant', $3)
```

**Campo: Query Replacement**
```
={{ [$json.conversationId, $('Traer turno').item.json.telefono_paciente, $json.mensajeCancelacion] }}
```

**Credencial/servicio:** `Postgres account` (`BxgCJtUlvqAcshZQ`).
**Conecta a:** nada (nodo final de esta rama).

---

### Función 3 — Reagendar turno de un paciente (dentista)

Todo dentro de "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`). No se
toca "Reagendar turno" (el de pacientes, `ffX2QZ5G98mx0J4U`).

#### Nodo existente a editar: `Traer turno`

Mismo criterio que en Cancelar: se suma `cliente_id`, `tratamiento_id` (ya
estaba), teléfono/nombre del paciente y nombre del dentista. `es_futuro` se
mantiene igual.

**Campo: Query** (reemplaza la actual)
```sql
SELECT t.id, t.fecha, t.hora_inicio, t.hora_fin, t.dentista_id, t.cliente_id, t.tratamiento_id,
       t.google_event_id, c.google_calendar_id, c.nombre AS nombre_dentista,
       cli.numero AS telefono_paciente, cli.nombre AS nombre_paciente,
       (t.fecha + t.hora_inicio) > now() AS es_futuro
FROM turnos t
JOIN clientes c ON c.id = t.dentista_id
JOIN clientes cli ON cli.id = t.cliente_id
WHERE t.id = $1 AND t.dentista_id = $2 AND t.estado = 'confirmado'
```

#### Nodo nuevo: `Buscar contacto en Chatwoot (reagendar dentista)` (`n8n-nodes-base.httpRequest`, v4.4, GET)

**Parámetros simples:**

| Campo | Valor |
|---|---|
| Method | GET |
| URL | `=https://<CHATWOOT_HOST>/api/v1/accounts/1/contacts/search?q={{ $('Traer turno').item.json.telefono_paciente }}` |

**Credencial/servicio:** `Header Auth - Agente (chatwoot admin)`.
**Conecta a:** `Buscar conversación vigente (reagendar dentista)`.
**Cuelga de:** salida `true` de `¿Sync exitosa?` (en paralelo con
`Responder éxito`, sin reemplazarlo).

#### Nodo nuevo: `Buscar conversación vigente (reagendar dentista)` (`n8n-nodes-base.httpRequest`, v4.4, GET)

**Parámetros simples:**

| Campo | Valor |
|---|---|
| Method | GET |
| URL | `=https://<CHATWOOT_HOST>/api/v1/accounts/1/contacts/{{ $json.payload[0].id }}/conversations` |

**Credencial/servicio:** `Header Auth - Agente (chatwoot admin)`.
**Conecta a:** `Preparar mensaje de reagendado`.

#### Nodo nuevo: `Preparar mensaje de reagendado` (`n8n-nodes-base.set`, v3.4)

`Include Other Fields`: On.

**Campo: Assignments**

| Nombre | Tipo | Valor |
|---|---|---|
| `conversationId` | Number | `={{ $json.payload.sort((a,b) => b.last_activity_at - a.last_activity_at)[0].id }}` |
| `mensajeReagendado` | String | `=Hola {{ $('Traer turno').item.json.nombre_paciente }}, {{ $('Traer turno').item.json.nombre_dentista }} movió tu turno para el {{ $('Reagendar turno').item.json.nueva_fecha }} a las {{ $('Reagendar turno').item.json.nueva_hora_inicio }}hs. Si por algo ese horario no te sirve, escribinos y lo vemos.` |

**Conecta a:** `Avisar al paciente (reagendar dentista)`.

#### Nodo nuevo: `Avisar al paciente (reagendar dentista)` (`n8n-nodes-base.httpRequest`, v4.4, POST)

**Parámetros simples:**

| Campo | Valor |
|---|---|
| Method | POST |
| URL | `=https://<CHATWOOT_HOST>/api/v1/accounts/1/conversations/{{ $json.conversationId }}/messages` |
| Send Headers | On — `Content-Type: application/json` |
| Send Body | On |

**Campo: Body Parameters → `content`**
```
={{ $json.mensajeReagendado }}
```

**Credencial/servicio:** `Header Auth - Agent Bot (Recepción Anterior)` (`FYcxpI51skYx27JV`).
**Conecta a:** `Guardar aviso en historial (reagendar dentista)`.

#### Nodo nuevo: `Guardar aviso en historial (reagendar dentista)` (`n8n-nodes-base.postgres`, v2.6)

**Campo: Query**
```sql
INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido)
VALUES ($1, $2, 'assistant', $3)
```

**Campo: Query Replacement**
```
={{ [$json.conversationId, $('Traer turno').item.json.telefono_paciente, $json.mensajeReagendado] }}
```

**Credencial/servicio:** `Postgres account` (`BxgCJtUlvqAcshZQ`).
**Conecta a:** nada (nodo final de esta rama).

## Próximos pasos

1. **"Agendar turno (dentista)"** (Dueño, modo profesor): duplicar "Agendar
   turno" en n8n, renombrar la copia, agregar los 6 nodos nuevos de la
   Función 1.
2. **"Asesor dentista"**: repuntar el `workflowId` de `Call 'Agendar
   turno'` al nuevo clon.
3. **"Cancelar turno (dentista)"** (modo profesor): editar la query de
   `Traer turno` + agregar los 4 nodos nuevos de la Función 2.
4. **"Reagendar turno (dentista)"** (modo profesor): editar la query de
   `Traer turno` + agregar los 4 nodos nuevos de la Función 3.
5. `n8n_validate_workflow` (solo lectura) sobre los 3 workflows tocados,
   para confirmar conexiones/expresiones antes de probar.
6. Probar según la sección de Verificación.
7. Con todo probado: notas de nodo nuevas en `nodos/nodos-Asesor dentista/`
   (los 14 nodos nuevos entre las 3 funciones + la edición de `Call
   'Agendar turno'`), actualizar `project status/node-list-Asesor
   dentista.md`, `index/index-Asesor dentista.md`, y la fila
   correspondiente de `resultados esperados/Acciones esperadas del
   agente.md` si corresponde agregar una fila nueva para "Agendar turno
   (dentista)" con aviso. Recién ahí archivar este plan.

## Verificación

- **Agendar (dentista):** como dentista, "agendame un turno para [paciente
  existente] para tal día" → el turno queda `confirmado` en Supabase +
  evento en Calendar (regresión de lo que ya funciona) y el paciente recibe
  el WhatsApp de aviso con fecha/hora correctas. Confirmar fila nueva en
  `mensajes_historial` (`rol='assistant'`). Cruzar con `n8n_executions` del
  clon nuevo.
- **Cancelar (dentista):** como dentista, cancelar un turno de un paciente
  de prueba → turno pasa a `cancelado`, evento de Calendar borrado
  (regresión), y el paciente recibe el aviso de cancelación invitando a
  reagendar. Responder desde el número de ese paciente pidiendo un turno
  nuevo → confirmar que lo atiende el "Cerebro del agente" normal (no
  "Renegociación de turno") y que puede agendarle uno.
- **Reagendar (dentista):** como dentista, mover el turno de un paciente de
  prueba a otro horario → turno actualizado + evento de Calendar movido
  (regresión), paciente recibe el aviso con la fecha/hora nueva. Responder
  diciendo que ese horario no sirve → confirmar que el "Cerebro del agente"
  normal lo reagenda usando el `turno_id` existente.
- **Regresión — sincronización fallida:** forzar una falla de Calendar (ej.
  `google_event_id` inválido a mano) en agendar y en reagendar → confirmar
  que el paciente **no** recibe ningún aviso (el turno quedó en `error` o
  se revirtió). En cancelar, confirmar que el paciente **sí** recibe el
  aviso aunque el borrado del evento falle (y que a Dueño le sigue llegando
  el Telegram de siempre).
- **Regresión — agendado de pacientes:** un paciente agendándose solo por
  WhatsApp (flujo normal del Cerebro) no debe generar ningún aviso
  duplicado ni tocar el clon nuevo — confirmar que sigue usando
  `mzjO31ZGj9opz0d4` sin cambios.
- `n8n_validate_workflow` en verde sobre los 3 workflows tocados, sin
  ejecuciones `status: error` nuevas.
