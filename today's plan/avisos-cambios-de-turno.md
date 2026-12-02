> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** 4. Probar (los 6 en borrador, 25/10). **Adelanto parcial hecho y publicado (21/10)**: Cambio 0, workflow nuevo `30sSU3xC2lEeiRWb` y T1-T3 de `Detectar turnos afectados` (detalle en `### Adelanto parcial`). Los 6 workflows: construidos, validados y probados por ZZ el 25/10 (`## Etapas 2-4 de los 6 workflows`), falta el OK para publicar.
> - [x] 1 Planificar (OK Dueño 2026-10-21)
> - [x] 2 Construir (Codex, 25/10, sin decisiones fuera del encargo) · [x] 3 Validar (vuelta 1, Sonnet: coincide) · [~] 4 Probar (inicio 22:56 UTC; ZZ ✅, publicados 25/10; falta lo de la prueba general) · [ ] 5 Monitorear
> - [x] 6 Corregir (ronda 1: fecha_anterior en UTC, 25/10) · [ ] 7 Cerrar y aprender
> **Workflows del encargo** (updatedAt al planificar, 21/10; Codex confirmó los 7):
> `Agendar turno` (`mzjO31ZGj9opz0d4`, 2026-10-20T23:01:19.238Z) ·
> `Reagendar turno` (`ffX2QZ5G98mx0J4U`, 2026-10-20T23:01:36.977Z) ·
> `Cancelar turno` (`PG4C3sSwatVgIMjx`, 2026-10-20T23:01:52.025Z) ·
> `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`, 2026-10-20T23:01:29.582Z) ·
> `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`, 2026-10-20T23:01:44.963Z) ·
> `Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`, 2026-10-20T23:02:01.640Z) ·
> `Detectar turnos afectados` (`QQNHlE4sFH5Lt74l`, 2026-10-16T20:54:58.610Z) ·
> nuevo `Avisar cambio al dentista` · base: columna nueva en `clientes`.
> **(25/10, 22:51 UTC) Etapa 2 arrancada:** temas 50/54 cerrados; `updatedAt`
> de los 6 re-listados, iguales a los de arriba; respaldos
> `respaldos-n8n/<id>-2026-10-25-1951.json`. Tanda abierta en los 6 (aviso a
> Dueño). Codex construye solo los 6 (el nuevo y T1-T3 ya están publicados).

# Avisos de cambios de turno: al dentista y los que fallan en silencio

## Contexto

Sale de la pasada de avisos del 21/10 (`ideas-de-reuniones.md`, `## Pasada
de avisos (#15)`), huecos 1, 2 y 3:

1. Cuando el **paciente** agenda, mueve o cancela por el bot, el dentista no
   recibe nada: solo cambia el evento en su Google Calendar, sin notificación.
2. Cuando termina una **renegociación** (el paciente eligió otro horario,
   canceló o no contestó y venció), el dentista tampoco se entera.
3. Los avisos al **paciente** cuando el dentista agenda, mueve o cancela
   (`… (dentista)`) fallan sin avisarle a nadie si el paciente no tiene
   contacto o conversación en Chatwoot. En `Detectar turnos afectados` es peor:
   sus dos nodos de Chatwoot no tienen manejo de error, así que un paciente sin
   contacto **corta el workflow entero** y los demás pacientes afectados por el
   mismo bloqueo tampoco reciben la renegociación.

## Alcance

- Entra: huecos 1, 2 y 3; un parámetro por dentista; el esquema base de las
  clínicas nuevas; la pregunta en `cuestionario-clinica.md`.
- No entra: plantillas de Meta (van con el integrador, `pase-a-produccion.md`;
  al centralizar el envío en `Avisar al paciente`, el cambio a plantilla queda
  en un solo nodo); cambios hechos a mano en Calendar o Chatwoot (hueco 5, con
  el panel web); la ventana de 24 h (hueco 4).

## Decisiones (con el porqué)

### 1. Cuándo se le avisa al dentista: solo si el turno es pronto (Dueño, 21/10)

Opción **b**: se le avisa si el turno (el nuevo o, al mover, también el
anterior) empieza dentro de las próximas **N horas**, con N = 24 de arranque.
Lo de más adelante lo ve en el calendario. Porqué: el aviso sirve cuando el
dentista puede hacer algo; con todos los cambios el bot se vuelve ruido y deja
de leer también las derivaciones; y en producción cada aviso es una plantilla
paga.

**Renegociación: siempre**, sin mirar las N horas. La arranca el dentista al
bloquear, espera el resultado y son pocos casos.

### 2. El parámetro va por dentista, en `clientes.aviso_cambios_horas`

`smallint NOT NULL DEFAULT 24`, `CHECK (aviso_cambios_horas >= 0)`.
- `0` = no avisar nada (ni renegociación): es la opción "que mire el
  calendario".
- `9999` = avisar siempre (cualquier turno futuro); el SQL lo trata aparte,
  no como 9999 horas.
Porqué por dentista y no por clínica: hay un Supabase por clínica (no existe
tabla de configuración de clínica) y `clientes` ya guarda lo de cada dentista
(`google_calendar_id`, `chatwoot_agent_id`). Un dentista puede querer algo
distinto que el otro. La clínica solo cambia el valor
(`feedback_clinica_elige_valores`).

### 3. Un sub-workflow nuevo, `Avisar cambio al dentista`, que decide y arma el texto

