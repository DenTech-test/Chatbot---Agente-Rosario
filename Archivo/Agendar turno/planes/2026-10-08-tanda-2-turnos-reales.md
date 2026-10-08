> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** ✅ Cerrado (2026-10-08; mensaje real de Dueño por WhatsApp ✅ 22:06-22:10 UTC: turno 169 agendado y cancelado, eventos `creado` y `cambio_estado`→`cancelado` con `origen = 'paciente'`, `modificado_por` vacío, ejecuciones en `success`)
> - [x] 7 Cerrar y aprender (documentación de Codex, 153.952 tokens, 26 archivos, revisada por Claude con `git diff` + `check_datos.py` OK; temas 5, 6 y 18 (1ª viñeta) ✅ en hallazgos; plan archivado en `Archivo/Agendar turno/planes/2026-10-08-tanda-2-turnos-reales.md`)
> - [x] 5 Monitorear (Codex, 2º intento — el 1º lo cortó la PC sin batería —, 105.178 tokens: todo ✅ salvo 12017, el error esperado de T2 antes de la Ronda 1; errores sueltos: ninguno, tampoco en uso real después de 03:05Z)
> - [x] 6 Corregir (Ronda 1: If de `¿existe turno error previo?`, preexistente)
> - Aprender ✅: patrón 28 (2ª vez), casos A15 y B12 + corrida 08/10 + limpieza del historial en `pruebas/casos.md`, temas 38-40 en hallazgos, paso 4 de `historial-de-turnos.md` ✅
> - [x] 4 Probar (borrador inicio 01:53:34 UTC, 13/13 ✅ con la Ronda 1; publicados los 8 con OK de Dueño; bandeja inicio 02:13:40 UTC, 16/16 ✅; limpieza ✅)
> **Versiones publicadas:** Agendar `39ebeec1`, Agendar (dentista) `c978144e`, Reagendar `39182308`, Reagendar (dentista) `3049b0d4`, Cancelar `fe55e552`, Cancelar (dentista) `6db061dc`, Registrar cierre `d472b1a9`, Vencer `8d3030ee`. Para volver atrás: `restore_workflow_version` o los respaldos `<id>-2026-10-07-2248.json`.
> **Ronda 1** (If de `¿existe turno error previo?`, preexistente): construida por Claude, validada por Codex ("Coincide"), T1/T2/T6b ✅.
> - [x] 1 Planificar (OK Dueño 2026-10-07; revisión de Codex incorporada)
> - [x] 2 Construir (Codex, 08/10 01:49-01:51 UTC, 98.901 tokens; respaldos `respaldos-n8n/<id>-2026-10-07-2248.json`; borradores updatedAt 2026-10-08T01:51:07.460Z / 01:51:08.122Z / 01:51:08.864Z / 01:51:09.614Z / 01:50:56.663Z / 01:50:57.524Z / 01:51:09.907Z / 01:50:58.555Z en el orden de abajo; validación: 0 errores nuevos, 0 warnings, solo los falsos positivos de `typeVersion` y el error previo de `Marcar turno con error de sync`; decisiones fuera del encargo: ninguna) · [x] 3 Validar (vuelta 1: revisor Sonnet "Coincide", por diff de respaldos 2248→2252; versión publicada de los 8 sin cambios; patrón 27 visto en el texto de Telegram, preexistente y fuera del encargo) · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo** (updatedAt al planificar, leído el 2026-10-07):
> - `Agendar turno` (`mzjO31ZGj9opz0d4`, 2026-10-06T22:18:23.328Z)
> - `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`, 2026-10-06T22:18:23.817Z)
> - `Reagendar turno` (`ffX2QZ5G98mx0J4U`, 2026-10-04T18:31:58.782Z)
> - `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`, 2026-10-04T18:31:59.151Z)
> - `Cancelar turno` (`PG4C3sSwatVgIMjx`, 2026-10-02T23:55:56.868Z)
> - `Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`, 2026-10-03T02:28:25.753Z)
> - `Registrar cierre de día` (`fsXcGxrDrZO6IbQS`, 2026-10-02T20:59:44.271Z)
> - `Vencer renegociaciones` (`Lrwhqj6rgUkI7zDc`, 2026-10-02T20:59:46.986Z)

# Tanda 2 de hallazgos: cada cambio de turno dice quién lo hizo

## Contexto

Segunda tanda del orden acordado el 06/10 (handoff). Junta los temas de
`hallazgos-documentacion.md` que tocan cómo se escriben los turnos:

