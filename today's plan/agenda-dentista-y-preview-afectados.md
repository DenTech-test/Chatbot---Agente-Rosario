# Días/horario de atención del dentista + preview exacto de turnos afectados

> Plan hermano de `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md` (misma
> iniciativa "Dentista A / no atiendo ese día"). Salió del retest del 2026-09-07,
> que destapó dos errores en el preview del pipeline 3 del Asesor Dentista.

## Contexto

En el retest del bloqueo (2026-09-07, Dueño haciéndose pasar por Dentista A
`dentista_id 9`, atiende martes/miércoles/jueves; ejecuciones n8n
`7637`/`7641`/`7642`/`7648` de `Asesor dentista` `ATCmt3cnHKezcwZw`), el flujo
falló en el **preview** del pipeline 3, antes de llamar a `Bloquear horario`
(ese workflow tiene 0 ejecuciones nuevas — la charla quedó en la confirmación):

1. **El agente no conoce los días de atención del dentista.** Ante *"la semana
   que viene no voy a asistir"* respondió *"no vas a atender del lunes 14 al
   domingo 20"* y preguntó si bloquear **lunes y domingo** completos — días en
   los que Dentista A no atiende. Con un "sí, toda la semana" se creaban 7 filas en
   `bloqueos_agenda` + 7 eventos de Calendar para una ausencia de 3 días
   hábiles. El prompt no tiene los días/horario de atención en ningún lado, y
   `Asesor dentista` es **un workflow único para todos los dentistas**
   (`dentista_id` cambia por mensaje) → no se puede hardcodear "martes a jueves".

2. **El preview cuenta mal los turnos afectados.** Con el bloqueo lunes 14 →
   jueves 17 **09:00**, marcó como afectados el turno del martes 15 10:00
   (bien, martes bloqueado completo) **y** el del jueves 17 10:00 (mal, el
   bloqueo del jueves termina 09:00). El agente arma esa lista "a ojo" desde
   `Consultar agenda propia`, que devuelve todos los turnos futuros sin lógica
   de solapamiento. La cascada real **sí está bien**: `Bloquear horario`
   inserta una fila de `bloqueos_agenda` por día (jueves con `hora_fin=09:00`)
   y `Detectar turnos afectados` corre por día con `t.hora_inicio < hora_fin`
   → el turno de las 10:00 no entra. El bug es que el **preview miente**, no
   que la cascada cancele de más.

**Objetivo:** que el preview del pipeline 3 sea exacto — que el agente sepa
qué días/horario atiende cada dentista y que la lista de turnos afectados
salga de una query real, no del criterio del modelo.

## Alcance

**Incluido:**

- Columnas nuevas en `clientes` con la agenda del dentista: `dias_atencion`,
  `hora_atencion_inicio`, `hora_atencion_fin`.
- Nodo Postgres nuevo en `Asesor dentista` que trae esas 3 columnas antes del
  `AI Agent`, y su inyección en el bloque "Contexto de esta conversación".
- Workflow nuevo de solo lectura **`Consultar turnos afectados por bloqueo`**
  (misma query de solapamiento por día que `Detectar turnos afectados`, pero
  sin efectos y aceptando el rango completo), registrado como herramienta del
  `AI Agent` de `Asesor dentista`.
- `prompt-asesor-dentista.md` v15: contexto + pipeline 3 (regla de rango
  acotado a días de atención + preview con la herramienta nueva).

**Explícitamente fuera de esta etapa:**

- Wiring de `Consultar disponibilidad` (`O0HPAy2gzbT3uveh`, `Calcular slots
  libres`) a las columnas nuevas para dejar de hardcodear `08:30–19:30` y
  rechazar días sin atención. Es la otra mitad del motivo de elegir
  "días + horario", pero se retoma aparte (nota en `futuras mejoras/`).
- Tocar `Detectar turnos afectados`: sigue siendo el detector autoritativo de
  la cascada, no se modifica. Se acepta duplicar la SQL de solapamiento en el
  workflow nuevo.
- El resto del retest de `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md` (cascada end-to-end,
  regresiones, docs, archivado) — se cierra allá una vez que este plan esté
  probado.

## Decisiones (con el porqué)

### 1. El dato de agenda vive en `clientes`, no en una tabla nueva