Los 3 flujos del paciente lo llaman con `turno_id` y qué pasó. Él lee el turno,
decide si toca avisar (decisión 1), arma el texto y lo manda por el
sub-workflow que ya existe, `Avisar al paciente` (`JZEfWBgoX5MWKhxJ`).
Porqué: la regla vive en un solo lugar; `Avisar al paciente` es genérico (recibe
`telefono`, `mensaje`, `origen`), ya avisa por Telegram si no hay contacto,
conversación o falla el envío, y guarda el aviso en el historial y en la
memoria de esa charla. Codex confirmó (21/10) que el Asesor usa `sessionKey =
conversationId` con la misma base, así que si el dentista contesta "ok,
gracias" en esa charla, el Asesor sabe de qué habla.

### 4. Cómo se sabe que el cambio viene de una renegociación

Primera idea (descartada por la revisión de Codex): mirar si hubo una fila de
`renegociaciones_activas` tocada en los últimos 10 minutos. Falla si el
paciente resuelve una renegociación y enseguida cancela por su cuenta: el
dentista recibiría "por el horario que bloqueaste…" y se saltearía el límite de
horas. Queda así, una señal por camino (leídos el 21/10):
- **reagendar en renegociación:** `Cerrar renegociación si corresponde`
  (`Reagendar turno`) pasa a devolver `RETURNING id`; si devolvió una fila,
  esta llamada cerró la renegociación → `es_renegociacion = true`;
- **cancelar en renegociación:** `Cancelar turno` corre antes de
  `Cerrar renegociación (cancelada)`, así que la fila sigue `pendiente` → el
  SQL lo ve (solo `estado = 'pendiente'`, sin ventana de tiempo);
- **vencida:** `Vencer` llama a `Cancelar turno` con `origen = 'sistema'` →
  `es_renegociacion = true`.
No se tocan `Renegociación de turno`, `Cancelar turno (renegociación)` ni
`Vencer renegociaciones`.

### 5. Llamada sin esperar (`waitForSubWorkflow: false`)