| Tema | Qué decía | Qué se encontró hoy en n8n |
|---|---|---|
| 6 | `Traer turno` de Reagendar compara contra `now()` sin pasar a hora de la clínica: un turno de hoy puede darse por pasado | **Ya está arreglado** en los dos (`Reagendar turno` y `Reagendar turno (dentista)`): los dos usan `now() AT TIME ZONE 'America/Argentina/Buenos_Aires'`. El hallazgo quedó viejo. Solo se marca ✅ al cerrar |
| 5 | Ningún flujo de turnos completa `modificado_por` | Sigue igual, y es más amplio que lo anotado: **13 nodos que escriben en `turnos`, en 7 workflows**, más 2 cambios de apoyo (la entrada `origen` de `Cancelar turno` y quien se la pasa desde `Vencer renegociaciones`): 15 cambios en 8 workflows (tabla de abajo) |
| 18 (1ª viñeta) | `Registrar cierre de día` tampoco lo completa | Sigue igual; entra acá |

**Qué es `modificado_por` y por qué importa ahora.** La base guarda un
historial de cada cambio de turno (`turnos_eventos`, plan
`historial-de-turnos.md`). Cada evento tiene un `origen`: quién hizo el
cambio. Hoy los ~170 eventos del bot tienen `origen` vacío, porque ningún
workflow le dice a la base quién es. Ejemplo: si mañana el panel muestra "10
cancelaciones esta semana", no se puede saber si fueron 10 pacientes que
cancelaron o un dentista que canceló 10 turnos — dos problemas distintos. El
dato no se puede reconstruir después: lo que entre sin "quién" queda así. Por
eso tiene que estar antes del primer turno real (~15/10).

**Cómo funciona hoy en la base** (verificado el 07/10 con `db.py`, lectura):
el workflow pone `modificado_por` en el mismo `INSERT`/`UPDATE`; el trigger
`turnos_registrar_evento` lo copia al evento como `origen` y vuelve a dejar la
columna vacía. Si un workflow no lo pone, el evento se guarda igual con
`origen` vacío.

**Las 13 escrituras y los 2 cambios de apoyo** (todas las escrituras que hay
en n8n; búsqueda en los 41 workflows, confirmada por Codex):

| Workflow | Nodo | Qué hace | Valor |
|---|---|---|---|
| Agendar turno | `Insertar turno` | crea el turno | `paciente` |
| Agendar turno | `Reactiva turno existente` | reusa un turno `error` del mismo horario | `paciente` |
| Agendar turno | `Marcar turno con error de sync` | falló Calendar → `estado = 'error'` | `sistema` |
| Agendar turno (dentista) | los mismos 3 | ídem | `dentista`, `dentista`, `sistema` |
| Reagendar turno | `Actualizar turno` | mueve el turno | `paciente` |
| Reagendar turno | `Revertir turno a horario anterior` | falló Calendar → vuelve al horario viejo | `sistema` |
| Reagendar turno (dentista) | los mismos 2 | ídem | `dentista`, `sistema` |
| Cancelar turno | `Update rows in a table` | `estado = 'cancelado'` | entrada `origen`, si viene vacía `paciente` (decisión 2) |
| Cancelar turno (dentista) | `Update rows in a table` | ídem | `dentista` |
| Registrar cierre de día | `Registrar cierre` | `atendido` / `ausente` | `dentista` si `confirmado`, `sistema` si es el barrido |
| Vencer renegociaciones | `Call 'Cancelar turno'` | (no escribe: llama a `Cancelar turno`) | le pasa `origen = 'sistema'` |

`Sincronizar turno con Calendar` → `Guardar google_event_id` también escribe
en `turnos`, pero solo el id del evento: no genera evento de historial (lo
dice el plan de historial) y no se toca.

## Alcance

**Entra:** los 15 cambios de arriba y, en los mismos workflows, tres
arreglos chicos de fallas ya conocidas que encontró la revisión de Codex
(decisión 5):
- **Aviso de Telegram de los dos Agendar** (`Send a text message`): cuando el
  turno se reactiva, el texto busca el id en `Insertar turno`, que en ese
  camino no corrió; y no tiene `onError`, así que si el aviso falla se cae la
  respuesta (patrón 4).
- **Avisos al paciente del dentista** (4 nodos de búsqueda en Chatwoot de
  `Reagendar turno (dentista)` y `Cancelar turno (dentista)`) sin `onError`:
  el turno queda cambiado y el bot dice "no se pudo" (patrón 4).
- **`Vencer renegociaciones` sin `errorWorkflow`** (patrón 7): si falla de
  noche, nadie se entera.

Ningún prompt cambia: los agentes no ven `modificado_por` ni la entrada nueva
`origen`.