Los dentistas ya son filas de `clientes` (tienen `rol` y `google_calendar_id`,
y `dentista_id` se resuelve contra esa tabla en todos los flujos). Agregar 3
columnas ahí evita joins nuevos en varios workflows.

**Por qué**: una tabla `dentistas` aparte sería más prolija a futuro para el
modelo multi-clínica, pero hoy multiplicaría los puntos de cambio sin
beneficio inmediato. Si más adelante la config del dentista crece, se migra.

### 2. Se guardan días **y** horario de atención, no solo los días

`dias_atencion` + `hora_atencion_inicio` + `hora_atencion_fin`.

**Por qué**: los días solos tapan el error reportado, pero el horario también
hace falta para (a) validar bloqueos parciales en las puntas ("termina el
jueves a las 9" — ¿9 cae dentro de su horario?) y (b) el paso siguiente de
sacar el `08:30–19:30` hardcodeado de `Consultar disponibilidad`. Cargar las
3 juntas ahora evita una segunda migración.

### 3. El preview de turnos afectados sale de una query, no del modelo

Herramienta nueva `Consultar turnos afectados por bloqueo`, solo lectura, con
la misma lógica de solapamiento por día que `Detectar turnos afectados`
(`generate_series` + `CASE` por día para la ventana parcial de primer/último
día, y `t.hora_inicio < ventana.hora_fin AND t.hora_fin > ventana.hora_inicio`).

**Por qué**: es exactamente el patrón de la "Regla dura" del prompt — un dato
que el modelo calcula mal (comparaciones de hora, ventana parcial del último
día) tiene que venir de una herramienta. Se evaluó pedirle al modelo que
excluyera a mano los turnos fuera de la ventana (opción más barata), pero es
justo el tipo de cuenta en la que se equivoca. Se descartó reusar `Detectar
turnos afectados` con un flag "dry-run" porque ese workflow inserta
renegociaciones y manda WhatsApp — un flag mal evaluado dispararía la cascada.

### 4. Doble capa: herramienta (dato) + regla en el prompt

El pipeline 3 usa la herramienta nueva **y** además lleva escrita la regla de
acotar el rango a los días de atención y de no marcar como afectado un turno
que no esté en `afectados`.

**Por qué**: pedido de Dueño. La herramienta es la fuente de verdad; la regla
en el prompt es una red por si el modelo ignora parte del resultado o arma mal
el rango que le pasa a la herramienta.

### 5. `Consultar agenda propia` deja de usarse en el pipeline 3

Pasa a usarse solo en los pipelines 1, 4 y 5 (consultar agenda, cancelar,
reagendar), donde sí se quiere la lista completa de turnos.

**Por qué**: para el preview de un bloqueo, "todos los turnos futuros" es el
dato equivocado — hace falta "los que caen dentro de este rango". Son dos
preguntas distintas y conviene una herramienta por cada una.

## Nodos, parámetros y servicios definidos

### Supabase — `clientes` (Dueño, SQL)

| Columna | Tipo | Nota |
|---|---|---|
| `dias_atencion` | `smallint[]` (ISO: 1=lunes … 7=domingo) | Dentista A `id 9` = `{2,3,4}`. Alternativa `text` `'martes,miércoles,jueves'` si se prefiere leerlo directo en el prompt — **confirmar forma al implementar**. |
| `hora_atencion_inicio` | `time` | ej. `08:30` |
| `hora_atencion_fin` | `time` | ej. `19:30` |

Poblar las 3 para todas las filas con `rol` de dentista (hoy al menos Dentista A;
confirmar el resto). Pacientes quedan `NULL`. Sin cambios de CHECK.

### Workflow nuevo — `Consultar turnos afectados por bloqueo` (3 nodos)

1. **`When Executed by Another Workflow`** — inputs: `dentista_id` (number),
   `fecha_inicio`, `fecha_fin`, `hora_inicio`, `hora_fin` (mismo shape que el
   trigger de `Bloquear horario` `pysarHA4RAN2DVit`, sin `motivo`).

2. **`Turnos afectados en el rango`** (`n8n-nodes-base.postgres`,
   `executeQuery`, credencial `Postgres account` `BxgCJtUlvqAcshZQ`,
   `alwaysOutputData: true`):

   ```sql
   SELECT t.id AS turno_id,
          to_char(t.fecha, 'YYYY-MM-DD') AS fecha,
          t.hora_inicio, t.hora_fin,
          tr.nombre AS tratamiento,
          c.nombre  AS paciente
   FROM turnos t
   JOIN clientes c      ON c.id = t.cliente_id
   JOIN tratamientos tr ON tr.id = t.tratamiento_id
   JOIN (
     SELECT dia::date AS fecha,
            CASE WHEN dia::date = $2::date THEN COALESCE($4::time,'00:00:00') ELSE '00:00:00' END AS hora_inicio,
            CASE WHEN dia::date = $3::date THEN COALESCE($5::time,'23:59:59') ELSE '23:59:59' END AS hora_fin
     FROM generate_series($2::date, $3::date, interval '1 day') AS dia
   ) win ON win.fecha = t.fecha
   WHERE t.dentista_id = $1
     AND t.estado = 'confirmado'
     AND t.hora_inicio < win.hora_fin
     AND t.hora_fin   > win.hora_inicio
   ORDER BY t.fecha, t.hora_inicio
   ```
   `queryReplacement`:
   `={{ [$json.dentista_id, $json.fecha_inicio, $json.fecha_fin, $json.hora_inicio || null, $json.hora_fin || null] }}`

3. **`Armar respuesta`** (`n8n-nodes-base.code`, Run Once for All Items).
   Patrón envelope (ver `no editar JSON de flujo` / memoria
   `project_patron_subworkflow_sin_respuesta`: 0 filas sin item explícito →
   "The workflow did not return a response" → el agente dice "error del
   sistema"):

   ```js
   const filas = $input.all().filter(i => i.json.turno_id);
   const afectados = filas.map(i => {
     const d = new Date(i.json.fecha + 'T00:00:00Z');
     return {
       ...i.json,
       dia_semana: new Intl.DateTimeFormat('es-AR', { weekday: 'long', timeZone: 'UTC' }).format(d)
     };
   });
   return [{ json: { cantidad: afectados.length, afectados } }];
   ```

   Conexión: trigger → Postgres → Code (Code es el final, devuelve el item).

### `Asesor dentista` (`ATCmt3cnHKezcwZw`) — modo profesor

1. **Nodo `Traer agenda del dentista`** (`n8n-nodes-base.postgres`,
   `executeQuery`, misma credencial) entre `When Executed by Another Workflow`
   y `AI Agent`:
   ```sql
   SELECT dias_atencion, hora_atencion_inicio, hora_atencion_fin
   FROM clientes WHERE id = $1
   ```
   `queryReplacement`: `={{ [$json.dentista_id] }}`.
   Después, un `Set` (o el propio nodo con "Include Input Fields") para
   conservar `dentista_id`, `nombre`, `chatInput`, `conversationId`,
   `contextoTemporal`, `rol` **más** las 3 columnas nuevas, de modo que el
   `systemMessage` siga viendo todo por `$json`.
   Rewire: `When Executed by Another Workflow → Traer agenda del dentista →
   (Set) → AI Agent`.

2. **`Call 'Consultar turnos afectados por bloqueo'`**
   (`@n8n/n8n-nodes-langchain.toolWorkflow`), conectado a `AI Agent` por
   `ai_tool`, mismo patrón que los 9 `Call '...'` actuales. Target: el
   workflow nuevo. Inputs mapeados: `dentista_id`, `fecha_inicio`,
   `fecha_fin`, `hora_inicio`, `hora_fin`.
   Descripción del nodo (borrador): *"Dado un rango de bloqueo (fecha_inicio,
   fecha_fin y opcionalmente hora_inicio/hora_fin), devuelve `cantidad` y
   `afectados`: los turnos confirmados que realmente quedan dentro del
   bloqueo, respetando la hora de corte del primer y último día. `cantidad:
   0` es respuesta válida, no un error."*

3. `n8n_validate_workflow` sobre `ATCmt3cnHKezcwZw` y el workflow nuevo al
   terminar.

### Prompt — `prompt-asesor-dentista.md` v15 ✅ escrito

- Bloque "Contexto de esta conversación": línea nueva con `dias_atencion` /
  `hora_atencion_inicio` / `hora_atencion_fin`.
- Pipeline 3 paso 1: regla de rango acotado a los días de atención.
- Pipeline 3 pasos 2-3: preview con `Consultar turnos afectados por bloqueo`
  (`{ cantidad, afectados }`), sin armar la lista a ojo.
- Pipeline 3 paso 7: "turnos afectados (paso 2)" en vez de "ese día tenía
  turnos".
- Changelog v15 + encabezado.

## Próximos pasos

1. **Prompt (copia de referencia):** ✅ hecho — v15 en
   `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md`.
2. **Supabase (Dueño):** ✅ hecho (2026-09-16). Columnas `text`/`time`/`time`
   (se eligió `text` para `dias_atencion`, legible directo por el modelo sin
   nodo de conversión — ver decisión 2). Cargadas para los 4 dentistas
   (9/10/11/12) con la aproximación ya documentada en
   `3-info-necesaria-del-dueno.md` (martes/miércoles/jueves, 8:30–19:30).
3. **Workflow nuevo (Dueño, modo profesor):** ✅ hecho (2026-09-16),
   `PNAjDFEmBDfemoZP`, carpeta n8n "Bloqueo de horarios", activo. Verificado
   por MCP 1:1 contra el spec de arriba.
4. **`Asesor dentista` (Dueño, modo profesor):** ✅ hecho (2026-09-16) —
   `Traer agenda del dentista` + `Edit Fields` + tool `Call 'Consultar
   turnos afectados por bloqueo'`. `n8n_validate_workflow` en verde (solo
   falsos positivos de typeVersion ya conocidos).
5. **Prompt (n8n):** ✅ pegado (2026-09-16) — System Message completo v19
   (incluye v15 + v18, más el pipeline 7 "Derivar a Stock" de
   `control-de-stock.md`) en el `AI Agent` de `ATCmt3cnHKezcwZw`. Releído por
   MCP y confirmado byte a byte igual al archivo del repo.
6. **Retest** (ver Verificación) — **pendiente, nada probado todavía por
   WhatsApp**. Ojo: los turnos de prueba de la sección de abajo (id 91 martes
   15/09, id 90 jueves 17/09) tienen fechas de cuando se escribió este plan
   (07/09) — confirmar contra la agenda real de Dentista A antes de reusarlos, o
   armar turnos de prueba nuevos con fechas futuras. Cruzar con
   `n8n_executions`.
7. Con todo probado: notas de nodo (`Consultar turnos afectados por bloqueo`,
   `Traer agenda del dentista`), `index/`, y volver a
   `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md` para cerrar la cascada end-to-end y
   archivar. La mejora de `Consultar disponibilidad` queda anotada en
   `futuras mejoras/`.

## Verificación (instancia única PROD `<N8N_HOST>`)

Escenario: Dentista A `dentista_id 9`, atiende martes/miércoles/jueves; turnos de
prueba id 91 (martes 15/09 10:00 Limpiezas) e id 90 (jueves 17/09 10:00
Blanqueamientos), ambos de Dueño. Por WhatsApp real / chat de Testing.

1. **Error 1 — semana completa.** *"La semana que viene no voy a atender."* →
   el bot propone bloquear **martes 15 a jueves 17**, NO "lunes a domingo", y
   NO pregunta por lunes/domingo.
2. **Error 2 — corte parcial del último día.** *"Del martes a primera hora
   hasta el jueves a las 9."* → llama a `Consultar turnos afectados por
   bloqueo` y lista **solo** el turno del martes 15 10:00; el del jueves 17
   10:00 **no** aparece. Cruce: ejecución nueva de ese workflow con
   `cantidad: 1`.
3. **Regresión — día completo.** *"El miércoles 16 no atiendo."* → lista los
   turnos del miércoles 16 (o dice que no pisa ninguno, sin "error del
   sistema").
4. **Confirmar y bloquear.** Tras el OK: `Bloquear horario` corre, inserta las
   filas por día, y `Detectar turnos afectados` genera renegociación **solo**
   para el turno del martes 15. El del jueves 17 10:00 sigue `confirmado`.
   Cruce: `n8n_executions` sobre `pysarHA4RAN2DVit` y `QQNHlE4sFH5Lt74l`; SQL
   sobre `bloqueos_agenda`, `turnos`, `renegociaciones_activas`.
5. **Regresión pipeline 5.** *"Pasá el turno de Dueño del martes a las 10 al
   miércoles"* (turno puntual) → sigue por el pipeline 5, sin encaminar al
   bloqueo.
6. `n8n_validate_workflow` sobre `ATCmt3cnHKezcwZw` y `Consultar turnos
   afectados por bloqueo`: 0 errores.