Porqué: el aviso al dentista no tiene que demorar la respuesta al paciente ni
romperla si falla (patrón "error no capturado tira la respuesta"). El
`Responder…` sigue siendo el último nodo de cada flujo (memoria "ramas
paralelas por posición"): la llamada va en serie, antes del `Responder…`, y
los tres `Responder…` son `Set` con valores fijos (leídos el 21/10), así que no
dependen de lo que devuelva la llamada. Solo se llama en la rama de éxito: si
Calendar falla al agendar o reagendar, el cambio se revierte y no hay aviso.

### 6. Hueco 3: los flujos del dentista pasan a usar `Avisar al paciente`

Se reemplaza la cadena propia (buscar contacto → buscar conversación → armar →
mandar → guardar) por armar el texto → `Avisar al paciente`. Porqué: el arreglo
del silencio ya está hecho ahí (Telegram en los 3 casos de falla), se guarda
también en la memoria del Cerebro (hoy solo en `mensajes_historial`, así que si
el paciente contesta, el Cerebro no sabe del aviso) y el envío queda en un solo
nodo para las plantillas.

`Detectar turnos afectados` no puede usar `Avisar al paciente`: la apertura la
escribe el agente de renegociación y necesita la conversación. Ahí se agrega
manejo de error en los dos nodos de Chatwoot, un `If` "¿Tiene conversación?"
y, si no hay, un Telegram para avisar a mano. El loop sigue con los demás. La
renegociación queda abierta: si nadie hace nada, `Vencer` la cierra a las 72 h
y avisa otra vez por Telegram (`Avisar gap por telegram`), como hoy.

### 7. Nombre del paciente vacío

`clientes.nombre` admite nulos. El texto usa "Un paciente" si viene vacío
(mejor un aviso sin nombre que "null sacó turno").

## Encargo para el constructor

**Reglas de copia:** cada expresión de este encargo va **en una sola línea**
tal como está entre comillas invertidas (patrones 10 y 32: nombres de nodo
partidos). `<CHATWOOT_HOST>` y el chat de Telegram no aparecen: se copian de
nodos existentes (abajo).

**Credenciales a reusar:** Postgres `Postgres account` (`BxgCJtUlvqAcshZQ`);
Telegram `Aviso de errores` (`MPve2V985WcfShFv`) con el mismo `chatId` que el
nodo `Avisar fallo de borrado en Calendar` de `Cancelar turno`; Chatwoot, las
mismas que ya tiene cada nodo.

**No tocar:** nada fuera de los nodos y conexiones nombrados. Ni el Cerebro, ni
el Asesor, ni `Renegociación de turno`, ni `Cancelar turno (renegociación)`, ni
`Vencer renegociaciones`, ni `Avisar al paciente`.

**Terminó cuando:** los 7 workflows y el nuevo quedan en borrador con todos
los cambios, la lista de "Decisiones fuera del encargo" está entregada y cada
`If`/`Set`/`Code` nuevo pasó `validate_node_config` de `n8n-nativo`. El
`n8n_validate_workflow` de cada workflow lo corre Claude en la etapa 3 (Codex no
tiene `n8n-mcp`). Nadie publica.

### Cambio 0 — base (no lo hace Codex)

Con OK explícito de Dueño, Claude la corre con `apply_migration` del conector
de Supabase de claude.ai (memoria `project_migraciones_con_permiso`); si el
modo de permisos lo frena, se le pasa el SQL a Dueño para el SQL Editor.
`db.py` no sirve (no cambia estructura).

```sql
ALTER TABLE clientes
  ADD COLUMN aviso_cambios_horas smallint NOT NULL DEFAULT 24
  CHECK (aviso_cambios_horas >= 0);
COMMENT ON COLUMN clientes.aviso_cambios_horas IS
  'Solo dentistas. Avisar cambios hechos por pacientes si el turno empieza dentro de estas horas. 0 = nunca (ni renegociación). 9999 = siempre.';
```
Y la misma columna en `config/esquema-base.sql`.

### Workflow nuevo — `Avisar cambio al dentista`

Settings: `executionOrder: v1`, `errorWorkflow: GauPCQRT2vpzfG9C`. Grupo
`4-Compartidas`.

**N1 `When Executed by Another Workflow`** (`executeWorkflowTrigger`, v1.1),
`inputSource: workflowInputs`. Inputs: `turno_id` (`number`), y como `string`:
`accion` (`agendo` | `movio` | `cancelo`), `fecha_anterior` (`YYYY-MM-DD` o
vacío), `hora_anterior` (`HH:MM[:SS]` o vacío), `es_renegociacion` (`true` o
`false`), `origen`.

**N2 `Decidir aviso`** (`postgres`, v2.6, executeQuery, credencial `Postgres
account`). `alwaysOutputData: true`, `retryOnFail: true`, `maxTries: 3`,
`waitBetweenTries: 3000`. `queryReplacement`:
`={{ [$json.turno_id, $json.fecha_anterior || '', $json.hora_anterior || '', $json.es_renegociacion === true || $json.es_renegociacion === 'true' ? 'true' : 'false'] }}`

```sql
WITH ahora AS (
  SELECT (now() AT TIME ZONE 'America/Argentina/Buenos_Aires') AS ts
), t AS (
  SELECT t.id, to_char(t.fecha, 'YYYY-MM-DD') AS fecha,
         to_char(t.hora_inicio, 'HH24:MI') AS hora,
         (t.fecha + t.hora_inicio) AS inicio,
         p.nombre AS paciente, d.numero AS telefono_dentista,
         d.aviso_cambios_horas AS horas, tr.nombre AS tratamiento
  FROM turnos t
  JOIN clientes p ON p.id = t.cliente_id
  JOIN clientes d ON d.id = t.dentista_id
  LEFT JOIN tratamientos tr ON tr.id = t.tratamiento_id
  WHERE t.id = $1
), anterior AS (
  SELECT NULLIF($2, '')::date + NULLIF($3, '')::time AS inicio
), reneg AS (
  SELECT ($4 = 'true') OR EXISTS (
    SELECT 1 FROM renegociaciones_activas
    WHERE turno_id = $1 AND estado = 'pendiente'
  ) AS es
)
SELECT t.*, reneg.es AS es_renegociacion,
  ( t.horas > 0 AND (
      reneg.es
      OR (t.horas >= 9999 AND (t.inicio >= a.ts OR an.inicio >= a.ts))
      OR t.inicio BETWEEN a.ts AND a.ts + make_interval(hours => t.horas)
      OR an.inicio BETWEEN a.ts AND a.ts + make_interval(hours => t.horas)
  ) ) IS TRUE AS avisar
FROM t CROSS JOIN ahora a CROSS JOIN anterior an CROSS JOIN reneg;
```
(Con `an.inicio` en `NULL`, sus comparaciones dan `NULL` y el `OR` las ignora;
el `IS TRUE` final convierte un `NULL` en `false`.)

**N3 `¿Avisar?`** (`if`, v2.2): boolean `={{ $json.avisar === true }}` is
true. Salida 0 → N4; salida 1 → N6. Si N2 no devolvió filas (turno
inexistente), `avisar` es `undefined` → salida 1.

**N4 `Armar aviso`** (`code`, JS, "Run Once for Each Item"):

```js
const t = $json;
const e = $('When Executed by Another Workflow').item.json;
const zona = 'America/Argentina/Buenos_Aires';
const dia = (f) => {
  const hoy = $now.setZone(zona).toISODate();
  const man = $now.setZone(zona).plus({ days: 1 }).toISODate();
  if (f === hoy) return 'hoy';
  if (f === man) return 'mañana';
  const d = new Date(f + 'T12:00:00Z');
  return 'el ' + d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', '');
};
const hora = (h) => String(h || '').slice(0, 5);
const paciente = t.paciente ? t.paciente : 'Un paciente';
const nuevo = `${dia(t.fecha)} a las ${t.hora}`;
const viejo = e.fecha_anterior ? `${dia(e.fecha_anterior)} a las ${hora(e.hora_anterior)}` : '';
const trat = t.tratamiento ? ` (${t.tratamiento})` : '';
const reneg = t.es_renegociacion === true;
let mensaje;
if (e.accion === 'agendo') {
  mensaje = `${paciente} sacó turno con vos ${nuevo}${trat}.`;
} else if (e.accion === 'movio') {
  mensaje = reneg
    ? `Por el horario que bloqueaste: ${paciente} pasó su turno a ${nuevo}.`
    : `${paciente} movió su turno: era ${viejo}, ahora es ${nuevo}.`;
} else if (e.origen === 'sistema') {
  mensaje = `${paciente} no contestó por el horario que bloqueaste y su turno de ${nuevo} quedó cancelado.`;
} else {
  mensaje = reneg
    ? `Por el horario que bloqueaste: ${paciente} prefirió cancelar su turno de ${nuevo}.`
    : `${paciente} canceló su turno de ${nuevo}${trat}.`;
}
return { json: { telefono: t.telefono_dentista, mensaje, origen: 'aviso_dentista_' + e.accion } };
```

**N5 `Call 'Avisar al paciente'`** (`executeWorkflow`, v1.3), `workflowId`
`JZEfWBgoX5MWKhxJ`, `mappingMode: defineBelow`: `telefono` =
`={{ $json.telefono }}`, `mensaje` = `={{ $json.mensaje }}`, `origen` =
`={{ $json.origen }}`; `waitForSubWorkflow: true`. Terminal.

**N6 `Sin aviso`** (`set`, v3.4): `avisado` = `false` (boolean). Terminal.

Conexiones:
- `When Executed by Another Workflow` salida 0 → `Decidir aviso` entrada 0
- `Decidir aviso` salida 0 → `¿Avisar?` entrada 0
- `¿Avisar?` salida 0 → `Armar aviso` entrada 0
- `¿Avisar?` salida 1 → `Sin aviso` entrada 0
- `Armar aviso` salida 0 → `Call 'Avisar al paciente'` entrada 0

### `Agendar turno` (`mzjO31ZGj9opz0d4`)

**Cambio A1 — agregar `Call 'Avisar cambio al dentista'`** (`executeWorkflow`,
v1.3). `workflowId` = el id del workflow nuevo, `mappingMode: defineBelow`,
`waitForSubWorkflow: false`, `onError: continueRegularOutput`. Inputs:
- `turno_id`: `={{ $('Preparar id para sync').item.json.id }}`
- `accion`: `agendo`
- `fecha_anterior`: vacío · `hora_anterior`: vacío
- `es_renegociacion`: `false`
- `origen`: `paciente`

Conexiones:
- **sacar**: `¿Sync exitosa?` salida 0 → `Responder éxito`
- `¿Sync exitosa?` salida 0 → `Call 'Avisar cambio al dentista'` entrada 0
- `Call 'Avisar cambio al dentista'` salida 0 → `Responder éxito` entrada 0

### `Reagendar turno` (`ffX2QZ5G98mx0J4U`)

**Cambio R0 — modificar `Cerrar renegociación si corresponde`:** el `query`
pasa a terminar en `RETURNING id`:
```sql
UPDATE renegociaciones_activas
SET estado = 'resuelta', updated_at = now()
WHERE turno_id = $1 AND estado = 'pendiente'
RETURNING id
```
y `alwaysOutputData: true`. Porqué lo segundo: sin filas, un `UPDATE … RETURNING`
deja 0 ítems y la cadena se cortaría antes de `Responder éxito` (patrón
"sub-workflow sin respuesta"). Con `alwaysOutputData` sale un ítem vacío `{}`.

**Cambio R1 — agregar `Call 'Avisar cambio al dentista'`** (como A1). Inputs:
- `turno_id`: `={{ $('Reagendar turno').item.json.turno_id }}`
- `accion`: `movio`
- `fecha_anterior`: `={{ (f => typeof f === 'string' ? f.slice(0, 10) : DateTime.fromJSDate(new Date(f)).setZone('America/Argentina/Buenos_Aires').toISODate())($('Traer turno').item.json.fecha) }}`
- `hora_anterior`: `={{ String($('Traer turno').item.json.hora_inicio).slice(0, 5) }}`
- `es_renegociacion`: `={{ $('Cerrar renegociación si corresponde').all().some(i => i.json.id) ? 'true' : 'false' }}`
- `origen`: `paciente`

(Verificar en una ejecución real qué tipo trae `fecha` de `Traer turno`; los
avisos actuales de `… (dentista)` usan la misma conversión con `slice(0, 10)` y
salen con la fecha correcta.)

Conexiones:
- **sacar**: `Cerrar renegociación si corresponde` salida 0 → `Responder éxito`
- `Cerrar renegociación si corresponde` salida 0 → `Call 'Avisar cambio al dentista'` entrada 0
- `Call 'Avisar cambio al dentista'` salida 0 → `Responder éxito` entrada 0

### `Cancelar turno` (`PG4C3sSwatVgIMjx`)

**Cambio C1 — agregar `Call 'Avisar cambio al dentista'`** (como A1). Inputs:
- `turno_id`: `={{ $('When Executed by Another Workflow').item.json.turno_id }}`
- `accion`: `cancelo`
- `fecha_anterior`: vacío · `hora_anterior`: vacío
- `es_renegociacion`: `={{ $('When Executed by Another Workflow').item.json.origen === 'sistema' ? 'true' : 'false' }}`
- `origen`: `={{ $('When Executed by Another Workflow').item.json.origen || 'paciente' }}`

Conexiones:
- **sacar**: `¿Sync exitosa?` salida 0 → `Responder cancelación confirmada`
- **sacar**: `Avisar fallo de borrado en Calendar` salida 0 → `Responder cancelación confirmada`
- `¿Sync exitosa?` salida 0 → `Call 'Avisar cambio al dentista'` entrada 0
- `Avisar fallo de borrado en Calendar` salida 0 → `Call 'Avisar cambio al dentista'` entrada 0
- `Call 'Avisar cambio al dentista'` salida 0 → `Responder cancelación confirmada` entrada 0

(Al cancelar, el turno ya está cancelado en la base aunque falle Calendar; por
eso se avisa en las dos ramas.)

### `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`)

**Cambio D1 — borrar** `Buscar contacto en Chatwoot (agendar dentista)`,
`Buscar conversación vigente (agendar dentista)`, `Avisar al paciente (agendar
dentista)` y `Guardar aviso en historial (agendar dentista)`.

**Cambio D2 — modificar `Preparar mensaje de agendado`:** quitar la asignación
`conversationId`; renombrar `mensajeAgendado` → `mensaje` (mismo valor);
agregar `telefono` = `={{ $('Traer datos de contacto').item.json.telefono_paciente }}`
(string) y `origen` = `aviso_paciente_agendo_dentista` (string);
`includeOtherFields: false`.

**Cambio D3 — agregar `Call 'Avisar al paciente'`** (`executeWorkflow`, v1.3,
`JZEfWBgoX5MWKhxJ`, `mappingMode: defineBelow`): `telefono` = `={{ $json.telefono }}`,
`mensaje` = `={{ $json.mensaje }}`, `origen` = `={{ $json.origen }}`;
`waitForSubWorkflow: true`, `onError: continueRegularOutput`.

Conexiones (las 6 de la cadena vieja salen todas):
- **sacar**: `Traer datos de contacto` → `Buscar contacto en Chatwoot (agendar dentista)`
- **sacar**: `Buscar contacto en Chatwoot (agendar dentista)` → `Buscar conversación vigente (agendar dentista)`
- **sacar**: `Buscar conversación vigente (agendar dentista)` → `Preparar mensaje de agendado`
- **sacar**: `Preparar mensaje de agendado` → `Avisar al paciente (agendar dentista)`
- **sacar**: `Avisar al paciente (agendar dentista)` → `Guardar aviso en historial (agendar dentista)`
- **sacar**: `Guardar aviso en historial (agendar dentista)` → `Responder éxito`
- `Traer datos de contacto` salida 0 → `Preparar mensaje de agendado` entrada 0
- `Preparar mensaje de agendado` salida 0 → `Call 'Avisar al paciente'` entrada 0
- `Call 'Avisar al paciente'` salida 0 → `Responder éxito` entrada 0

### `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`)

**Cambio E1 — borrar** `Buscar contacto en Chatwoot (reagendar dentista)`,
`Buscar conversación vigente (reagendar dentista)`, `Avisar al paciente
(reagendar dentista)` y `Guardar aviso en historial (reagendar dentista)`.

**Cambio E2 — modificar `Preparar mensaje de reagendado`:** quitar
`conversationId`; `mensajeReagendado` → `mensaje` (mismo valor); agregar
`telefono` = `={{ $('Traer turno').item.json.telefono_paciente }}` y `origen` =
`aviso_paciente_movio_dentista`; `includeOtherFields: false`. Si `Traer turno`
de este workflow no trae `telefono_paciente` (hoy el contacto se busca con él,
así que debería), sumarlo a su `SELECT` igual que en `Cancelar turno
(dentista)` y anotarlo como decisión fuera del encargo.

**Cambio E3 — agregar `Call 'Avisar al paciente'`** (igual que D3).

Conexiones:
- **sacar**: `Cerrar renegociación si corresponde` → `Buscar contacto en Chatwoot (reagendar dentista)`
- **sacar**: `Buscar contacto en Chatwoot (reagendar dentista)` → `Buscar conversación vigente (reagendar dentista)`
- **sacar**: `Buscar conversación vigente (reagendar dentista)` → `Preparar mensaje de reagendado`
- **sacar**: `Preparar mensaje de reagendado` → `Avisar al paciente (reagendar dentista)`
- **sacar**: `Avisar al paciente (reagendar dentista)` → `Guardar aviso en historial (reagendar dentista)`
- **sacar**: `Guardar aviso en historial (reagendar dentista)` → `Responder éxito`
- `Cerrar renegociación si corresponde` salida 0 → `Preparar mensaje de reagendado` entrada 0
- `Preparar mensaje de reagendado` salida 0 → `Call 'Avisar al paciente'` entrada 0
- `Call 'Avisar al paciente'` salida 0 → `Responder éxito` entrada 0

(`Cerrar renegociación si corresponde` de este workflow: verificar que tenga
`alwaysOutputData: true`; hoy la cadena llega al `Responder` en las pruebas de
los temas 50/54, así que no se cambia salvo que la ejecución muestre lo
contrario.)

### `Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`)

**Cambio F1 — borrar** `Buscar contacto en Chatwoot (cancelar dentista)`,
`Buscar conversación vigente (cancelar dentista)`, `Avisar al paciente
(cancelar dentista)` y `Guardar aviso en historial (cancelar dentista)`.

**Cambio F2 — modificar `Preparar mensaje de cancelación`:** quitar
`conversationId`; `mensajeCancelacion` → `mensaje` (mismo valor); agregar
`telefono` = `={{ $('Traer turno').item.json.telefono_paciente }}` y `origen` =
`aviso_paciente_cancelo_dentista`; `includeOtherFields: false`.

**Cambio F3 — agregar `Call 'Avisar al paciente'`** (igual que D3).

Conexiones:
- **sacar**: `¿Sync exitosa?` salida 0 → `Buscar contacto en Chatwoot (cancelar dentista)`
- **sacar**: `Send a text message` salida 0 → `Buscar contacto en Chatwoot (cancelar dentista)`
- **sacar**: `Buscar contacto en Chatwoot (cancelar dentista)` → `Buscar conversación vigente (cancelar dentista)`
- **sacar**: `Buscar conversación vigente (cancelar dentista)` → `Preparar mensaje de cancelación`
- **sacar**: `Preparar mensaje de cancelación` → `Avisar al paciente (cancelar dentista)`
- **sacar**: `Avisar al paciente (cancelar dentista)` → `Guardar aviso en historial (cancelar dentista)`
- **sacar**: `Guardar aviso en historial (cancelar dentista)` → `Responder cancelación confirmada`
- `¿Sync exitosa?` salida 0 → `Preparar mensaje de cancelación` entrada 0
- `Send a text message` salida 0 → `Preparar mensaje de cancelación` entrada 0
- `Preparar mensaje de cancelación` salida 0 → `Call 'Avisar al paciente'` entrada 0
- `Call 'Avisar al paciente'` salida 0 → `Responder cancelación confirmada` entrada 0

### `Detectar turnos afectados` (`QQNHlE4sFH5Lt74l`)

**Cambio T1 — `Buscar contacto en Chatwoot` y `Buscar conversación vigente`:**
`onError: continueRegularOutput` (hoy no tienen: un 404 corta el loop).

**Cambio T2 — agregar `¿Tiene conversación?`** (`if`, v2.2): boolean
`={{ Array.isArray($json.payload) && $json.payload.length > 0 }}` is true.

**Cambio T3 — agregar `Avisar sin conversación por Telegram`** (`telegram`,
v1.2, credencial `Aviso de errores`, `chatId` copiado de `Avisar fallo de
borrado en Calendar` de `Cancelar turno`), `onError: continueRegularOutput`,
`text`:
`={{ "No pude escribirle a " + ($('Turnos afectados').item.json.nombre_paciente || "un paciente") + " (" + $('Turnos afectados').item.json.telefono + ") por el horario bloqueado: turno " + $('Turnos afectados').item.json.turno_id + ", el " + (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('When Executed by Another Workflow').item.json.fecha) + " a las " + String($('Turnos afectados').item.json.hora_inicio).slice(0, 5) + ". No tiene charla en Chatwoot: avisale a mano. La renegociación queda abierta y en 72 h el sistema cancela el turno solo." }}`

(La fecha sale del trigger, no de `Turnos afectados`, que no la trae; misma
conversión que el `content` de `Call 'Renegociación de turno'`, ya probada.)

Conexiones:
- **sacar**: `Buscar conversación vigente` salida 0 → `Guardar conversation_id en renegociación`
- `Buscar conversación vigente` salida 0 → `¿Tiene conversación?` entrada 0
- `¿Tiene conversación?` salida 0 → `Guardar conversation_id en renegociación` entrada 0
- `¿Tiene conversación?` salida 1 → `Avisar sin conversación por Telegram` entrada 0
- `Avisar sin conversación por Telegram` salida 0 → `Loop Over Items` entrada 0

## Próximos pasos

1. ✅ (21/10) Revisión del plan por Codex: 16 hallazgos, todos incorporados
   (detalle en `avisos-cambios-de-turno-proceso.md`).
2. ✅ OK de Dueño (21/10).
3. Esperar el cierre de los temas 50 y 54.
3b. Propuesto a Dueño (21/10, sin respuesta todavía): adelantar, con OK a la
   migración, lo que no toca esos 6 workflows ni usa OpenAI: el Cambio 0, el
   workflow nuevo `Avisar cambio al dentista` (construido y probado suelto con
   S1-S14 por ZZ) y los cambios T1-T3 de `Detectar turnos afectados`. Lo de
   los 6 workflows se enchufa después de 50/54.
4. Cambio 0 (migración) con OK de Dueño; después etapas 2 a 7 según la skill
   `ciclo`. Orden de publicación: `Avisar cambio al dentista` primero (nadie lo
   llama todavía; tiene que estar publicado para que lo llamen los borradores,
   memoria `project_borrador_llama_subworkflow_publicado`), después los 7, todo
   con OK.
### Adelanto parcial (21/10): construido y validado

- **Construyó Codex** (`gpt-6.1-sol`, `medium`): workflow nuevo `Avisar
  cambio al dentista` = **`30sSU3xC2lEeiRWb`** (borrador, sin publicar) y
  T1-T3 en `Detectar turnos afectados`. `validate_workflow` de n8n-nativo: 0
  errores en los dos.
- **Decisiones fuera del encargo:** quedó en la raíz, no en `4-Compartidas`
  (`search_folders` no estaba en su sesión). Moverlo a mano en la UI o al
  documentar.
- **Validar (vuelta 1, revisor Sonnet):** una diferencia.

  | # | Diferencia | Gravedad | Origen | Arreglo |
  |---|---|---|---|---|
  | 1 | `Avisar sin conversación por Telegram` sin `onError: continueRegularOutput` (patrón 4: si Telegram falla, se corta el loop) | grave | error de lectura | Claude, `setNodeSettings` (21/10) |

  Todo lo demás coincide. `n8n_validate_workflow`: el nuevo, 0 errores;
  `Detectar`, 1 falso positivo (`typeVersion 2.7` en `Guardar
  conversation_id en renegociación`, ya estaba así en el respaldo).
- **Cambio 0 aplicado** (21/10, `apply_migration` con OK de Dueño): la
  columna existe, todos en 24.
- **Probar por ZZ (inicio 23:49 UTC, 21/10), todo ✅:** S1 ("Juan sacó turno
  con vos mañana a las 19:30 (Limpiezas).", enviado, conv. 340), S2 sin
  aviso, S3 ("hoy a las 22:00" / "mañana a las 00:30"), S4, S5, S6, S7, S8,
  S9 sin aviso, S10 (0 h: ni el cercano ni la renegociación), S11 (9999,
  turno a 400 días), S12 (aviso solo al de 24), S13 ("Un paciente…"), S14
  sin error. Ejecuciones 18069-18128 del nuevo, todas `success`.
  - **Arreglo en la prueba (Claude, S de 1 parámetro):** el texto decía "a el
    lunes" / "de el lunes" (venía así del encargo). `Armar aviso` contrae a
    "al"/"del" al final; S6-S8 repetidos ✅.
  - **Detectar, caso "sin charla"** (paciente de prueba 45 con número falso,
    turno 306): 404 de Chatwoot → `¿Tiene conversación?` falso → Telegram
    "No pude escribirle a … avisale a mano…" → el workflow termina en
    `success` (ejec. 18135). Antes se cortaba. El caso 10 (el loop sigue con
    un segundo paciente con charla) llama al agente de renegociación:
    queda para cuando haya crédito.
  - El primer intento falló por un error mío de preparación (cargué
    renegociaciones con `id` a mano y la secuencia chocó, ejec. 18133); no es
    del workflow.
  - **Menores, anotados, sin arreglar:** con `9999` un turno del año que
    viene sale sin año ("el jueves 25 de noviembre"); el Telegram nuevo lleva
    el pie "This message was sent automatically with n8n" (como los otros
    Telegram del sistema).
  - Limpieza hecha: turnos 294-306, renegociaciones 68/69, paciente 45,
    límites de vuelta a 24, nombre del 35 de vuelta. Quedan los 13 avisos en
    `mensajes_historial` y la memoria de la charla 340 del 36.
- **Publicados con OK de Dueño (21/10, ~23:55 UTC):** `Avisar cambio al
  dentista` (versión `2a2af934…`) y `Detectar turnos afectados` (`4b6bb141…`;
  para volver atrás, el respaldo `QQNHlE4sFH5Lt74l-2026-10-21-2034.json`).
- **Sigue:** esperar el cierre de 50/54 para enchufar los 6 (re-listar
  `updatedAt`, respaldo, Codex con el resto del encargo). Con crédito: caso 10
  (dos pacientes, uno sin charla). La documentación de los dos ya publicados
  va con la etapa 7 de todo el plan.

5. En la etapa 7, además de lo de siempre: pregunta por dentista en
   `cuestionario-clinica.md` ("¿Querés que el bot te avise cuando un paciente
   cambia un turno? Siempre / solo si es en las próximas X horas / nunca") con
   su cruce a `aviso_cambios_horas`, y la columna en `manual-instalacion.md` si
   lista los datos por dentista.

## Verificación

**Preparación:**
- `aviso_cambios_horas` del 36 en 24. Turnos del 35 con el 36.
- Para ver el aviso al dentista: el 36 tiene contacto y conversación en la
  bandeja de pruebas (`probar.py`), así que el aviso cae ahí; se lee en
  Chatwoot y en `mensajes_historial`/`n8n_chat_histories` de esa
  conversación. La 9 y la 10 tienen números falsos pero **pueden tener
  contacto**: para un caso "sin conversación" hay que crear un dentista o
  paciente de prueba con `db.py` y confirmar en Chatwoot que no tiene contacto
  antes de probar.
- Horarios deterministas: para los casos del límite se crean turnos con
  `db.py` a horas calculadas desde "ahora" en Argentina, y se prueba el
  sub-workflow suelto por `ZZ Probar sub-workflow` (no depende de la hora
  del día ni de OpenAI).

**Sub-workflow suelto (por ZZ, antes de enchufarlo):**

| # | Entrada | Esperado | Tipo |
|---|---|---|---|
| S1 | `agendo`, turno a ahora + 23 h | `avisar = true`; texto "… sacó turno con vos …" | nuevo |
| S2 | `agendo`, turno a ahora + 25 h | `Sin aviso` | nuevo |
| S3 | `agendo`, un turno más tarde hoy y otro mañana a las 00:30 (fechas de Argentina, no de UTC ni de Nueva York) | el primero dice "hoy", el segundo "mañana" | nuevo |
| S4 | `movio`, nuevo a + 5 días, anterior a + 2 h | aviso "era hoy …, ahora es el …" | nuevo |
| S5 | `movio`, nuevo a + 2 h, anterior a + 5 días | aviso | nuevo |
| S6 | `movio`, `es_renegociacion = true`, nuevo a + 5 días | aviso "Por el horario que bloqueaste…" | nuevo |
| S7 | `cancelo`, turno con renegociación `pendiente`, a + 5 días | aviso "… prefirió cancelar …" | nuevo |
| S8 | `cancelo`, `origen = sistema`, `es_renegociacion = true` | aviso "… no contestó …" | nuevo |
| S9 | `cancelo`, renegociación `resuelta` hace 2 min (sin `pendiente`), turno a + 5 días | `Sin aviso` (no se confunde) | nuevo (hallazgo 2) |
| S10 | dentista con `aviso_cambios_horas = 0`, casos S1 y S6 | `Sin aviso` en los dos | nuevo |
| S11 | dentista con `9999`, turno a + 400 días | aviso | nuevo (hallazgo 1) |
| S12 | dos dentistas, uno en 24 y otro en 2; turno a + 5 h con cada uno | aviso solo al de 24 | nuevo |
| S13 | paciente con `nombre` NULL | "Un paciente …" | nuevo (hallazgo 8) |
| S14 | `turno_id` inexistente | `Sin aviso`, sin error | nuevo |

**Enchufado (por la bandeja, con crédito de OpenAI):**

| # | Rol | Qué se hace | Esperado | Tipo |
|---|---|---|---|---|
| 1 | paciente 35 | agenda con el 36 para dentro de pocas horas | Aviso en la charla del 36; el paciente recibe su confirmación sin demora | nuevo |
| 2 | paciente | agenda para dentro de 5 días | Ningún aviso | nuevo |
| 3 | paciente | mueve y cancela un turno cercano | Avisos "movió" y "canceló" | nuevo |
| 4 | dentista 36 | después del aviso del caso 1, escribe "ok, gracias" | El Asesor contesta con contexto (sabe del aviso) y no lo trata como pedido de stock | nuevo (hallazgo 14) |
| 5 | dentista 36 | bloquea sobre un turno del 35; el 35 elige un día lejano | Aviso "Por el horario que bloqueaste…" | nuevo |
| 6 | dentista 36 | bloquea; el 35 cancela | "… prefirió cancelar …" | nuevo |
| 7 | sistema | renegociación vencida (`created_at` viejo con `db.py`, `Vencer` por ZZ) | "… no contestó … quedó cancelado" | nuevo |
| 8 | dentista | agenda, mueve y cancela a un paciente con charla | El paciente recibe el mismo texto de hoy; queda en historial **y en memoria**; si el paciente contesta, el Cerebro sabe del aviso | no romper + nuevo |
| 9 | dentista | agenda, mueve y cancela a un paciente **sin contacto** | Telegram "sin conversación" en los 3; el dentista recibe su confirmación igual | nuevo (hallazgo 13) |
| 10 | dentista | bloquea sobre dos turnos: uno de un paciente sin charla y otro con charla | Telegram por el primero; el segundo recibe la renegociación (el loop sigue) | nuevo |
| 11 | paciente | agenda o reagenda con Calendar fallando (credencial rota o `google_calendar_id` inválido en un dentista de prueba) | Se revierte o marca error como hoy; **ningún aviso** al dentista | no romper (hallazgo 13) |
| 12 | paciente | cancela con Calendar fallando | Telegram de Calendar como hoy, confirmación al paciente y aviso al dentista | no romper |
| 13 | — | `casos.md` entero (bloques A, B, C y D), críticos 2-3 veces | Igual que hoy | no romper (hallazgo 11) |

**Observación (hallazgo 14):** `Avisar al paciente` elige la conversación con
más actividad reciente del teléfono. Si el dentista tiene varias, el aviso cae
en la más reciente y la memoria del Asesor queda en esa. Se mira en el caso 4;
si molesta, se anota para después (no cambia este plan).

**Limpieza:** `aviso_cambios_horas` del 36 a 24 (y de cualquier otro tocado);
los pacientes y dentistas de prueba sin contacto, borrados; los turnos y
renegociaciones de S1-S14; la `## Limpieza` de `casos.md`.

## Etapas 2-4 de los 6 workflows (25/10)

**Construir (Codex, 22:51 UTC):** A1, R0-R1, C1, D1-D3, E1-E3, F1-F3 en los
borradores; `updatedAt` coincidían. Decisiones fuera del encargo: ninguna.
Respaldos antes `<id>-2026-10-25-1951.json`, después `-1954.json`.

**Validar (vuelta 1):** `n8n_validate_workflow` de los 6: solo el falso
positivo de `typeVersion` en nodos que ya estaban (Postgres 2.7, Set 3.5).
Revisor Sonnet: **coincide** (nodos, inputs, settings y cada conexión;
patrones 1, 4, 5 y 27 mirados, ninguno confirmado).

**Ronda 1 (25/10, Claude, S de un parámetro).** Causa (ejec. 18695 de
`Reagendar turno`): `Traer turno` devuelve `fecha` como fecha completa en
UTC (`2026-10-26T00:00:00.000Z`); la conversión del encargo la pasaba a hora
de Argentina (21:00 del día anterior) y el aviso decía "era **hoy**" en vez de
"mañana". Gravedad grave (texto equivocado al dentista), origen **hueco del
encargo** (la nota "verificar en una ejecución real" lo anticipaba). Arreglo
en `Call 'Avisar cambio al dentista'`: `fecha_anterior` =
`={{ new Date($('Traer turno').item.json.fecha).toISOString().slice(0, 10) }}`.
Repetido ✅.

**Probar por ZZ (inicio 22:56 UTC), todo ✅, sin OpenAI**, borradores por
`ZZ Probar sub-workflow` (llaman al `Avisar cambio al dentista` publicado).
0 ejecuciones en error desde el inicio.

| Caso | Qué | Resultado |
|---|---|---|
| 1 | paciente 35 agenda con el 36 mañana 10:00 (turno 320) | "Juan sacó turno con vos mañana a las 10:00 (Limpiezas)." en la charla 359 del 36 |
| 2 | agenda el viernes 30/10 (321) | sin aviso (ejec. 18700 corta en `Sin aviso`) |
| 3 | mueve el 320 y cancela el 320 y el 321 | "movió: era mañana a las 11:00, ahora es mañana a las 10:00" (después de la ronda 1); "canceló su turno de mañana a las 10:00"; el 321 sin aviso |
| 5 | renegociación `pendiente` simulada con `db.py` (71) + reagendar del paciente al 2/11 | "Por el horario que bloqueaste: Juan pasó su turno al lunes 2 de noviembre a las 10:00."; fila 71 `resuelta` (R0 con `RETURNING id`) |
| 6 | renegociación 72 + cancelar del paciente | "… prefirió cancelar su turno del viernes 30 de octubre a las 12:00." |
| 7 | cancelar con `origen = sistema` (lo que hace `Vencer`) | "Juan no contestó … quedó cancelado." |
| 8 | el 36 agenda, mueve y cancela al 35 (turno 322) | mismos textos de antes al 35 (charla 365), en `mensajes_historial` **y en `n8n_chat_histories`** (filas 7289-7291: lo nuevo) |
| 9 | el 36 agenda a un paciente sin contacto (46, número falso) | Telegram "No encontré la conversación… avisarle a mano"; el dentista recibe su confirmación |

Los casos 5-7 prueban las señales sin el agente de renegociación (la apertura
y la charla siguen en la prueba general). **Falta:** ~~caso 4~~ ✅ 02/12 (Tanda Asesor-base, AV-4, ejec. 22918: el aviso estaba en la memoria
de la misma charla y no lo trató como stock; hallazgo 14 sin problema), 10 (dos pacientes en un bloqueo, con
OpenAI), 11-12 (Calendar fallando) y la regresión de `casos.md` → **prueba
general** (`pruebas/casos.md`). **Limpieza hecha:** turnos 320-326 y paciente
46 borrados, renegociaciones 71-72 borradas; quedan los avisos en
`mensajes_historial` y en la memoria de las charlas 359 y 365 (datos de
prueba).

**Publicados con OK de Dueño (25/10, ~23:54 UTC):** los 6 (versiones Agendar
`3b566528…`, Reagendar `02ebaa87…`, Cancelar `aadb5a47…`, Agendar dentista
`a8dc1185…`, Reagendar dentista `4c5578d9…`, Cancelar dentista `ab86923b…`).
Para volver atrás: `respaldos-n8n/<id>-2026-10-25-1951.json` o
`restore_workflow_version`. **Sigue:** etapa 5 (monitoreo de Codex sobre las
ejecuciones de ZZ) y, con la prueba general, los casos 4, 10-13; después la
etapa 7.