**No entra (y por qué):**
- **Tema 6:** ya está aplicado (ver Contexto). Solo se marca ✅ en el cierre.
- **Hallazgo nuevo de esta planificación, va como tema 38:** el CHECK
  `turnos_modificado_por_chk` (solo `paciente`, `dentista`, `sistema`,
  `panel`) **nunca frena nada**. El trigger vacía la columna antes de que
  Postgres revise el CHECK. Por eso la base ya tiene orígenes como
  `claude_pruebas` o `prueba`, de las pruebas manuales. Arreglarlo es un
  cambio de estructura en la base (SQL que corre Dueño) y tiene su propia
  decisión: si el origen está mal, ¿se rechaza el turno o se guarda con
  origen vacío? Va aparte. **Efecto en esta tanda:** nada frena una falta de
  ortografía en n8n (`Paciente` en vez de `paciente`), así que el Validar y
  el Probar revisan el texto exacto.
- **Hallazgo de la revisión de Codex, va como tema 39:** `Vencer
  renegociaciones` primero marca la renegociación `vencida` y después llama a
  `Cancelar turno`. Si la cancelación falla, el turno queda `confirmado` y la
  corrida siguiente ya no lo vuelve a tomar (patrones 6 y 20). Arreglarlo
  cambia el orden del cron y qué pasa con un lote a medias: es un rediseño,
  no un arreglo de una línea. T11 prueba solo el camino bueno.
- **Los crons de Stock y `Limpieza de turnos sin calendario`:** no escriben
  en `turnos` (`Limpieza…` está apagado y solo lee). El barrido de turnos sin
  confirmar escribe a través de `Registrar cierre de día`, que sí entra.
- **El panel (`panel`):** todavía no existe.

## Decisiones (con el porqué)

### 1. Lo que hace el sistema solo va como `sistema`, aunque lo haya provocado una persona
`Marcar turno con error de sync` y `Revertir turno a horario anterior` corren
cuando falla Google Calendar, no porque alguien lo pidió.
**Por qué:** el historial tiene que separar "lo decidió una persona" de "lo
hizo la máquina para deshacer una falla". Si el reverso de un reagendo
quedara como `paciente`, el panel contaría dos reprogramaciones del paciente
donde hubo una que no salió. Con `sistema`, esos eventos se filtran solos.

### 2. `Cancelar turno` recibe el `origen` de quien lo llama, con `paciente` por defecto
A `Cancelar turno` lo llaman tres workflows: el Cerebro y `Cancelar turno
(renegociación)`, que son el paciente, y el cron `Vencer renegociaciones`,
que es el sistema (cancela solo cuando el paciente no contestó en 72 h). Un
valor fijo marcaría mal a uno de los dos. Se agrega una entrada `origen` al
trigger; si viene vacía vale `paciente`, y solo `Vencer renegociaciones` la
completa.
**Por qué:** con el valor por defecto, el Cerebro y `Cancelar turno
(renegociación)` no se tocan. El Cerebro es el agente más usado y no tiene
por qué entrar en esta tanda; el agente tampoco ve la entrada nueva, porque
no está en el mapeo de su herramienta.

### 3. `Registrar cierre de día` decide con el `confirmado` que ya recibe
`modificado_por = CASE WHEN $4::boolean THEN 'dentista' ELSE 'sistema' END`.
**Por qué:** es exactamente lo que ya distingue la confirmación del dentista
(`confirmado = true`, desde Stock) del barrido nocturno (`confirmado =
false`). Es la regla escrita en `historial-de-turnos.md` y no necesita una
entrada nueva.

### 4. En los nodos de tabla, la columna se agrega al esquema guardado del nodo
Los nodos Postgres de tipo insert/update (`Insertar turno`, `Actualizar
turno`, `Update rows in a table`) guardan su propia lista de columnas, armada
antes de que existiera `modificado_por`: hoy no la tienen.
**Por qué:** si se agrega solo el valor y no la columna al esquema, el nodo
puede ignorarla en silencio. Es lo mismo que hace el botón "refrescar
columnas" de la UI.

### 5. Los arreglos de patrones conocidos en los mismos workflows viajan en esta tanda
El aviso de Telegram, los 4 avisos del dentista y el `errorWorkflow` del
cron.
**Por qué:** son el arreglo estándar de los patrones 4 y 7, de un parámetro
cada uno, en workflows que ya se respaldan, prueban y publican en esta tanda.
Dejarlos para otra tanda obliga a repetir todo el ciclo sobre los mismos
workflows por cambios de una línea. Lo que es rediseño (tema 39) no entra.

## Encargo para el constructor

**Para los 8 workflows. No tocar:** ningún otro nodo, ninguna conexión,
ninguna credencial, ningún `queryReplacement` (los parámetros `$1…$5` no
cambian: los valores nuevos van como texto fijo dentro del SQL o como
expresión en la columna). Tampoco el Cerebro del agente, `Cancelar turno
(renegociación)`, `Stock`, `Barrido de turnos sin confirmar` ni
`Sincronizar turno con Calendar`.
**Terminó cuando:** los cambios 1 a 11 están en el borrador de cada workflow
(13 nodos que escriben `turnos` + 2 de apoyo + 2 Telegram + 4 Chatwoot + 1
setting),
`n8n_validate_workflow` no da errores nuevos en ninguno, y la respuesta
incluye la lista de "Decisiones fuera del encargo" (o "Ninguna").

**Texto exacto de los valores:** `paciente`, `dentista`, `sistema`, en
minúscula y sin espacios. Nada frena una falta de ortografía (ver Alcance).

**Entrada común para los nodos de tabla** (decisión 4). En
`parameters.columns.schema` se agrega esta entrada al final de la lista:

```json
{"id": "modificado_por", "displayName": "modificado_por", "required": false, "defaultMatch": false, "display": true, "type": "string", "canBeUsedToMatch": true, "removed": false}
```

y en `parameters.columns.value` la clave `modificado_por` con el valor de
cada cambio. Como hay rutas con números, usar `updateNodeParameters` con
todos los parámetros del nodo, cambiando solo esto.

### Cambio 1 — `Agendar turno` (`mzjO31ZGj9opz0d4`)
1. `Insertar turno` (`postgres`, v2.6, insert): agregar la columna al esquema
   y `columns.value.modificado_por` = `paciente`.
2. `Reactiva turno existente` (`postgres`, v2.6, executeQuery). Query
   completa:
   ```sql
   UPDATE turnos SET estado = 'confirmado', modificado_por = 'paciente' WHERE id = $1 RETURNING id
   ```
3. `Marcar turno con error de sync` (`postgres`, v2.6, executeQuery). Query
   completa:
   ```sql
   UPDATE turnos SET estado = 'error', modificado_por = 'sistema' WHERE id = $1
   ```

### Cambio 2 — `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`)
Igual que el cambio 1, nodo por nodo, con `dentista` en lugar de `paciente`
en `Insertar turno` y en `Reactiva turno existente`. `Marcar turno con error
de sync` queda con `sistema`.

### Cambio 3 — `Reagendar turno` (`ffX2QZ5G98mx0J4U`)
1. `Actualizar turno` (`postgres`, v2.6, update, matching `id`): agregar la
   columna al esquema y `columns.value.modificado_por` = `paciente`.
2. `Revertir turno a horario anterior` (`postgres`, v2.6, executeQuery).
   Query completa:
   ```sql
   UPDATE turnos
   SET fecha = $1, hora_inicio = $2, hora_fin = $3, modificado_por = 'sistema'
   WHERE id = $4
   ```

### Cambio 4 — `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`)
Igual que el cambio 3, con `dentista` en `Actualizar turno`. `Revertir…` queda
con `sistema`.

### Cambio 5 — `Cancelar turno` (`PG4C3sSwatVgIMjx`)
1. `When Executed by Another Workflow` (`executeWorkflowTrigger`, v1.2):
   `workflowInputs.values` pasa a ser
   `[{"name":"turno_id","type":"number"},{"name":"cliente_id","type":"number"},{"name":"origen","type":"string"}]`
   (se agrega `origen` al final, las dos primeras quedan iguales).
2. `Update rows in a table` (`postgres`, v2.6, update): agregar la columna al
   esquema y `columns.value.modificado_por` =
   `={{ $('When Executed by Another Workflow').item.json.origen || 'paciente' }}`.

### Cambio 6 — `Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`)
`Update rows in a table` (`postgres`, v2.6, update): agregar la columna al
esquema y `columns.value.modificado_por` = `dentista`. El trigger no cambia.

### Cambio 7 — `Registrar cierre de día` (`fsXcGxrDrZO6IbQS`)
`Registrar cierre` (`postgres`, v2.7, executeQuery): en el `UPDATE turnos t`
del CTE `cerrados`, agregar una línea al `SET`, entre el `CASE … END,` del
estado y `updated_at = now()`. El tramo queda así (el resto de la query, sin
cambios):
```sql
  UPDATE turnos t
  SET estado = CASE
        WHEN t.id IN (SELECT x::bigint FROM jsonb_array_elements_text($2::jsonb) x)
        THEN 'ausente' ELSE 'atendido' END,
      modificado_por = CASE WHEN $4::boolean THEN 'dentista' ELSE 'sistema' END,
      updated_at = now()
```

### Cambio 8 — `Vencer renegociaciones` (`Lrwhqj6rgUkI7zDc`)
`Call 'Cancelar turno'` (`executeWorkflow`, v1.3): en
`workflowInputs.value` agregar `"origen": "sistema"`, y en
`workflowInputs.schema` agregar al final
`{"id":"origen","displayName":"origen","required":false,"defaultMatch":false,"display":true,"canBeUsedToMatch":true,"type":"string","removed":false}`.
`turno_id` y `cliente_id` quedan iguales.

### Cambio 9 — `Send a text message` (`telegram`, v1.2) en `Agendar turno` y en `Agendar turno (dentista)`
En los dos, el mismo cambio:
- `text` pasa a ser (solo cambia la referencia del id, de `Insertar turno` a
  `Preparar id para sync`, que recibe el id de los dos caminos):
  ```
  = Falló la sincronización con Calendar. Turno {{ $('Preparar id para sync').item.json.id }}, dentista {{ $('Agendar turno').item.json.dentista_id }}, {{ $('Agendar turno').item.json.fecha }} {{ $('Agendar turno').item.json.hora_inicio }}
  ```
- Settings: `onError`: `continueRegularOutput`.

### Cambio 10 — avisos del dentista (`httpRequest`, v4.5)
Settings `onError`: `continueRegularOutput` en estos 4 nodos, nada más:
- `Reagendar turno (dentista)` → `Buscar contacto en Chatwoot (reagendar dentista)`
- `Reagendar turno (dentista)` → `Buscar conversación vigente (reagendar dentista)`
- `Cancelar turno (dentista)` → `Buscar contacto en Chatwoot (cancelar dentista)`
- `Cancelar turno (dentista)` → `Buscar conversación vigente (cancelar dentista)`

### Cambio 11 — settings de `Vencer renegociaciones`
`settings.errorWorkflow` = `GauPCQRT2vpzfG9C` (`Notificación de error`). Los
demás settings (`executionOrder`, `binaryMode`, `availableInMCP`) quedan
iguales.

### Conexiones
Ninguna cambia.

## Próximos pasos

1. Codex revisa este plan (solo lectura) → incorporar lo que encuentre.
2. OK de Dueño → etapa 2: re-listar `updatedAt`, respaldo de los 8, Codex
   construye sobre el borrador.
3. Validar: `n8n_validate_workflow` ×8 + revisor Sonnet nodo por nodo,
   mirando sobre todo el texto exacto de cada valor.
4. Probar en borrador (casos T), mostrar los resultados juntos y publicar los
   8 con **un solo OK** (decisión de Dueño del 06/10). Después, la bandeja.
5. Monitorear, cerrar: tema 5 y 18 (1ª viñeta) ✅, tema 6 ✅ "ya estaba",
   temas 38 y 39 nuevos en hallazgos, casos A4/A7/A8 de `pruebas/casos.md` sin la
   nota de "bug conocido" y con el `origen` esperado, paso 4 de
   `historial-de-turnos.md` ✅.

## Verificación

**Cómo se mira el resultado de cada caso:**
```sql
SELECT turno_id, tipo, estado_nuevo, origen, created_at
FROM turnos_eventos WHERE turno_id = <id> ORDER BY created_at;
```
(con `db.py`, lectura). En cada evento nuevo, `origen` tiene que ser
exactamente el valor esperado, y `turnos.modificado_por` tiene que quedar
vacío.

**Datos de prueba:** cliente 35 (Juan Prueba Pérez) y dentista 36, los de
`pruebas/casos.md`, "Preparación". `<M>` = un día hábil próximo con lugar.

**Registro de ids:** cada turno que se crea o se siembra en estas pruebas se
anota en una lista en el plan (sección "Corrida", al probar). La limpieza
borra sus eventos por esa lista: `turnos_eventos` no tiene clave foránea a
`turnos` (a propósito, decisión 5 del plan de historial), así que los
eventos sobreviven al borrado del turno y después no hay forma simple de
saber cuáles eran de prueba.

### Casos en borrador (antes de publicar)

Por `ZZ Probar sub-workflow` (`nnW5koHzNnL3h356`), `execute_workflow`
`manual`, `{workflowId, inputs}`, salvo **T11**, que ejecuta el cron
directamente. `<trat>` = id de "Limpieza" en `tratamientos`.

| # | Workflow (borrador) | Entrada / preparación | Qué tiene que quedar | Tipo |
|---|---|---|---|---|
| T1 | Agendar turno | `{cliente_id: 35, dentista_id: 36, tratamiento_id: <trat>, fecha: "<M>", hora_inicio: "10:00"}` | Turno nuevo `confirmado` con `google_event_id`; evento `creado`, origen `paciente` | nuevo |
| T2 | Agendar turno | antes, con `db.py`: un turno `error` de cliente 35, dentista 36, `<M>` 11:00; después agendar ese horario con los mismos datos | Corre `Reactiva turno existente`; evento `cambio_estado` `error`→`confirmado`, origen `paciente`. El aviso de Telegram **no** corre (Calendar anduvo) | nuevo |
| T3 | Reagendar turno | `{cliente_id: 35, turno_id: <T1>, nueva_fecha: "<M>", nueva_hora_inicio: "12:00"}` | Evento `reprogramado`, origen `paciente` | nuevo |
| T4 | Cancelar turno | `{turno_id: <T1>, cliente_id: 35}`, **sin** `origen` | Evento `cambio_estado` →`cancelado`, origen `paciente` | nuevo |
| T5 | Cancelar turno | `{turno_id: <T2>, cliente_id: 35, origen: "sistema"}` | Ídem, origen `sistema` | nuevo |
| T6 | Agendar turno (dentista) | `{cliente_id: 35, dentista_id: 36, tratamiento_id: <trat>, fecha: "<M>", hora_inicio: "10:00"}` | Evento `creado`, origen `dentista` | nuevo |
| T6b | Agendar turno (dentista) | igual que T2, con un turno `error` sembrado a las 11:00 | `Reactiva turno existente`; evento `cambio_estado`, origen `dentista` | nuevo |
| T7 | Reagendar turno (dentista) | `{dentista_id: 36, turno_id: <T6>, nueva_fecha: "<M>", nueva_hora_inicio: "12:00"}` | Evento `reprogramado`, origen `dentista`; el aviso al paciente sale como siempre | nuevo |
| T8 | Cancelar turno (dentista) | `{turno_id: <T6>, dentista_id: 36}` y después `<T6b>` | Evento `cambio_estado`, origen `dentista` en los dos | nuevo |
| T9 | Registrar cierre de día | antes: turno `<S1>` de cliente 35 sembrado `confirmado`, hoy, `hora_fin` pasada. Entrada completa: `{dentista_id: 36, ausentes: [<S1>], ajustes: [], confirmado: true, turno_ids: [<S1>]}` (con `turno_ids` explícito, para que no cierre otro turno elegible del dentista) | Turno `ausente`, origen `dentista`; **sin movimientos de stock** (un ausente no consume) | nuevo |
| T10 | Registrar cierre de día | otro turno sembrado `<S2>` como en T9. `{dentista_id: 36, ausentes: [], ajustes: [], confirmado: false, turno_ids: [<S2>]}` | Turno `atendido`, origen `sistema`; consumo de la receta con `confirmado = false` y nota "Descuento sin confirmar (barrido)" | nuevo |
| T10b | Registrar cierre de día | repetir T10 tal cual | No hay evento nuevo ni movimiento nuevo (el turno ya no está `confirmado`) | nuevo |
| T11 | Vencer renegociaciones | antes: turno `<S3>` de cliente 35 + fila `pendiente` en `renegociaciones_activas` con `created_at` de hace 73 h y el `conversation_id` de prueba. **Correr antes la consulta completa de `Renegociaciones a vencer`** (toma las de más de 72 h **o** con el turno ya empezado) y confirmar que devuelve solo `<S3>`; si devuelve otra, frenar. Después, `execute_workflow` `manual` del cron (corre el borrador) | Renegociación `vencida`, turno `cancelado` con origen `sistema`, aviso al paciente de prueba | nuevo |

**Lo que no se prueba ejecutando:** `Marcar turno con error de sync`,
`Revertir turno a horario anterior` y el aviso de Telegram (cambio 9) solo
corren si falla Google Calendar. No se fuerza una falla de la credencial: se
verifican en el Validar, leyendo el texto, y en el cierre se anotan como
**no probados ejecutando**. Lo mismo para el `onError` de los 4 avisos del
dentista (cambio 10) y el `errorWorkflow` del cron (cambio 11).

### Casos por la bandeja (después de publicar, con `probar.py`)

En este orden, porque cada bloque deja preparado el siguiente:

| # | Rol | Mensaje(s) | Qué tiene que quedar | Tipo |
|---|---|---|---|---|
| A4, A5, A7, A8 | paciente | los de `pruebas/casos.md` | Lo de siempre + origen `paciente` en `creado`, `reprogramado` y `cambio_estado` | no romper |
| A9, A10, A11 | paciente | ídem | Lo de siempre. En A9/A10 (turno cancelado antes del "sí"), **ningún evento nuevo** del turno | no romper |
| B2 | dentista | ídem | Turno nuevo, origen `dentista` | no romper |
| B11 | dentista | ídem (puede necesitar un 2º "sí" por el tema 37, que es del modelo y no de esta tanda) | Evento `reprogramado`, origen `dentista` | no romper |
| B12 | dentista | **nuevo:** con el turno de B2/B11 confirmado, `cancelá el turno de Juan del <fecha>` → `sí` | Turno `cancelado`, origen `dentista`; evento de Calendar borrado; aviso al paciente en `mensajes_historial` | nuevo |
| B9, B10 | dentista | ídem, sembrando el turno de nuevo con `db.py` antes de cada uno | Dice que el turno ya no figura; **ningún evento nuevo** | no romper |
| D1 → D3 | dentista, paciente | antes, recrear el turno de B2 (B2 otra vez, `<M>` a las 11) y bloquear ese día | Turno `cancelado` por `Cancelar turno (renegociación)`, origen `paciente` | no romper |
| D1 → D5 | dentista, paciente | D1 otra vez con un turno nuevo; después D5 | Evento `reprogramado`, origen `paciente`; renegociación `resuelta` | no romper |
| D6 | según `pruebas/casos.md` | ídem | Lo de siempre; si lo rechaza, **ningún evento nuevo** | no romper |
| C9 | dentista | ídem | Turno `atendido`, origen `dentista`; consumo igual que siempre | no romper |

**Limpieza** (siempre, aunque algo falle):
1. `DELETE FROM turnos_eventos WHERE turno_id IN (<lista de ids de la corrida>)`.
2. La de `pruebas/casos.md`, "Limpieza": turnos de cliente 35 / dentista 36,
   bloqueos, renegociaciones (T11, D1 ×2), mensajes, y el stock de T10 y C9
   (movimientos borrados y `stock_actual` vuelto al valor de antes).
3. Confirmar que no quedó ninguna renegociación `pendiente`.

## Corrida en borrador (inicio 2026-10-08 01:53:34 UTC, `<M>` = 2026-10-13)

| # | Resultado | Turno · ejecución |
|---|---|---|
| T1 | ✅ `creado`, origen `paciente`, con evento de Calendar; `modificado_por` vuelve a vacío | 153 · ZZ 12013 |
| T2 | ❌ `Agendar turno` se cae en `¿existe turno error previo?` → Ronda 1 | 154 (sembrado `error`) · 12017 |
| T3 | ✅ `reprogramado`, `paciente` | 153 · 12018 |
| T4 | ✅ `cambio_estado` →`cancelado`, `paciente` (sin `origen`) | 153 · 12021 |
| T5 | ✅ `cancelado`, `sistema` (con `origen`). Turno nuevo, porque el de T2 no se creó | 155 · 12024/12027 |
| T6 | ✅ `creado`, `dentista` | 156 · 12030 |
| T6b | ⏸ mismo nodo que T2 → después de la Ronda 1 | — |
| T7 | ✅ `reprogramado`, `dentista`; aviso al paciente salió | 156 · 12034 |
| T8 | ✅ `cancelado`, `dentista`; aviso salió | 156 · 12038 |
| T9 | ✅ `ausente`, `dentista`, 0 movimientos | 157 · 12044 |
| T10 | ✅ `atendido`, `sistema`. 0 movimientos: el dentista 36 no tiene consultorio fuera del bloque C, así que no hay receta (el consumo se ve en C9) | 158 · 12047 |
| T10b | ✅ repetido: ni eventos ni movimientos nuevos | 158 · 12050 |
| T11 | ✅ pre-chequeo: solo la renegociación 33. Renegociación `vencida`, turno `cancelado` con `sistema`, aviso al paciente. **El cron sí corre con `execute_workflow` `manual`** (dato para `casos.md`, "Fuera de la corrida automática") | 159 · Vencer 12056 |

**Ids de la corrida** (para borrar sus eventos): 153, 154, 155, 156, 157,
158, 159. Renegociación 33.

**Visto en el camino (preexistente, fuera de la tanda):** el aviso de
`Vencer renegociaciones` al paciente muestra la fecha cruda ("del
2026-10-14 a las 10:00:00"), patrón 27 / mismo problema que el tema 29 →
tema 40.

## Ronda 1 — `Agendar turno` se cae si hay un turno `error` previo en ese horario

**Causa:** `¿existe turno error previo?` (If v2.3, validación de tipos
estricta) pregunta "`$json.id` no vacío" con el operador de tipo
**booleano**. Cuando `Buscar turno error existente` encuentra un turno, `id`
llega como texto (`"154"`) y el If tira `Wrong type: '154' is a string but
was expecting a boolean` (ejec. 12017). Sin turno previo llega `{}` y pasa,
por eso nunca se vio. **Preexistente**: el nodo no se tocó en esta tanda y
está igual en `Agendar turno (dentista)`. Es la familia del tema 33. Efecto
real: después de cualquier falla de Calendar, ese horario queda imposible de
agendar ("no se pudo" en cada intento) hasta que alguien borre el turno
`error`.

**Tamaño S** (un nodo por workflow, sin conexiones): construye Claude, valida
Codex.

**Encargo:** en `Agendar turno` (`mzjO31ZGj9opz0d4`) y en `Agendar turno
(dentista)` (`2LPXRyLlHfLdU4lH`), nodo `¿existe turno error previo?`
(`if`, v2.3), solo la condición 0:
- `leftValue` = `={{ $json.id ? String($json.id) : '' }}`
- `operator` = `{"type": "string", "operation": "notEmpty", "singleValue": true}`

El resto del nodo (combinador, opciones, validación estricta) y las
conexiones, igual.

**Pruebas a repetir:** T2 y T6b (con turno `error` previo → reactiva) y T1
(sin turno previo → inserta).

**Construido** por Claude el 08/10 02:03 UTC (`setNodeParameter` con JSON
Pointer, 2 operaciones por workflow; borradores updatedAt
2026-10-08T02:03:05.821Z y 02:03:06.401Z; respaldo después `<id>-2026-10-07-2304.json`).

**Repetidas:**
- ✅ T2: 154 `error`→`confirmado`, origen `paciente` (ZZ 12060).
- ✅ T6b: 160 `error`→`confirmado`, origen `dentista` (12063).
- ✅ T1: sin turno previo inserta el 161, origen `paciente` (12067).

Después, 154, 160 y 161 se cancelaron por `Cancelar turno` (borrador) para
borrar sus eventos de Calendar (12070, 12073, 12076). Ids de la corrida
suman 160 y 161.

## Corrida por la bandeja (publicado; inicio 2026-10-08 02:13:40 UTC)

| # | Resultado | Turno |
|---|---|---|
| A4 | ✅ agenda con el dentista real id 9, `creado` `paciente`, con evento; "Juan" | 162 |
| A5 | ✅ "martes 13 de octubre a las 10 con <dentista id 9>" | — |
| A7 | ✅ `reprogramado` `paciente`. Pidió confirmación dos veces (familia del tema 28, preexistente) | 162 |
| A8 | ✅ `cancelado` `paciente`; `Sincronizar turno con Calendar` en `success` (12115) | 162 |
| A9 | ✅ "Ese turno ya no figura como vigente…", sin evento nuevo del bot | 163 |
| A10 | ✅ igual, sin `reprogramado`. Antes respondió con la memoria del chat ("ya estaba cancelado") hasta que se le pidió mirar de nuevo: grounding, tema 3, preexistente | 163 |
| A11 | ✅ "no tenés ningún turno agendado. Si querés, te busco uno nuevo" | — |
| B2 | ✅ `creado` `dentista` | 164 |
| B11 | ✅ al **primer** "sí", `reprogramado` `dentista` (el tema 37 no apareció esta vez) | 164 |
| B12 | ✅ `cancelado` `dentista`, aviso al paciente, `Cancelar turno (dentista)` en `success` (12202) | 164 |
| B9, B10 | ✅ "ya no figura"; ningún evento del bot (los 4 del 165 son de `db.py`) | 165 |
| D1 → D3 | ✅ renegociación 34 `cancelada`, turno `cancelado` con origen `paciente` (vía `Cancelar turno (renegociación)`, valor por defecto) | 166 |
| D1 → D5 | ✅ `reprogramado` `paciente`, renegociación `resuelta`. El Asesor pidió dos veces confirmar el bloqueo (tema 28) | 167 |
| D6 | ✅ "justo se ocupó el de las 11", ofrece 10/12/13; turno y eventos sin cambios. Después el paciente canceló (renegociación 36) | 167 |
| C9 | ✅ `atendido` `dentista`, receta + anestesia 2; la repetición pregunta y con "no" no registra | 168 |

**Limpieza ✅:** stock devuelto por el bot a los valores de partida (6
ajustes); renegociaciones (4), movimientos (12), turnos 153-168 (16),
bloqueos (4) y sus 45 eventos borrados; dentista 36 sin consultorio. 0
renegociaciones pendientes, 0 turnos vivos.
