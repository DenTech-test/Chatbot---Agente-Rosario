# Archivo de handoffs — entradas hasta 2026-09-19

> Movidas desde `latest.md` el 2026-09-20 para que las sesiones nuevas no lean
> ~3800 líneas de historial. Son registros de sesiones cerradas (2026-07-26 al
> 2026-09-16): lo que valía de cada una ya está en los planes, las notas de nodo,
> los prompts y la memoria. **No se lee por defecto**; solo si Dueño pide el
> detalle de una sesión vieja.

---

# Handoff — 2026-09-16 (sesión 4 — debug de "Renegociación de turno": prompt v3→v10 pegado y validado en n8n, modelo cambiado a Terra/low; falta actualizar 2 notas de nodo desactualizadas desde antes de esta sesión)

## Contexto

Sesión aparte de la "sesión 3" de abajo (mismo día, distinto tema): Dueño
reportó una respuesta rara del agente "Renegociación de turno" a un paciente
(Paciente P1) el 2026-09-16 19:05 — ante "me queda bien cualquier
dia" el bot volvió a preguntar la fecha en vez de ofrecer horarios.

## Hecho

- **Diagnóstico** (ejecución `8477` vía `n8n_executions`): el agente corría
  en `gpt-5.6-luna` (el tier más chico/barato de la familia GPT-5.6,
  equivalente al viejo "nano") y el prompt no tenía `contextoTemporal`
  interpolado en el System Message — el nodo `Contexto temporal` del
  workflow ya calculaba el dato, pero nunca llegaba al texto que lee el
  modelo. Sin eso, el agente no podía calcular fechas concretas cuando el
  paciente daba una respuesta vaga ("cualquier día").
- **`prompt-renegociacion-turno.md` actualizado v3→v10**: v8 agrega Regla 10
  (respuestas abiertas de día → el agente elige fechas concretas y consulta
  disponibilidad, en vez de repreguntar); v9 agrega `contextoTemporal` +
  sección "Resolución de fechas ambiguas"; v10 cruza contra
  `prompt-cerebro.md`/`prompt-asesor-dentista.md` y suma el guardrail
  "mensaje propio no es fuente válida de disponibilidad", la ambigüedad
  "este/el día que viene", fechas numéricas (día/mes formato argentino) y la
  nota "`slots` vacío ≠ error".
- **Pegado en n8n** (System Message del `AI Agent` de `qaIjHARdOqVI2nIt`):
  confirmado por MCP, coincide exacto con el archivo.
- **`n8n_validate_workflow`** sobre `qaIjHARdOqVI2nIt`: 0 errores. Warnings
  son falsos positivos ya conocidos (community node "AI Agent" como tool,
  "sin systemMessage" — sí lo tiene) más uno pre-existente sin relación con
  este cambio ("Filtrar cierre" con la rama `unmatched` sin conectar, diseño
  intencional para cortar `NO_RESPONDER`).
- **Modelo cambiado por Dueño**: nodo `OpenAI Chat Model` de ese workflow,
  de `gpt-5.6-luna` (effort `high`) a `gpt-5.6-terra` (effort `low`).
- **Sin retest end-to-end por WhatsApp** — decisión explícita de Dueño (la
  renegociación ya funcionaba bien antes; prompt más específico + modelo
  mejor no debería empeorar el comportamiento).

## Pendiente

1. **Notas de nodo desactualizadas** (de antes de esta sesión, no causado
   por el cambio de hoy):
   `nodos/nodos-Renegociación de turno/13-ai-agent-renegociacion.md` y
   `12-openai-chat-model-renegociacion.md` describen una versión vieja del
   prompt ("6 reglas"), dicen que el modelo es `gpt-4.1-mini` (ya era
   `gpt-5.6-luna` antes de esta sesión, ahora es `gpt-5.6-terra`/`low`) y
   afirman que este agente no tiene la regla de cierre `NO_RESPONDER` (sí la
   tiene, desde el 2026-08-11). Actualizar ambas para reflejar el prompt v10
   real y el modelo/effort actuales.

## Decisiones abiertas

- Ninguna.

## Próximo paso

- Actualizar las notas de nodo 12 y 13 de "Renegociación de turno" (único
  punto de "Pendiente" arriba).

---

# Handoff — 2026-09-16 (sesión 3 — retest end-to-end de las dos tandas por WhatsApp, CERRADO en verde; 2 bugs reales encontrados y corregidos en el camino; falta la documentación de nodo/index/node-list)

## Contexto

Continuación directa del handoff anterior (mismo día). Arrancó por el
"Próximo paso" de esa sesión: retest end-to-end por WhatsApp real de las dos
tandas pendientes (Derivación a Stock, Bloqueo v15/v18), sin que ninguna
dependiera de la otra.

## Hecho

### Tanda 1 — Derivación a Stock: 4/4 casos ✅
Como dentista (Dentista A, `dentista_id 9`) por WhatsApp: consulta puntual
("guantes"), listado completo (8/8 insumos, 3 críticos), ajuste real con
confirmación (`stock_actual` 340→335, movimiento en `movimientos_stock` con
`nota: rotura`), e insumo inexistente (respuesta correcta, sin "error del
sistema"). Cruzado con `n8n_executions` (ejecuciones 8369-8392) y Supabase.
Sin alucinaciones. Este escalón de `control-de-stock.md` queda cerrado
end-to-end (workflow suelto + enganche desde Asesor Dentista).

### Bug real 1 — `If: ¿deriva a stock?` sin la rama `false` cableada ✅ corregido
Al probar el primer caso de bloqueo de agenda (pipeline 3, "la semana que
viene no voy a atender"), no llegó nada a WhatsApp aunque el `AI Agent`
generaba la respuesta correcta. Causa (confirmada por `n8n_get_workflow`
`mode: structure`): el nodo `If: ¿deriva a stock?` en `ATCmt3cnHKezcwZw` solo
tenía cableada la salida `true` (a `Call 'Stock'`); la salida `false` — el
camino normal, cualquier pipeline que no sea derivar a stock — no tenía
destino, así que esa rama nunca llegaba a un nodo terminal y el sub-workflow
no devolvía nada a Cerebro. Antes de esta sesión, `AI Agent` no tenía
conexión saliente y por eso funcionaba (era el nodo terminal). **Fix
aplicado por Dueño**: nodo `No Operation, do nothing` nuevo, colgado de la
salida `false` del `If`. Confirmado por ejecución real (8400 manual, luego
8404/8408 por WhatsApp real) que el texto del `AI Agent` se propaga bien.

### Tanda 2 — Bloqueo v15/v18: 6/6 casos ✅
Turnos de prueba viejos (id 90/91, del plan del 07/09) ya no servían
(quedaron `cancelado` con fechas corridas) — se armaron turnos nuevos:
**id 92** (ya existía, martes 22/09 12:00, cliente José) y **id 93-96**
(creados esta sesión: jueves 24/09 10:00, martes 29/09 10:00, miércoles
30/09 11:00, jueves 01/10 10:00 — todos dentista 9, cliente 13 salvo el 92).

1. **Semana completa + confirmar bloqueo** (casos 1+4): "no voy a atender la
   semana que viene" → propuso bloquear martes 22 a jueves 24 (no
   lunes-domingo); confirmado con "si" → `Bloquear horario` insertó 3 filas
   en `bloqueos_agenda` (día completo, martes/miércoles/jueves) y `Detectar
   turnos afectados` generó renegociación `pendiente` para **ambos** turnos
   92 y 93 (correcto: bloqueo de día completo en los 3 días, no corte
   parcial). Cruzado con `n8n_executions` sobre `pysarHA4RAN2DVit` y
   `QQNHlE4sFH5Lt74l`, y SQL sobre `bloqueos_agenda`/`turnos`/
   `renegociaciones_activas`.
2. **Corte parcial del último día**: "Del martes 29 a primera hora hasta el
   jueves 1 a las 9" → `Consultar turnos afectados por bloqueo` devolvió
   **solo** turno 94 (martes 29) y 95 (miércoles 30); el 96 (jueves 01/10
   10:00, después del corte de las 9) quedó correctamente afuera.
3. **Regresión día completo**: "El miércoles 30 no atiendo" → devolvió
   **solo** turno 95, sin mencionar 94 ni 96. No se confirmó el bloqueo (para
   no pisar el caso 2/5).
4. **Regresión pipeline 5** (turno puntual, sin bloqueo): "Pasá mi turno de
   Dueño del martes 29 a las 10 al miércoles 30" → fue directo a reprogramar,
   sin ofrecer bloqueo. Ver bug 2 abajo — se resolvió en el camino.
5. **`n8n_validate_workflow`** sobre `ATCmt3cnHKezcwZw` y `Consultar turnos
   afectados por bloqueo`: 0 errores reales (solo falsos positivos ya
   conocidos: `typeVersion`, "AI Agent sin systemMessage").

### Bug real 2 — `$json.conversationId` mal referenciado, clonado en 3 flujos ✅ corregido
Al confirmar el reagendado del caso 5, `Reagendar turno (dentista)` movió el
turno y sincronizó bien con Calendar, pero **el nodo final** `Guardar aviso
en historial (reagendar dentista)` tiró `null value in column
"conversation_id"` — la query usaba `$json.conversationId`, pero el nodo
inmediato anterior es un HTTP Request a Chatwoot (`Avisar al paciente...`)
cuyo output reemplaza el `$json` completo (no tiene ese campo camelCase).
El dato real vive en `Preparar mensaje de reagendado`, dos nodos antes.
**Mismo bug clonado en los 3 flujos hermanos** (`Agendar turno (dentista)`,
`Cancelar turno (dentista)`, `Reagendar turno (dentista)` — se armaron
duplicando el mismo flujo el 2026-09-12 y nunca se había probado el camino
completo con sync de Calendar exitosa hasta el final, en ninguno de los 3).
**Fix aplicado por Dueño en los 3**: referenciar `$('Preparar mensaje de
<agendado/cancelación/reagendado>').item.json.conversationId` y el campo de
mensaje correspondiente, en vez de `$json.*`. Reverificado por MCP: los 3
nodos quedaron exactos.

Efecto colateral notado: como el fallo ocurrió DESPUÉS de que la operación
central (mover turno + sync Calendar) ya había tenido éxito, pero el
sub-workflow entero terminó en `error`, el `AI Agent` de Asesor Dentista le
dijo a Dueño "Sigue sin poder reprogramarse... el turno permanece sin
cambios" — **mintiendo** (el turno sí se había movido). Esto también reveló
que la credencial de Google Calendar OAuth2 ("Google Calendar account -
Agente Rosario") había expirado a mitad de la sesión — Dueño la reconectó
manualmente.

### Plan nuevo escrito (no aplicado): `today's plan/aviso-al-paciente-no-rompe-respuesta.md`
Documenta el hallazgo de arriba en general: cualquier fallo en la cadena de
"avisar al paciente / guardar historial" de los 3 flujos hermanos tira TODA
la ejecución del sub-workflow a error, aunque el nodo de respuesta de éxito
(`Responder éxito`/`Responder cancelación confirmada`) ya haya corrido en
paralelo con su dato listo — y como se llaman como sub-workflow/tool desde
Asesor Dentista, ese error se propaga como "no se pudo" aunque sí se hizo.
Fix propuesto: `Settings → On Error → Continue` en los 5-6 nodos de esa
cadena, en cada uno de los 3 flujos (lista completa de nodos en el plan).
Con su `-proceso.md` hermano. **Dueño lo va a aplicar cuando tenga tiempo,
no es urgente.**

## Pendiente

1. **Documentación de nodo/index/node-list** de los flujos nuevos/tocados en
   esta sesión y en las últimas relacionadas (paso 27 de
   `control-de-stock.md`; paso 7 de `agenda-dentista-y-preview-afectados.md`)
   — seguir el paso 6 del "Flujo de trabajo" de `AGENTS.md` (plantillas de
   `guías de escritura/1. nodes/` y `2. index/`), verificando cada nodo real
   contra el flujo en n8n vía `n8n-mcp` en modo lectura, no de memoria ni
   solo a partir de la prosa de este handoff. Puntualmente:
   - **Workflow "Stock"** (`p3z8kXAtFMURi26C`, nuevo): notas de sus 6 nodos
     en `nodos/nodos-Stock/`, `index/index-Stock.md`, `project status/
     node-list-Stock.md` (copiar de la plantilla vacía).
   - **"Consultar stock"** (`BcSkTYcF7NFZAuyK`) y **"Ajustar stock"**
     (`EDgQdsBlFBtw5kWW`), sub-workflows nuevos: mismo tratamiento (notas +
     index + node-list propios de cada uno).
   - **"Consultar turnos afectados por bloqueo"** (`PNAjDFEmBDfemoZP`,
     nuevo, 3 nodos): notas + index + node-list.
   - **"Asesor dentista"** (`ATCmt3cnHKezcwZw`, flujo existente — agregar
     entradas nuevas a sus notas/index/node-list ya existentes, no
     recrearlos): nodos nuevos de esta tanda a documentar: `Traer agenda del
     dentista`, `Edit Fields`, `Call 'Consultar turnos afectados por
     bloqueo'`, `If: ¿deriva a stock?`, `Call 'Stock'`, y el `No Operation,
     do nothing` agregado hoy como fix del bug 1.
2. Aplicar `today's plan/aviso-al-paciente-no-rompe-respuesta.md` (no
   urgente, ver arriba) — nodos exactos por flujo y el "por qué" ya están en
   ese plan, no hace falta re-investigar.
3. **Recién con el punto 1 completo**: volver a
   `no-atiendo-ese-dia-cascada.md` para cerrar esa cascada end-to-end y
   archivar junto con su plan hermano (`agenda-dentista-y-preview-
   afectados.md`).

## Decisiones abiertas

- Ninguna.

## Próximo paso

- Nueva conversación arranca directo por el punto 1 de "Pendiente": la
  documentación de nodo/index/node-list de los flujos listados arriba,
  siguiendo el paso 6 de `AGENTS.md`.

---



## Contexto

Continuación directa del handoff anterior (mismo día, cruzó de sesión —
Dueño perdió la conexión a mitad y siguió en una conversación nueva).
Arrancó por el punto 1 de "Pendiente" del handoff previo: enganchar la
derivación a "Stock" desde "Asesor dentista".

## Hecho

### Derivación a Stock — 2 nodos nuevos en "Asesor dentista" (`ATCmt3cnHKezcwZw`) ✅

`If: ¿deriva a stock?` (condición `{{ $json.output }}` equals
`DERIVAR_STOCK`) + `Call 'Stock'` (ejecución directa
`n8n-nodes-base.executeWorkflow`, `workflowId = p3z8kXAtFMURi26C`),
conectados a la salida del `AI Agent` (que antes no tenía ninguna conexión
saliente). Los 4 campos de `Call 'Stock'` (`dentista_id`, `nombre`,
`chatInput`, `conversationId`) se mapean desde `When Executed by Another
Workflow` — el trigger original, no el `AI Agent`, que en ese branch solo
tiene el sentinel, no el mensaje real del dentista.

Armado por Dueño en modo profesor, nodo por nodo (sin JSON, ver
`feedback_modo_profesor_no_dar_json_pegar`). Verificado por MCP, exacto al
diseño.

### Bloqueante 1: infraestructura de v15 (`agenda-dentista-y-preview-afectados.md`) ✅

Subir el System Message completo (v13-v19) estaba bloqueado por dos
infraestructuras pendientes de sesiones anteriores. Se resolvió la primera
hoy:

- **Supabase**: migración de 3 columnas nuevas en `clientes` —
  `dias_atencion` (`text`, no `smallint[]`: se eligió texto legible porque
  el único consumidor es el `AI Agent` leyendo directo por `{{ $json.… }}`,
  sin nodo de conversión), `hora_atencion_inicio`/`hora_atencion_fin`
  (`time`). Cargadas para los 4 dentistas (Dentista A 9, Dentista B 10, María
  Emilia 11, Dentista D 12) con la aproximación ya documentada en
  `3-info-necesaria-del-dueno.md` (martes/miércoles/jueves, 8:30–19:30 —
  dato de prueba, no confirmado por los dentistas todavía).
- **Workflow nuevo "Consultar turnos afectados por bloqueo"**
  (`PNAjDFEmBDfemoZP`, 3 nodos: trigger + Postgres con la misma query de
  solapamiento que `Detectar turnos afectados` + Code de envelope).
  Ubicado por decisión de Dueño en la carpeta n8n "Bloqueo de horarios"
  (junto a `Bloquear horario` y `Detectar turnos afectados`, no en
  "Herramientas" ni en "Asesor dentista" — es la misma lógica de
  solapamiento, solo que en modo preview/lectura). Armado en modo profesor,
  verificado por MCP 1:1 contra el spec.
- **3 nodos nuevos en `ATCmt3cnHKezcwZw`**: `Traer agenda del dentista`
  (Postgres) → `Edit Fields` (Set, reconstruye `dentista_id`/`nombre`/
  `chatInput`/`conversationId`/`contextoTemporal`/`rol` + las 3 columnas
  nuevas) → `AI Agent` (recableado); más la tool
  `Call 'Consultar turnos afectados por bloqueo'`.
  **Bug real encontrado y corregido**: el campo `dentista_id` de esa tool
  quedó en modo "From AI" — error mío en las instrucciones. Las otras 9
  tools de este workflow siempre fijan `dentista_id` desde
  `{{ $json.dentista_id }}`, nunca a criterio del modelo (mismo principio
  de la "Regla dura": no dejar que el agente elija un dato que debería venir
  fijo). Corregido por Dueño, reverificado por MCP.

### Bloqueante 2: infraestructura de v18 (cobertura parcial en "Bloquear horario") ✅ ya existía

Antes de subir el prompt, se verificó si el otro bloqueante documentado
(cambios en `pysarHA4RAN2DVit` para el contrato de 3 estados
`ya_bloqueado`/`bloqueo_nuevo`/`bloqueo_parcial`) ya estaba aplicado.
**Sí** — Dueño lo había cerrado en la sesión del 2026-09-11
(`feedback`/handoff de esa fecha), no estaba reflejado como confirmado en
esta memoria hasta ahora. Verificado nodo por nodo contra
`cobertura-parcial-bloqueo.md`: `If: ¿Hay bloqueo existente?`,
`Bloqueo ya existente`, `Calcular tramos sin cubrir` y
`Responder resultado del bloqueo` coinciden exacto. `n8n_validate_workflow`:
`valid: true`, 0 errores.

### System Message v19 completo pegado en `ATCmt3cnHKezcwZw` ✅

Con las dos infraestructuras confirmadas, Dueño pegó el texto completo de
`prompt de agentes/asesor de dentista/prompt-asesor-dentista.md` (desde
`## Índice` hasta el final) en el System Message del `AI Agent`. Primer
intento no quedó guardado (se perdió la conexión a mitad, releído después
seguía con el texto viejo pre-v13); segundo intento sí. Releído por MCP y
comparado contra el archivo: coincide — los 10 pipelines (con el 7 "Derivar
a Stock" y el sentinel `DERIVAR_STOCK`), la regla de rango acotado a días de
atención en el pipeline 3, el paso 2 de ese pipeline apuntando a "Consultar
turnos afectados por bloqueo", y la línea de `dias_atencion`/
`hora_atencion_inicio`/`hora_atencion_fin` en "Contexto de esta
conversación". `n8n_validate_workflow`: 0 errores reales (solo los falsos
positivos ya conocidos: typeVersion en 2 nodos, y "AI Agent sin
systemMessage" — sí lo tiene, el validador está desactualizado).

### Documentación actualizada

`today's plan/control-de-stock.md` (paso 16) y
`today's plan/agenda-dentista-y-preview-afectados.md` (Próximos pasos)
marcados con lo hecho hoy. Memorias `project_plan_control_de_stock` y
`project_plan_no_atiendo_ese_dia` actualizadas con el mismo detalle.

## Pendiente

**Nada de lo de hoy se probó todavía por WhatsApp.** Dos tandas de retest,
independientes entre sí pero compartiendo el mismo System Message recién
pegado:

1. **Derivación a Stock** (`today's plan/control-de-stock.md`,
   "Verificación" → Escalón 1): como dentista, preguntar por un insumo
   puntual, pedir el listado completo, hacer un ajuste real, y probar un
   insumo inexistente. Cruzar con `n8n_executions`.
2. **Bloqueo v15/v18** (`today's plan/agenda-dentista-y-preview-afectados.md`,
   "Verificación", 6 casos con Dentista A `dentista_id 9`): semana completa
   acotada a días de atención, corte parcial del último día, regresión día
   completo, confirmar y bloquear (cascada real), regresión pipeline 5.
   **Ojo**: los turnos de prueba documentados ahí (id 91 martes 15/09, id 90
   jueves 17/09) son de cuando se escribió el plan (07/09) — confirmar
   contra la agenda real de Dentista A antes de reusarlos, o armar turnos de
   prueba nuevos con fechas futuras.

Con las dos tandas en verde: notas de nodo + `index/` + `node-list` de los
flujos nuevos/tocados (paso 27 de `control-de-stock.md`; paso 7 de
`agenda-dentista-y-preview-afectados.md`), y recién ahí volver a
`no-atiendo-ese-dia-cascada.md` para cerrar esa cascada end-to-end y
archivar junto con su plan hermano.

## Decisiones abiertas

- Ninguna de diseño. Se resolvieron dos decisiones técnicas menores, sin
  trade-off de gustos (decididas solas, con el porqué documentado arriba y
  en `agenda-dentista-y-preview-afectados.md` decisión 2): `dias_atencion`
  como `text` en vez de `smallint[]`, y la carpeta n8n del workflow nuevo
  ("Bloqueo de horarios", a pedido de Dueño con su propio criterio de
  agrupación por carpetas).

## Próximo paso

- Nueva conversación arranca por el retest end-to-end de las dos tandas de
  "Pendiente" arriba, por WhatsApp real. Ninguna de las dos depende de la
  otra, se puede arrancar por cualquiera.

---

# Handoff — 2026-09-16 (sesión edición modo profesor — workflow "Stock" construido a mano por Dueño en n8n, nodo por nodo; un bug real encontrado y corregido; probado suelto 4/4; falta enganchar la derivación desde "Asesor dentista")

## Contexto

Continuación del handoff anterior (2026-09-15): quedaba pendiente construir el
workflow "Stock" (paso 16 de `today's plan/control-de-stock.md`). Al arrancar,
Claude entregó el JSON completo de los 6 nodos para pegar (mismo patrón usado
en el escalón 1 con los sub-workflows) — **Dueño cortó ese approach**: pidió
que, salvo que él pida explícitamente trabajar directo sobre el JSON de un
flujo, el modo profesor por default sea explicar cada nodo para armarlo a
mano en la UI de n8n, no entregar JSON para pegar/importar. Nueva memoria
`feedback_modo_profesor_no_dar_json_pegar` guardada con esta regla (distinta
de `feedback_modo_profesor_agrupar_nodos`, que sigue aplicando para agrupar
la *explicación* de varios nodos, no para dar JSON).

## Hecho

### Workflow "Stock" construido en n8n — ✅ (`p3z8kXAtFMURi26C`, activo)

Guiado nodo por nodo (agrupando de a 2 cuando ya estaban completamente
definidos, según `feedback_modo_profesor_agrupar_nodos`), Dueño armó a mano
los 6 nodos, mismo patrón que "Asesor dentista":

1. `When Executed by Another Workflow` — inputs `dentista_id` (Number),
   `nombre`, `chatInput`, `conversationId` (sin `contextoTemporal` ni `rol`).
2. `AI Agent` — System Message = prompt v1 completo de
   `prompt de agentes/stock/prompt-stock.md` (desde "## Índice" hasta el
   final).
3. `OpenAI Chat Model` — `gpt-5.6-terra`, `reasoningEffort: low`.
4. `Postgres Chat Memory` — `sessionKey = conversationId`,
   `contextWindowLength: 15`.
5. `Call 'Consultar stock'` (tool) → `BcSkTYcF7NFZAuyK`, `dentista_id` fijo,
   `insumo_nombre` vía `$fromAI`.
6. `Call 'Ajustar stock'` (tool) → `EDgQdsBlFBtw5kWW`, `dentista_id` fijo,
   `insumo_nombre`/`delta`/`nota` vía `$fromAI`.

**Bug real encontrado y corregido**: el `AI Agent` quedó con "Source for
Prompt (User Message)" en su default, **"Connected Chat Trigger Node"**
("auto") — ese modo espera un nodo Chat Trigger conectado, y acá el trigger
es "When Executed by Another Workflow" (no un Chat Trigger). Con el default,
el agente no iba a recibir ningún input. Confirmado por `get_node` de
n8n-mcp: el default de `promptType` es efectivamente `"auto"` =
"Connected Chat Trigger Node". Corregido por Dueño a **"Define below"** +
expresión `{{ $json.chatInput }}` (mismo valor que usa "Asesor dentista").
Reverificado por MCP tras el fix: `promptType: "define"`,
`text: "={{ $json.chatInput }}"` presentes.

**Verificación completa por MCP** (estructura + parámetros + validación):
conexiones correctas (trigger→AI Agent, modelo→`ai_languageModel`,
memoria→`ai_memory`, las 2 tools→`ai_tool`); credenciales de OpenAI y
Postgres asignadas solas; `dentista_id` fijo en las 2 tools (nunca "From
AI"); System Message completo, idéntico al prompt-stock.md v1 del repo.
`n8n_validate_workflow`: `valid: true`, 0 errores. 2 warnings + 1 sugerencia
son falsos positivos ya conocidos (community node "AI Agent" as tool;
"no systemMessage" — sí lo tiene, es el validador desactualizado).

## Hecho (continuación) — workflow "Stock" probado suelto, 4/4 ✅

Corrido a mano desde el panel de test de n8n (`dentista_id: 9`, `nombre:
Dentista A`, `conversationId: 999` fijo para conservar memoria entre turnos),
cruzando cada respuesta del agente contra Supabase (proyecto
`<SUPABASE_PROJECT_REF>`) vía `execute_sql`:

1. **Consulta puntual** ("cómo estamos de guantes?", ejec. 8346): respondió
   "Guantes de nitrilo: 350 pares. Figura como insumo crítico...". Coincide
   con `insumos` (`stock_actual: 350`, `es_critico: true`).
2. **Listado completo** ("dame el listado completo de insumos", ejec. 8348):
   8/8 insumos y los 3 marcados "— crítico" (Anestesia, Barbijos, Guantes)
   coinciden exacto con la tabla.
3. **Insumo inexistente** ("cuanto me queda de jergingas descartables?",
   ejec. 8350): `cantidad: 0`, respondió "No encontré ningún insumo cargado
   como jeringas descartables" — sin decir error de sistema, como pide la
   regla dura.
4. **Ajuste con confirmación** ("se me rompieron 10 pares de guantes" →
   confirmación "si", ejec. 8352 + 8353): el primer turno NO llamó a ninguna
   tool, solo preguntó "¿Confirmás que reste 10 pares de guantes por
   rotura?"; recién con el "si" llamó a "Ajustar stock" y respondió "Ajuste
   registrado: Guantes de nitrilo pasa a 340 par." Verificado en
   `movimientos_stock`: fila nueva `tipo: ajuste`, `cantidad: -10`,
   `dentista_id: 9`, `nota: "rotura"`, `confirmado: true`; `stock_actual`
   de Guantes de nitrilo 350→340 real en `insumos`.

Sin alucinaciones en ningún caso — todo lo que dijo el agente coincide con
lo que había (o pasó a haber) en la base.

**Discutido y descartado** (a pedido de Dueño, sin escribir nada): la idea de
que el bot ofrezca crear un insumo nuevo cuando `cantidad: 0` sugiere que no
está cargado. Se descartó por ahora — crear una fila útil de `insumos`
necesita 5-6 datos (`unidad_consumo`, `unidad_compra`,
`consumo_por_compra`, `es_critico`, `consumo_diario_estimado`) que no
conviene juntar apurado en un chat, el riesgo es contaminar los cálculos de
agotamiento del escalón 3 con datos mal cargados, y no hay evidencia todavía
de que agregar insumos nuevos sea algo frecuente. No quedó anotado en
`futuras mejoras/` porque Dueño pidió descartarlo derecho, no diferirlo.

**Escalón 1 de `control-de-stock.md` (sub-workflows + sub-agente "Stock")
queda completo y verificado de punta a punta, suelto.**

## Pendiente

1. **Enganchar la derivación desde "Asesor dentista"** (paso 2 del plan,
   diseño ya cerrado en `control-de-stock.md` paso 16 y en el changelog v19 de
   `prompt-asesor-dentista.md`):
   - Pipeline 7 nuevo en el prompt de Asesor Dentista ("Derivar a Stock",
     sentinel `DERIVAR_STOCK`, mismo mecanismo que `NO_RESPONDER`).
   - 2 nodos nuevos en el workflow "Asesor dentista" (`ATCmt3cnHKezcwZw`):
     `If: ¿deriva a stock?` + `Call 'Stock'` (ejecución directa
     `n8n-nodes-base.executeWorkflow`, **no** una tool — mismo patrón que
     `Call 'Asesor dentista'` en Cerebro), con `workflowId` =
     `p3z8kXAtFMURi26C` (el placeholder `<ID_STOCK>` de la sesión anterior ya
     tiene valor real).
   - Conectar la salida del `AI Agent` existente al `If` nuevo a mano.
   - Subir el System Message v19 (junto con v13-v18 que ya estaban
     pendientes de pegar).
   - **Seguir en modo profesor nodo por nodo** (no JSON), salvo que Dueño
     pida lo contrario para este tramo puntual.
2. **Con eso armado**: retest end-to-end por WhatsApp (no solo el workflow
   suelto) — como dentista, preguntar por un insumo y por el listado
   completo, hacer un ajuste real, y probar el caso "insumo que no existe".
   Cruzar con `n8n_executions`.
3. Paso 17 (planilla espejo Google Sheets) sigue avisado como bloqueado por
   `futuras mejoras/google-oauth-produccion.md`. No urgente.

## Decisiones abiertas

- Ninguna nueva de diseño. Sí quedó fijada una convención de proceso (no de
  diseño del producto): modo profesor no entrega JSON de workflow para pegar
  por default, ver Contexto arriba.
- Discutida y descartada la idea de que el bot cree insumos nuevos ante un
  "no encontrado" — ver "Hecho" arriba. No es una decisión de diseño
  pendiente, quedó cerrada.

## Próximo paso

- Nueva conversación arranca directo por el punto 1 de "Pendiente": enganchar
  la derivación desde "Asesor dentista", en modo profesor nodo por nodo. El
  `workflowId` real de "Stock" (`p3z8kXAtFMURi26C`) ya está confirmado, no
  hace falta volver a buscarlo.

---

# Handoff — 2026-09-15 (sesión continuación — escalón 1 de `control-de-stock.md` probado end-to-end y CERRADO, tercer bug real encontrado y corregido (permiso de secuencia en Supabase), prompt v1 del sub-agente "Stock" escrito; falta construir el workflow en n8n)

## Contexto

Continuación directa del handoff anterior (mismo día, cruzó de sesión).
Dueño probó a mano los 2 sub-workflows ("Consultar stock" `BcSkTYcF7NFZAuyK`,
"Ajustar stock" `EDgQdsBlFBtw5kWW`) con los casos que había dejado pendientes
el handoff previo, con revisión de cada ejecución por `n8n_executions`.

## Hecho

### Pruebas del escalón 1 — 2 idas y vueltas de debugging real antes de cerrar

1. **Primer intento**: Dueño cargó varios casos de prueba juntos en la tabla
   de valores del nodo trigger y corrió una sola ejecución. Los Code nodes
   que arman la respuesta final (`Code in JavaScript` / `Evaluar
   coincidencias`) usan `$input.all()` sin distinguir por item de origen —
   diseño correcto para uso real (el agente siempre llama con 1 item), pero
   invalida un test con varios items juntos: los resultados de los distintos
   casos se mezclaron en una sola respuesta combinada. Explicado a Dueño,
   repitió cada caso en una ejecución separada.
2. **Segundo hallazgo, bug real**: al correr `Ajustar stock` con un caso
   `ok` (`guantes/-50`), saltó `permission denied for sequence
   movimientos_stock_id_seq` en el nodo `Insertar movimiento de ajuste`
   (ejecución 8283). Diagnosticado por SQL en Supabase
   (`information_schema.usage_privileges` comparando contra
   `clientes_id_seq`, que sí tenía el grant): **a las 7 tablas nuevas de la
   migración de `control-de-stock` (2026-09-14) les faltaba el `GRANT USAGE`
   sobre su secuencia para el rol `n8n_app`** — las tablas en sí sí tenían
   INSERT/SELECT/UPDATE/DELETE concedido, igual que las tablas viejas; solo
   faltaba el permiso de secuencia, que no viene incluido en el grant de
   tabla. Fix aplicado por `apply_migration` (`grant_n8n_app_usage_secuencias_control_stock`),
   con confirmación explícita de Dueño (el clasificador de auto mode lo
   bloqueó como "Permission Grant" la primera vez):
   ```sql
   GRANT USAGE, SELECT ON SEQUENCE
     consultorios_id_seq, proveedores_id_seq, insumos_id_seq,
     recetas_consumo_id_seq, movimientos_stock_id_seq,
     listas_compra_id_seq, listas_compra_items_id_seq
   TO n8n_app;
   ```
   Reverificado por SQL: las 7 secuencias quedaron con `USAGE` para
   `n8n_app`. **Nota para el resto de la feature**: cualquier tabla nueva de
   los escalones 2/3 va a necesitar este mismo grant — no viene solo con
   crear la tabla.
3. **Retest limpio, uno por vez, 5/5 en verde**:
   - `Consultar stock`, listado completo (`dentista_id: 9`, sin
     `insumo_nombre`): 8 insumos (ejec. 8291).
   - `Consultar stock`, filtrado (`insumo_nombre: guantes`): 1 insumo,
     `stock_actual: 350` (ya reflejaba el ajuste del punto siguiente, ejec.
     8290).
   - `Ajustar stock`, caso `ok` (`guantes/-50`): cadena completa
     `Buscar insumo` → `Evaluar coincidencias` → `If` (rama true) →
     `Insertar movimiento de ajuste` → `Actualizar stock_actual` →
     `Respuesta ok`; stock 400→350, mensaje correcto (ejec. 8284).
   - `Ajustar stock`, caso `no_encontrado` (`jeringa/-1`): corta en el `If`
     sin tocar la base (ejec. 8285/8286, corrida 2 veces sin querer).
   - `Ajustar stock`, caso `ambiguo` (`a/-1`, matchea 6 insumos): corta en
     el `If` (ejec. 8287).

**Escalón 1 dado por cerrado.** Modelo de datos + 2 sub-workflows +
permisos, probados de punta a punta.

### Prompt v1 del sub-agente "Stock" (paso 16 del plan)

Escrito `prompt de agentes/stock/prompt-stock.md`, mismo patrón híbrido que
`prompt-cerebro.md`/`prompt-asesor-dentista.md`/`prompt-renegociacion-turno.md`
(índice + regla dura + pipelines numerados con herramienta explícita por
paso), mismo público y tono que Asesor Dentista (el dentista, formal de
trabajo — este agente no lo usa ningún paciente).

- **Pipeline 1 — Consultar stock**: por insumo puntual o listado completo;
  avisa si algo está `es_critico` o con `dias_estimados_restantes` bajo.
- **Pipeline 2 — Ajustar stock**: maneja delta directo ("usé 5 de más") vs.
  valor final ("me quedan 20" → primero consulta y calcula el delta), pide
  confirmación antes de aplicar, y lee los 3 `resultado` posibles
  (`ok`/`no_encontrado`/`ambiguo`) igual que se probó recién.
- **Regla dura nueva**: nunca convertir unidad de compra (caja, paquete) a
  unidad de consumo (par, unidad, ml) por su cuenta — el sistema no expone
  ese factor todavía; si el dentista da una cantidad en unidad de compra, se
  le pide que la pase directo en unidad de consumo.
- **Pipeline 3** cubre honestamente lo que todavía no existe (descuento
  automático, listas de compra — escalones 2 y 3).

`today's plan/control-de-stock.md` (paso 16) y memoria
`project_plan_control_de_stock` actualizados con todo lo de arriba.

## Pendiente

1. **Construir el workflow "Stock" en n8n** (nada de esto está hecho
   todavía, documentado arriba del prompt mismo):
   - `AI Agent` + `OpenAI Chat Model` + `Postgres Chat Memory` + trigger
     `When Executed by Another Workflow` con inputs `dentista_id` (Number),
     `nombre` (String), `chatInput` (String), `conversationId` (String) —
     sin `contextoTemporal` ni `rol`, este agente no resuelve fechas.
   - Tools "Call 'Consultar stock'"/"Call 'Ajustar stock'" apuntando a
     `BcSkTYcF7NFZAuyK`/`EDgQdsBlFBtw5kWW`, con `dentista_id` fijo desde el
     trigger (no en modo IA).
   - Pegar el prompt v1.
2. **Enganchar la derivación desde "Asesor dentista"**: pipeline nuevo en
   `prompt-asesor-dentista.md` que detecte intención de stock y derive, +
   nodo `Call 'Stock'` en el workflow de Asesor Dentista (ejecución directa
   `n8n-nodes-base.executeWorkflow`, mismo patrón que `Call 'Asesor
   dentista'` en Cerebro — no una tool).
3. **Con eso armado**: retest end-to-end por WhatsApp (no solo los
   sub-workflows sueltos como hoy) — como dentista, preguntar por un insumo
   y por el listado completo, hacer un ajuste real, y probar el caso "insumo
   que no existe". Cruzar con `n8n_executions`.
4. Paso 17 (planilla espejo Google Sheets) sigue avisado como bloqueado por
   `futuras mejoras/google-oauth-produccion.md`. No urgente.

## Decisiones abiertas

- Ninguna nueva. Sigue sin resolver (no bloqueante) la opción de habilitar
  las herramientas de escritura del MCP de n8n, mencionada en handoffs
  anteriores.

## Próximo paso

- Seguir con la construcción del workflow "Stock" en n8n (nodo por nodo,
  modo profesor) y la derivación desde Asesor Dentista — punto 1 y 2 de
  "Pendiente" arriba.

---

# Handoff — 2026-09-15 (sesión edición — Dueño pegó los 2 JSON del handoff anterior en n8n; revisión encontró 2 bugs, corregidos; falta solo probar)

## Contexto

Continuación directa del handoff del 2026-09-14 (mismo tramo de conversación,
cruzó medianoche). Dueño creó los workflows vacíos "Consultar stock"
(`BcSkTYcF7NFZAuyK`) y "Ajustar stock" (`EDgQdsBlFBtw5kWW`) y pegó ahí el
JSON completo que se había dejado preparado.

## Hecho

- **Pegado confirmado por n8n-mcp** (lectura): los dos workflows quedaron con
  la cantidad de nodos esperada (3 y 7) y el contenido coincide con el JSON
  del handoff anterior.
- **Revisión completa de los 2 flujos, 2 bugs reales encontrados:**
  1. **`alwaysOutputData` faltaba** en los dos nodos Postgres de búsqueda
     (`Consultar stock del consultorio` en "Consultar stock", `Buscar
     insumo` en "Ajustar stock"). Sin eso, 0 filas → 0 items → el Code node
     de al lado nunca corre → el sub-workflow no devuelve nada → "The
     workflow did not return a response" al llamarlo como tool. Mismo
     patrón ya documentado en memoria `project_patron_subworkflow_sin_respuesta`
     (van 4 veces ahora). **Corregido por Dueño** (verificado por MCP:
     `alwaysOutputData: true` presente en ambos).
  2. **Campo `stock_actual` en el nodo `Respuesta ok`** (Ajustar stock)
     quedó tipado como `string` en vez de `number`. Menor, no rompía nada,
     pero mejor tipado correcto. **Corregido por Dueño** (verificado por
     MCP: `"type": "number"`).
  - El nodo 4 (`If: ¿insumo resuelto?`, condición `{{$json.resultado}}
    equals "ok"`) estaba bien desde el pegado — Dueño preguntó
    específicamente por ese y no tenía problema.
- Ambos bugs re-verificados por MCP después del fix de Dueño: confirmados
  corregidos.

## Pendiente

1. **Probar los 2 sub-workflows** (nadie lo hizo todavía). Casos a cubrir:
   - `Consultar stock`: con `insumo_nombre` (con y sin tilde) y sin él
     (listado completo); dentista_id 9 o 10 (Dentista A/Dentista B, consultorio
     1, tienen la semilla ficticia de 8 insumos).
   - `Ajustar stock`: insumo existente con `delta` negativo y positivo;
     insumo inexistente (`resultado: no_encontrado`); nombre ambiguo si se
     puede forzar uno (`resultado: ambiguo`). Confirmar que `stock_actual`
     y el `movimientos_stock` insertado (`tipo='ajuste'`) queden bien en
     Supabase.
2. Con esos 2 probados: seguir con el **paso 16** del plan
   (`today's plan/control-de-stock.md`) — sub-agente "Stock" nuevo con su
   prompt (patrón híbrido de `feedback_estructura_prompts_hibrida`) y
   enganchar la derivación desde el Asesor Dentista.
3. Paso 17 (planilla espejo Google Sheets) sigue avisado como bloqueado por
   `futuras mejoras/google-oauth-produccion.md` (proyecto OAuth en
   "Testing"). No urgente.

## Decisiones abiertas

- Ninguna nueva. Sigue sin resolver (no es bloqueante) la opción de habilitar
  las herramientas de escritura del MCP de n8n — mencionada en el handoff
  anterior, Dueño la dejó para pensar.

## Próximo paso

- Dueño prueba los 2 sub-workflows con los casos de arriba. Con eso en
  verde, seguimos con el prompt del sub-agente "Stock" (paso 16) en la
  próxima conversación.

---

# Handoff — 2026-09-14 (sesión diseño + edición — modelo de datos de `control-de-stock.md` aplicado en Supabase completo; escalón 1 arrancado: JSON de los 2 primeros sub-workflows listo para pegar, falta que Dueño los pegue y pruebe)

## Contexto

Continuación de la sesión que escribió `today's plan/control-de-stock.md`
(2026-09-12). Dueño preguntó si el plan estaba completo (sí, solo faltaba el
detalle de nodos, a propósito — se define al abrir cada escalón). Después
pidió avanzar con datos ficticios sin esperar a los dentistas (decisión 16
nueva) y arrancar el escalón 1.

## Hecho

### Modelo de datos completo, aplicado en Supabase (proyecto `<SUPABASE_PROJECT_REF>`)

- **Decisión 16 agregada al plan**: se arranca con inventario ficticio típico
  de consultorio dental, se reemplaza fila por fila cuando lleguen los datos
  reales de los dentistas. SQL de semilla en `control-de-stock.md`.
- **Migración 1** (`apply_migration`): las 7 tablas nuevas (`consultorios`,
  `proveedores`, `insumos`, `recetas_consumo`, `movimientos_stock`,
  `listas_compra`, `listas_compra_items`) + FK `clientes.consultorio_id` →
  `consultorios`. RLS habilitado sin políticas en todas, mismo patrón que el
  resto del proyecto.
- **Migración 2**: semilla ficticia del consultorio 1 — 1 proveedor, 8
  insumos (guantes, barbijos, campos, eyectores, anestesia, agujas, gel de
  blanqueamiento, hipoclorito), kit base + extras de Extracciones/
  Blanqueamientos/Conducto. Consultorio 2 (Dentista D) sin datos todavía.
- **Migración 3 — `ALTER` de `turnos.estado`**: agrega `atendido`/`ausente`
  al CHECK. **Hallazgo real**: el CHECK vivo tenía `'reagendado'`, que el SQL
  original del plan no incluía — se hubiera roto "Renegociación de turno"
  (en desarrollo activo). Corregido antes de aplicar.
  - Verificado por n8n-mcp: se revisaron los 12 workflows activos que tocan
    `turnos` (`Consultar agenda propia`, `Consultar mis turnos`, `Detectar
    turnos afectados`, `Cancelar turno` ×2, `Reagendar turno` ×2,
    `Consultar disponibilidad`, `Revalidar slot libre` en `Agendar turno` ×2,
    `Vencer renegociaciones`, `Sincronizar turno con Calendar`) — ninguno se
    rompe, detalle completo en `control-de-stock-proceso.md`.
  - Primer intento bloqueado por el clasificador de auto mode ("Production
    Deploy", alterar tabla existente). Dueño confirmó explícitamente, se
    aplicó y se verificó con `pg_get_constraintdef`.
- Herramienta: el servidor MCP `supabase` (sin `project_id` propio) es
  **de solo lectura** para `execute_sql` — todo el DDL se corrió con
  `apply_migration` del servidor `claude_ai_Supabase` (mismo proyecto,
  cruzado por `get_project_url`/`list_projects`).

`today's plan/control-de-stock.md` y `-proceso.md` actualizados con todo lo
de arriba. Memoria `project_plan_control_de_stock` actualizada.

### Escalón 1 arrancado — diseño de los 2 primeros sub-workflows

Diseñados siguiendo el patrón de envelope explícito ya usado en el proyecto
(`Buscar paciente por nombre`, `Consultar agenda propia`: `alwaysOutputData`
+ Code node con item explícito, para que "sin resultados" nunca llegue como
error del agente) y el patrón `unaccent`/`ILIKE` para búsqueda por nombre.

Dueño ya creó los 2 workflows vacíos en n8n pero pidió que se arme el
contenido — el MCP de n8n tiene las herramientas de escritura deshabilitadas
del lado del servidor (`DISABLED_TOOLS`, ver `REFERENCES.md` → "Uso del MCP
de n8n"), así que no se puede aplicar directo ni con permiso explícito en el
chat (las herramientas no aparecen ni disponibles). Se armó en cambio el JSON
completo de cada uno, pensado para pegar directo en el canvas (Ctrl+V crea
todos los nodos y conexiones de una).

**Sub-workflow "Consultar stock"** (paso 14 del plan — cubre consulta por
insumo y listado completo con una sola query, según si viene `insumo_nombre`):

```json
{
  "nodes": [
    {
      "parameters": {
        "workflowInputs": {
          "values": [
            { "name": "dentista_id", "type": "number" },
            { "name": "insumo_nombre" }
          ]
        }
      },
      "type": "n8n-nodes-base.executeWorkflowTrigger",
      "typeVersion": 1.2,
      "position": [0, 0],
      "id": "c1a10000-0000-4000-8000-000000000001",
      "name": "When Executed by Another Workflow"
    },
    {
      "parameters": {
        "operation": "executeQuery",
        "query": "SELECT i.id, i.nombre, i.unidad_consumo, i.stock_actual, i.consumo_diario_estimado,\n       i.dias_alerta, i.es_critico,\n       CASE WHEN i.consumo_diario_estimado > 0\n            THEN round(i.stock_actual / i.consumo_diario_estimado)\n            ELSE NULL END AS dias_estimados_restantes\nFROM insumos i\nWHERE i.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1)\n  AND i.activo\n  AND ($2::text IS NULL OR unaccent(i.nombre) ILIKE unaccent('%' || $2 || '%'))\nORDER BY i.nombre",
        "options": {
          "queryReplacement": "={{ [$json.dentista_id, $json.insumo_nombre ?? null] }}"
        }
      },
      "type": "n8n-nodes-base.postgres",
      "typeVersion": 2.6,
      "position": [220, 0],
      "id": "c1a10000-0000-4000-8000-000000000002",
      "name": "Consultar stock del consultorio",
      "alwaysOutputData": true,
      "credentials": {
        "postgres": { "id": "BxgCJtUlvqAcshZQ", "name": "Postgres account" }
      }
    },
    {
      "parameters": {
        "jsCode": "const rows = $input.all().map(i => i.json).filter(r => r && r.id);\nreturn [{ json: { cantidad: rows.length, insumos: rows } }];"
      },
      "type": "n8n-nodes-base.code",
      "typeVersion": 2,
      "position": [440, 0],
      "id": "c1a10000-0000-4000-8000-000000000003",
      "name": "Code in JavaScript"
    }
  ],
  "connections": {
    "When Executed by Another Workflow": {
      "main": [[{ "node": "Consultar stock del consultorio", "type": "main", "index": 0 }]]
    },
    "Consultar stock del consultorio": {
      "main": [[{ "node": "Code in JavaScript", "type": "main", "index": 0 }]]
    }
  }
}
```

**Sub-workflow "Ajustar stock"** (paso 15 del plan — registra el movimiento
`ajuste` y actualiza `stock_actual` en la misma operación; `delta` con signo,
negativo resta, positivo suma):

```json
{
  "nodes": [
    {
      "parameters": {
        "workflowInputs": {
          "values": [
            { "name": "dentista_id", "type": "number" },
            { "name": "insumo_nombre" },
            { "name": "delta", "type": "number" },
            { "name": "nota" }
          ]
        }
      },
      "type": "n8n-nodes-base.executeWorkflowTrigger",
      "typeVersion": 1.2,
      "position": [0, 0],
      "id": "c1b20000-0000-4000-8000-000000000001",
      "name": "When Executed by Another Workflow"
    },
    {
      "parameters": {
        "operation": "executeQuery",
        "query": "SELECT id, nombre, stock_actual, unidad_consumo\nFROM insumos\nWHERE consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1)\n  AND activo\n  AND unaccent(nombre) ILIKE unaccent('%' || $2 || '%')",
        "options": {
          "queryReplacement": "={{ [$json.dentista_id, $json.insumo_nombre] }}"
        }
      },
      "type": "n8n-nodes-base.postgres",
      "typeVersion": 2.6,
      "position": [220, 0],
      "id": "c1b20000-0000-4000-8000-000000000002",
      "name": "Buscar insumo",
      "alwaysOutputData": true,
      "credentials": {
        "postgres": { "id": "BxgCJtUlvqAcshZQ", "name": "Postgres account" }
      }
    },
    {
      "parameters": {
        "jsCode": "const rows = $input.all().map(i => i.json).filter(r => r && r.id);\nconst trigger = $('When Executed by Another Workflow').first().json;\n\nif (rows.length === 0) {\n  return [{ json: {\n    resultado: 'no_encontrado',\n    mensaje: `No encontré ningún insumo que coincida con \"${trigger.insumo_nombre}\".`\n  } }];\n}\nif (rows.length > 1) {\n  return [{ json: {\n    resultado: 'ambiguo',\n    mensaje: 'Encontré más de un insumo con ese nombre, sé más específico: ' + rows.map(r => r.nombre).join(', ') + '.'\n  } }];\n}\n\nreturn [{ json: {\n  resultado: 'ok',\n  insumo_id: rows[0].id,\n  insumo_nombre: rows[0].nombre,\n  unidad_consumo: rows[0].unidad_consumo,\n  delta: trigger.delta,\n  dentista_id: trigger.dentista_id,\n  nota: trigger.nota ?? null\n} }];"
      },
      "type": "n8n-nodes-base.code",
      "typeVersion": 2,
      "position": [440, 0],
      "id": "c1b20000-0000-4000-8000-000000000003",
      "name": "Evaluar coincidencias"
    },
    {
      "parameters": {
        "conditions": {
          "options": { "caseSensitive": true, "leftValue": "", "typeValidation": "strict", "version": 3 },
          "conditions": [
            {
              "id": "c1b20000-0000-4000-8000-0000000000c1",
              "leftValue": "={{ $json.resultado }}",
              "rightValue": "ok",
              "operator": { "type": "string", "operation": "equals", "name": "filter.operator.equals" }
            }
          ],
          "combinator": "and"
        },
        "options": {}
      },
      "type": "n8n-nodes-base.if",
      "typeVersion": 2.3,
      "position": [660, 0],
      "id": "c1b20000-0000-4000-8000-000000000004",
      "name": "If: ¿insumo resuelto?"
    },
    {
      "parameters": {
        "operation": "executeQuery",
        "query": "INSERT INTO movimientos_stock (insumo_id, tipo, cantidad, dentista_id, nota)\nVALUES ($1, 'ajuste', $2, $3, $4)\nRETURNING id",
        "options": {
          "queryReplacement": "={{ [$json.insumo_id, $json.delta, $json.dentista_id, $json.nota] }}"
        }
      },
      "type": "n8n-nodes-base.postgres",
      "typeVersion": 2.6,
      "position": [880, -120],
      "id": "c1b20000-0000-4000-8000-000000000005",
      "name": "Insertar movimiento de ajuste",
      "credentials": {
        "postgres": { "id": "BxgCJtUlvqAcshZQ", "name": "Postgres account" }
      }
    },
    {
      "parameters": {
        "operation": "executeQuery",
        "query": "UPDATE insumos\nSET stock_actual = stock_actual + $2, updated_at = now()\nWHERE id = $1\nRETURNING stock_actual",
        "options": {
          "queryReplacement": "={{ [$('Evaluar coincidencias').item.json.insumo_id, $('Evaluar coincidencias').item.json.delta] }}"
        }
      },
      "type": "n8n-nodes-base.postgres",
      "typeVersion": 2.6,
      "position": [1100, -120],
      "id": "c1b20000-0000-4000-8000-000000000006",
      "name": "Actualizar stock_actual",
      "credentials": {
        "postgres": { "id": "BxgCJtUlvqAcshZQ", "name": "Postgres account" }
      }
    },
    {
      "parameters": {
        "assignments": {
          "assignments": [
            { "id": "c1b20000-0000-4000-8000-0000000000d1", "name": "resultado", "value": "ok", "type": "string" },
            { "id": "c1b20000-0000-4000-8000-0000000000d2", "name": "stock_actual", "value": "={{ $json.stock_actual }}", "type": "number" },
            { "id": "c1b20000-0000-4000-8000-0000000000d3", "name": "mensaje", "value": "={{ 'Ajuste registrado: ' + $('Evaluar coincidencias').item.json.insumo_nombre + ' pasa a ' + $json.stock_actual + ' ' + $('Evaluar coincidencias').item.json.unidad_consumo + '.' }}", "type": "string" }
          ]
        },
        "options": {}
      },
      "type": "n8n-nodes-base.set",
      "typeVersion": 3.4,
      "position": [1320, -120],
      "id": "c1b20000-0000-4000-8000-000000000007",
      "name": "Respuesta ok"
    }
  ],
  "connections": {
    "When Executed by Another Workflow": {
      "main": [[{ "node": "Buscar insumo", "type": "main", "index": 0 }]]
    },
    "Buscar insumo": {
      "main": [[{ "node": "Evaluar coincidencias", "type": "main", "index": 0 }]]
    },
    "Evaluar coincidencias": {
      "main": [[{ "node": "If: ¿insumo resuelto?", "type": "main", "index": 0 }]]
    },
    "If: ¿insumo resuelto?": {
      "main": [
        [{ "node": "Insertar movimiento de ajuste", "type": "main", "index": 0 }],
        []
      ]
    },
    "Insertar movimiento de ajuste": {
      "main": [[{ "node": "Actualizar stock_actual", "type": "main", "index": 0 }]]
    },
    "Actualizar stock_actual": {
      "main": [[{ "node": "Respuesta ok", "type": "main", "index": 0 }]]
    }
  }
}
```

Al pegar: revisar que la credencial Postgres haya quedado asignada sola (a
veces n8n pide reconfirmarla) y que el nombre del nodo trigger sea exactamente
`When Executed by Another Workflow` en ambos (las expresiones lo referencian
por nombre).

## Pendiente

1. **Dueño pega los 2 JSON de arriba** en los workflows que ya creó vacíos, y
   los prueba a mano (ejecutar con datos de prueba: `dentista_id` 9 o 10
   —Dentista A/Dentista B, consultorio 1, tienen la semilla ficticia—, probar
   `insumo_nombre` con y sin tilde, `Ajustar stock` con un `delta` negativo y
   uno positivo, y el caso "insumo que no existe" / "nombre ambiguo").
2. Con esos 2 probados: seguir con el paso 16 del plan (sub-agente "Stock"
   nuevo con su prompt, siguiendo el patrón híbrido de
   `feedback_estructura_prompts_hibrida`, y enganchar la derivación desde el
   Asesor Dentista).
3. Paso 17 (planilla espejo Google Sheets) — avisado que va a chocar con el
   mismo problema de `futuras mejoras/google-oauth-produccion.md` (proyecto
   OAuth en "Testing", cualquier scope nuevo expira el refresh token a los 7
   días). No bloquea nada de lo de hoy.

## Decisiones abiertas

- Ninguna nueva de diseño. Sí quedó planteada (sin decidir) la opción de
  habilitar las herramientas de escritura del MCP de n8n para esta clase de
  tareas — implica perder la garantía actual de "Claude nunca escribe el
  flujo real". Dueño la dejó para pensar, no la resolvió hoy.

## Próximo paso

- Dueño pega y prueba los 2 sub-workflows de arriba. Con eso en verde,
  seguimos con el prompt del sub-agente "Stock" (paso 16).

---

# Handoff — 2026-09-12 (sesión edición — implementadas en n8n las 3 funciones de `today's plan/notificacion-acciones-dentista.md` (aviso al paciente cuando el dentista agenda/cancela/reagenda su turno); falta probar por WhatsApp y documentar)

## Contexto

Continuación directa de la sesión anterior que escribió el plan
`today's plan/notificacion-acciones-dentista.md` (mismo día). Dueño pidió
implementar las 3 funciones en modo profesor, una por una, con Claude
validando cada tramo por MCP (`n8n_validate_workflow` + lectura de
estructura/nodos) antes de pasar a la siguiente.

## Hecho

### Función 1 — Agendar turno para un paciente (dentista) — ✅ en n8n

- Dueño duplicó "Agendar turno" (`mzjO31ZGj9opz0d4`) → **"Agendar turno
  (dentista)"** (`2LPXRyLlHfLdU4lH`), agregó los 6 nodos nuevos de la
  sección "Función 1" del plan (`Traer datos de contacto` → `Buscar
  contacto en Chatwoot (agendar dentista)` → `Buscar conversación vigente
  (agendar dentista)` → `Preparar mensaje de agendado` → `Avisar al
  paciente (agendar dentista)` → `Guardar aviso en historial (agendar
  dentista)`), colgando en paralelo de la salida `true` de `¿Sync
  exitosa?` junto con `Responder éxito`.
- **Hallazgo cosmético corregido**: el nodo 5 había quedado nombrado
  `Avisar al paciente` sin el sufijo `(agendar dentista)` — renombrado por
  Dueño para que coincida con la convención del resto de la rama.
- **`Call 'Agendar turno'` en "Asesor dentista"** (`ATCmt3cnHKezcwZw`,
  pipeline 6) repuntado al `workflowId` nuevo `2LPXRyLlHfLdU4lH`; Dueño
  también renombró el nodo tool a `Call 'Agendar turno (dentista)'` (buena
  práctica, coincide con la convención de las otras tools). Verificado por
  MCP: `cliente_id`/`dentista_id`/`tratamiento_id`/`fecha`/`hora_inicio`
  intactos.
- Validado por MCP: conexiones y parámetros de los 6 nodos coinciden
  1:1 con el plan.

### Función 2 — Cancelar turno de un paciente (dentista) — ✅ en n8n

- Todo dentro de "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`): query de
  `Traer turno` ampliada (trae `cliente_id`, `tratamiento_id`, `fecha`,
  `hora_inicio`, teléfono/nombre del paciente, nombre del dentista) + 5
  nodos nuevos colgando de `Update rows in a table` en paralelo con `Call
  'Sincronizar turno con Calendar'` (la cancelación ya es efectiva ahí, no
  espera la sync).
- **2 bugs reales encontrados y corregidos en esta sesión** (no falsos
  positivos del validador):
  1. La query de `Traer turno` había quedado con un typo — `ELECT ...` en
     vez de `SELECT ...` (se perdió la S al reemplazar el texto). Rompía
     el nodo con error de sintaxis SQL, lo que tumbaba todo el flujo de
     cancelar, no solo el aviso. Dueño agregó la S.
  2. El nodo `Avisar al paciente (cancelar dentista)` había quedado sin
     `Send Headers` ni `Send Body` configurados — el POST salía sin body,
     Chatwoot iba a recibir un mensaje vacío. Dueño completó
     `Content-Type: application/json` + body parameter `content` =
     `{{ $json.mensajeCancelacion }}`.
- Revalidado por MCP tras el fix: ambos nodos quedaron correctos.

### Función 3 — Reagendar turno de un paciente (dentista) — ✅ en n8n

- Todo dentro de "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`): query
  de `Traer turno` ampliada (mismo criterio que Cancelar + `es_futuro`) +
  5 nodos nuevos colgando de la salida `true` de `¿Sync exitosa?` en
  paralelo con `Responder éxito` (si la sync con Calendar falla, no se
  avisa nada — el cambio se revierte).
- **3 bugs reales encontrados y corregidos en esta sesión**:
  1. El nodo `Buscar conversación vigente (reagendar dentista)` había
     quedado con la URL copiada del nodo anterior (`Buscar contacto en
     Chatwoot...`, búsqueda por teléfono) en vez de la propia (traer
     conversaciones del contacto). Rompía la cadena: el siguiente nodo
     esperaba un array de conversaciones con `last_activity_at` y recibía
     una lista de contactos. Corregido a
     `.../contacts/{{ $json.payload[0].id }}/conversations`.
  2. El campo `mensajeReagendado` de `Preparar mensaje de reagendado`
     había quedado con saltos de línea metidos **dentro** de referencias a
     nodo (`$('Traer\nturno')`, `$('Reagendar\nturno')` ×2) — probablemente
     el editor de n8n partió el texto largo al pegarlo. Rompía las 3
     expresiones (busca un nodo que no existe). Reescrito en una sola
     pasada sin saltos internos.
  3. Al reescribir el punto anterior, Dueño pegó también una nota
     aclaratoria que Claude había puesto entre paréntesis como comentario
     de proceso — quedó colada como parte del mensaje real que le llegaría
     al paciente por WhatsApp. Sacada del campo.
- Revalidado por MCP tras cada fix: los 3 quedaron correctos. Confirmado
  con `n8n_validate_workflow` final: sin errores reales (solo los 5
  falsos positivos de siempre por typeVersion, ver nota abajo).

### Nota transversal — falsos positivos de `n8n_validate_workflow`

En los 3 workflows, el validador marca como "error" cada nodo nuevo con
mensajes tipo `typeVersion 4.5 exceeds maximum supported version 4.4`.
Confirmado que **no son reales**: el `n8n-mcp` instalado (v2.65.1, según
`n8n_health_check` la última es 2.84.4) tiene desactualizado su catálogo
de versiones de nodo — no reconoce las typeVersions que la propia
instancia de n8n ya soporta (son las que la UI real le puso al crear los
nodos). Mismo patrón de falso positivo ya visto antes en el proyecto. El
único error real preexistente detectado (`Marcar turno con error de sync`
en "Agendar turno (dentista)", error output mal configurado) ya estaba en
el workflow original "Agendar turno" (confirmado corriendo el mismo
validador contra `mzjO31ZGj9opz0d4`) — fuera de alcance de este plan, no
tocado.

## Pendiente

Queda todo lo de la sección "Verificación" y los puntos 6-7 de "Próximos
pasos" de `today's plan/notificacion-acciones-dentista.md`:

1. **Probar por WhatsApp** (Dueño, no se hizo en esta sesión):
   - Agendar (dentista): como dentista, agendarle un turno a un paciente
     existente → turno `confirmado` + evento Calendar (regresión) + el
     paciente recibe el aviso con fecha/hora correctas + fila nueva en
     `mensajes_historial`.
   - Cancelar (dentista): cancelar un turno de un paciente de prueba →
     turno `cancelado`, evento Calendar borrado (regresión), paciente
     recibe el aviso invitando a reagendar. Responder pidiendo un turno
     nuevo → confirmar que lo atiende el "Cerebro del agente" normal (no
     "Renegociación de turno").
   - Reagendar (dentista): mover el turno de un paciente de prueba a otro
     horario → turno actualizado + evento Calendar movido (regresión),
     paciente recibe el aviso con la fecha/hora nueva. Responder que ese
     horario no sirve → confirmar que el Cerebro normal lo reagenda usando
     el `turno_id` existente.
   - Regresión sync fallida: forzar una falla de Calendar (`google_event_id`
     inválido a mano) en agendar y reagendar → el paciente NO debe recibir
     aviso. En cancelar, SÍ debe recibirlo aunque el borrado del evento
     falle (y a Dueño le debe seguir llegando el Telegram de siempre).
   - Regresión agendado de pacientes: un paciente agendándose solo por
     WhatsApp no debe generar ningún aviso ni tocar el clon nuevo —
     confirmar que sigue usando `mzjO31ZGj9opz0d4` sin cambios.
   - Cruzar todo con `n8n_executions` de los 3 workflows tocados.
2. **Con las pruebas OK**: notas de nodo nuevas en `nodos/nodos-Asesor
   dentista/` (los 14 nodos nuevos entre las 3 funciones + la edición de
   `Call 'Agendar turno'`/`Traer turno` ×2), actualizar `project
   status/node-list-Asesor dentista.md`, `index/index-Asesor dentista.md`,
   y agregar la fila correspondiente en `resultados esperados/Acciones
   esperadas del agente.md` si corresponde.
3. Recién con el punto 2 completo: archivar
   `today's plan/notificacion-acciones-dentista.md` en
   `Archivo/<flujo>/planes/2026-09-12.md` (falta definir bajo qué
   `<nombre-del-flujo>` — es transversal a Asesor dentista + los 3
   sub-workflows nuevos, ver con Dueño al archivar).

## Decisiones abiertas

- Ninguna. El plan seguía cerrado desde que se escribió; todo lo hecho hoy
  fue ejecución mecánica de lo ya definido, sin trade-offs nuevos.

## Próximo paso

- Dueño corre las pruebas de la sección "Pendiente" punto 1 por WhatsApp
  cuando tenga tiempo. Con eso en verde, seguimos con notas de nodo +
  índice + archivado del plan.

---

# Handoff — 2026-09-11 (sesión debugging — error real de Telegram: colisión de PK en `clientes` al crear un cliente nuevo, causada por un import masivo previo con ids explícitos; ya autoresuelta, sin fix de nodo aplicado)

## Contexto

Dueño reportó que le saltó una notificación de error a Telegram en la
recepción anterior y pidió encontrar la causa. Diagnosticado con
`n8n_executions` (solo lectura, PROD) + consultas de solo lectura a Supabase.

## Diagnóstico

- **Ejec. 8047** (`Recepción anterior`, `v0AU0ExcDt4flZK9`, 2026-09-12 00:01
  UTC) llama a `Cerebro del agente` (`5ap95dap1xBGUVTw`, ejec. 8048), que
  falla en el nodo Postgres **`Crear cliente nuevo`**:
  `duplicate key value violates unique constraint "clientes_pkey"`, `Key
  (id)=(33) already exists`.
- Mensaje que disparó el intento de alta: cliente nuevo `<tel-redactado>`
  ("Paciente P2"), primer mensaje `"quiero reservar un turno la semana que viene"`.
- **Causa raíz**: el `INSERT INTO clientes (numero, nombre, rol) VALUES
  (...)` no especifica `id` — depende del default `nextval('clientes_id_seq')`.
  En algún momento se hizo un **import masivo de 18 pacientes existentes sin
  WhatsApp** (`numero` = `'sin-numero-1'` … `'sin-numero-18'`, ids 16-33,
  visibles hoy en la tabla) **con ids explícitos, sin avanzar la secuencia**.
  El primer alta orgánica posterior pidió `nextval()` y cayó justo en el
  id 33, ya ocupado por el registro importado `"Dentista A"` (`sin-numero-18`).
- **Ya autoresuelto para altas futuras**: `nextval()` es no transaccional —
  aunque el INSERT falló, la secuencia igual avanzó. Verificado: `max(id)` en
  `clientes` = 33, secuencia `last_value` = 33 (`is_called: true`) → el
  próximo `nextval()` da 34, libre. No hace falta correr ningún `setval` ahora.
- **Impacto en el cliente real**: el alta de "Paciente P2" (`<tel-redactado>`) nunca se
  completó — no existe en `clientes` y no quedó ningún registro en
  `mensajes_historial` para su `conversation_id` (5). Es decir, no recibió
  respuesta del bot a su primer mensaje.

## Pendiente

1. **Preventivo (sin apuro):** la próxima vez que se haga un import masivo de
   pacientes con `id` explícito en `clientes`, correr después
   `SELECT setval('clientes_id_seq', (SELECT MAX(id) FROM clientes));` para
   evitar que se repita la colisión. No requiere tocar ningún nodo de n8n —
   es un paso manual de SQL post-import.
2. **Paciente P2 (`<tel-redactado>`) quedó sin respuesta.** Dueño decide si conviene
   contactarla o esperar a que reescriba (el próximo intento de alta ya no
   debería fallar).

## Decisiones abiertas

- Ninguna — el hallazgo no requiere cambio de diseño, solo el paso preventivo
  de punto 1 la próxima vez que se importen pacientes con id explícito.

## Próximo paso

- Dueño decide si contacta a Paciente P2. Sin cambios pendientes en n8n ni en la
  base más allá del recordatorio preventivo de punto 1.

---

# Handoff — 2026-09-10 (sesión retest + cierre — `ruteo-renegociacion-multiturno.md` retesteado end-to-end 8/8 y ARCHIVADO; de rebote se corrigió un bug del barrido `Vencer renegociaciones`)

## Contexto

Dueño: "retomemos el retest de `ruteo-renegociacion-multiturno.md`". La config ya
estaba aplicada y verificada por MCP (handoff del 09/09). Faltaba solo correr la
sección `## Verificación` (8 escenarios) por WhatsApp + SQL, cruzando con
`n8n_executions`. Se corrió todo, pasó, y se cerró el plan (notas + índice +
archivado).

## Hecho

### Retest — 8/8 ✅ (PROD, cliente 13 / `conversationId` 7, atajo SQL + semilla de apertura en `n8n_chat_histories`)

| # | Escenario | Evidencia |
|---|---|---|
| 1 | Multi-turno reagendo — 5 turnos, todos derivan; `Reagendar` → `resuelta` | ejec. 7790/7794/7798/7807/7812→Reneg; `Call 'Reagendar turno'` en 7813; fila 17 `resuelta`; turno 91 15/09→22/09 09:00, evento Calendar in-place. Verificado en 7794: `If` true, `AI Agent` normal NO corre |
| 2 | Cancelación e2e (doc 4) — el "sí" **deriva** → `Call 'Cancelar turno (renegociación)'` | 7828→7829 (1 sola confirmación), 7832→7833 (el "sí" deriva); wrapper `D13joDImr3hO0bnL` ejec. 7834 (1ª corrida real): `Cancelar turno` OK + `Cerrar renegociación (cancelada)`; turno 91 `cancelado`, fila 19 `cancelada` |
| 3 | Estado terminal corta el ruteo | ejec. 7818: fila `resuelta` → `Buscar renegociación activa` `{}` → `If` false → AI Agent normal; sin ejec. de `qaIjHARdOqVI2nIt` |
| 4 | Off-topic con fila `pendiente` → deriva igual + regla 9 | 7823 deriva; 7824 el agente deriva con cortesía, no llama tool; fila 18 sigue `pendiente` |
| 5 | Sin fila → Cerebro normal | ejec. 7777/7780/7783/7786 |
| 6 | `vencida` reciente → Cerebro normal + `notaRenegociacionVencida` | ejec. 7842: `Edit Fields` arma la nota, AI Agent normal ofrece agendar nuevo, no reagenda |
| 7 | Barrido 72 h → ruteo vuelve a normal | fila 23 `created_at` −73 h → barrido 7855 la pasa a `vencida` + cancela turno 90; ejec. 7858: `If` false, sin `Call 'Renegociación de turno'` |
| 8 | `validate_workflow` verde + 0 ejec. `error` en `5ap95dap1xBGUVTw` / `qaIjHARdOqVI2nIt` | ambos `valid: true`, 0 errores; todas las ejec. `success` |

### Cierre del plan (2026-09-10)

- **Notas de nodo** (`nodos/nodos-Renegociación de turno/`): `24-if-tiene-renegociacion-activa.md`
  reescrita (una sola condición `estado === 'pendiente'` + historial 08-11 → 09-08
  → 09-10); `25-call-renegociacion-de-turno-cerebro.md` actualizada (cuelga
  directo del `If`, gotcha del `nombre` con doble `=`, historial); **`27-marcar-renegociacion-como-notificada-eliminado.md` nueva** (registro del nodo borrado, existió 09-08 → 09-10).
- `index/index-Renegociación de turno.md`: tablas de condición actualizadas,
  sección de enrutamiento reescrita (multi-turno + corte por estado terminal),
  "Estado actual" e "Historial de cambios" al día.
- `project status/node-list-Renegociación de turno.md`: fila del nodo borrado +
  historial.
- **Plan archivado** en `Archivo/Renegociación de turno/planes/2026-09-10.md`
  (+ `-proceso.md`, con adenda del retest). Fuentes borradas de
  `today's plan/plan maestro de mejora/`. `_LEEME.md` actualizado (fila del plan
  → ✅ CERRADO Y ARCHIVADO).
- `futuras mejoras/horario-de-atencion-configurable.md`: hallazgo "el bot no
  distingue 'el dentista no está' de 'sin huecos'" (surgió en el escenario 5)
  anotado con causa + qué haría falta.

### De rebote — bug del barrido `Vencer renegociaciones` (`Lrwhqj6rgUkI7zDc`), corregido por Dueño

- Nodo `¿Tiene conversación?`: `If` con operador `boolean`/`notEmpty` +
  `typeValidation: strict` sobre `conversation_id`, que llega como string (`'7'`)
  → `NodeOperationError: Wrong type: '7' is a string but was expecting a boolean`.
  Nunca se había disparado: todas las filas de prueba previas tenían
  `conversation_id` NULL. La fila se marcaba `vencida` y el turno se cancelaba,
  pero el WhatsApp de aviso al paciente no salía (crash justo antes).
- **Dueño lo corrigió en la sesión**; rama del aviso confirmada funcionando
  (ejec. 7863 del barrido + 7865 de `Sincronizar turno con Calendar`; "llegó el
  mensaje").

## Pendiente

1. **Limpieza de datos de prueba** (Dueño, SQL Editor):
   `DELETE FROM renegociaciones_activas WHERE cliente_id = 13;` +
   `DELETE FROM n8n_chat_histories WHERE session_id = '7';`. **Turnos 90 y 91
   quedaron `cancelado`** — dejarlos así (restaurarlos a `confirmado` deja el
   `google_event_id` colgado y dispara la falsa alarma de Calendar).
2. **Retest de `renegociacion-vencida.md`** (2 tandas del propio archivo) y del
   **doc 4** (`4-cancelar-desde-renegociacion-pruebas.md`, casos 1-2): buena parte
   ya quedó cubierta de rebote hoy (cancelación e2e = escenario 2; `vencida` +
   barrido = escenarios 6-7). Incluir la verificación de la corrección del
   `¿Tiene conversación?`.
3. **Bugs menores registrados, sin apuro:**
   - `Call 'Renegociación de turno'` (Cerebro): mapeo de `nombre` con doble `=`
     → el sub-workflow recibe `=Dueño`. Cosmético. (nota 25)
   - `Sincronizar turno con Calendar` (`EiYAShjmkhLNSSpj`): trata `410 Gone` de
     Google como fallo y avisa por Telegram. Idempotencia deseable (`410`/`404`
     en el borrado = éxito).
   - `en_espera_primera_respuesta` (columna en `renegociaciones_activas`) y
     `notaRenegociacionPendiente` (interpolado en `prompt-cerebro.md`, llega
     siempre vacío) quedaron vestigiales — limpieza diferida a la próxima
     consolidación del prompt del Cerebro.
4. **Confirmación visual** de Dueño de que el evento de Calendar del turno 91 se
   borró en el escenario 2 (la cadena salió verde, pero no hay acceso directo al
   calendario por MCP).

## Decisiones abiertas

- Ninguna. El diseño (Opción B) ya estaba aprobado; el retest solo lo confirmó.

## Próximo paso

- Dueño limpia los datos de prueba y elige el siguiente tramo del plan maestro:
  retest de `renegociacion-vencida.md` / doc 4 (casi listo), o abrir el primer
  item de sistema del doc 2.

---

# Handoff — 2026-09-09 (sesión edición — `ruteo-renegociacion-multiturno.md` aplicado: config en n8n hecha por Dueño + verificada por MCP + docs de repo; falta SOLO el retest)

## Contexto

Dueño: "apliquemos los fixes dentro de la carpeta de plan maestro. el archivo
que tenemos que atacar es el ruteo-renegociación". Se ejecutó
`today's plan/plan maestro de mejora/ruteo-renegociacion-multiturno.md`
(Opción B): revierte la guardia de un solo pase de
`fix-enrutamiento-renegociacion.md` para que el agente de Renegociación maneje
la conversación completa mientras la fila esté `pendiente`, apoyándose en el
barrido de 72 h (`Vencer renegociaciones` `Lrwhqj6rgUkI7zDc`, ya activo).

## Hecho

### n8n — aplicado por Dueño, verificado por MCP (PROD `<N8N_HOST>`)

- **Cerebro (`5ap95dap1xBGUVTw`):**
  - `If: ¿tiene renegociación activa?` → **una sola condición**
    `={{ $json.estado === 'pendiente' }}` (Boolean · is true). La 2ª condición
    `en_espera_primera_respuesta === true` **eliminada**.
  - Nodo **`Marcar renegociación como notificada` borrado**. `If` salida `true` →
    **`Call 'Renegociación de turno'` directo**; salida `false` → `Edit Fields`
    (intacto). nodeCount 41 → 40.
  - Bonus (limpieza opcional del plan, también hecha): `Buscar renegociación
    activa` — `r.en_espera_primera_respuesta` sacado del `SELECT`. No queda
    ninguna referencia a esa columna en el flujo.
  - `Postgres Chat Memory` sin cambios: `sessionKey = {{ $json.conversationId.toString() }}`,
    `contextWindowLength: 15` — comparte sesión con Renegociación
    (`conversation_id`, ventana 25). Decisión 5 del plan confirmada.
  - `n8n_validate_workflow`: `valid: true`, **0 errores**, 0 conexiones
    inválidas, 38 expresiones OK. 16 warnings = ruido preexistente (community
    node "AI Agent" as tool ×14; `Filtrar cierre`/`Filtrar cierre1` fan-out ×2).
    Desapareció el falso positivo de `typeVersion 2.7` (era del nodo borrado).
- **Renegociación de turno (`qaIjHARdOqVI2nIt`):** System Message v7 **pegado por
  Dueño** — verificado por MCP: `## Reglas` ahora llega hasta la **9** (texto
  idéntico a la copia del repo), bloque `## Contexto de esta conversación`
  último. `n8n_validate_workflow`: `valid: true`, 0 errores (4 warnings
  preexistentes).

### Docs de repo actualizados

- `prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md` → **v7**:
  changelog + **regla 9** ("El paciente pide algo que no es este reagendo" →
  derivación con cortesía, sin resolverlo, sigue enfocada en el turno movido) +
  "Cuándo se actualiza" + título.
- `today's plan/fix-enrutamiento-renegociacion.md` → blockquote arriba: decisión
  1 (guardia de un solo pase) **superada**; decisión 2 (tools genéricas) sigue
  vigente; decisión 3 (`notaRenegociacionPendiente`) queda **vestigial** — con
  el ruteo nuevo, la rama `false` del `If` ya no ve filas `pendiente`.
- `today's plan/plan maestro de mejora/renegociacion-vencida.md` → "Retest —
  Parte B": casos 1‑3 reescritos (mientras `pendiente` **siempre** deriva; corta
  al pasar a terminal); nota en decisión 8 + en el spec del `If`; SQL de setup de
  los casos sin la columna `en_espera_primera_respuesta`.
- `today's plan/plan maestro de mejora/4-cancelar-desde-renegociacion-pruebas.md`
  → precondición nueva: casos 1‑2 son multi-turno y dependían de este cambio del
  `If` (ya aplicado). No había "nota de Opción C" que quitar.
- `_LEEME.md` + `ruteo-renegociacion-multiturno.md` "Próximos pasos" → estado.
- `AGENTS.md`: **sin cambios** (su fila del mapa ya describe el comportamiento
  nuevo, no el viejo).

## Pendiente

1. **Retest — el único bloqueante para cerrar.** Sección `## Verificación` de
   `today's plan/plan maestro de mejora/ruteo-renegociacion-multiturno.md` (8
   escenarios). Lo corre Dueño por WhatsApp + SQL en Supabase, cruzando con
   `n8n_executions` sobre `5ap95dap1xBGUVTw` y `qaIjHARdOqVI2nIt`. Instancia
   única PROD. Setup: turno de prueba futuro para dentista 9 + cliente de
   prueba + bloqueo con el script del dentista (o los bloques SQL por caso de
   "## Retest — Parte B" de `renegociacion-vencida.md`, cliente 13 / turno 91).
   Núcleo: (1) multi-turno reagendo — 2º y 3er mensaje **también** derivan;
   (2) multi-turno cancelación (doc 4 end-to-end) — el "sí" **deriva** y llega a
   `Call 'Cancelar turno (renegociación)'`; (3) estado terminal corta el ruteo;
   (4) fuera de tema con fila `pendiente` → regla 9 (cortesía, no agenda);
   (5) regresión sin fila; (6) `vencida` reciente → Cerebro normal;
   (7) `pendiente` > 72 h → el barrido la vence.
2. **Misma tanda:** desbloqueados el retest del doc 4
   (`4-cancelar-desde-renegociacion-pruebas.md`, casos 1‑2) y la Parte B de
   `renegociacion-vencida.md`.
3. **Con el retest OK** (pasos 6‑7 del plan): notas de nodo en
   `nodos/nodos-Renegociación de turno/` (el `If` modificado + registrar el nodo
   borrado), `index/index-Renegociación de turno.md`, estado en `_LEEME.md`;
   recién ahí archivar el plan en `Archivo/Renegociación de turno/planes/`.
4. **Menor, sin apuro:** dropear la columna `en_espera_primera_respuesta` de
   `renegociaciones_activas` (migración trivial; hoy queda vestigial).

## Decisiones abiertas

- Ninguna nueva. El diseño (Opción B, sin señal nueva, regla de prompt para el
  off-topic en vez de hand-back automático) ya estaba aprobado en el plan.

## Próximo paso

- Dueño corre el retest de `## Verificación` de `ruteo-renegociacion-multiturno.md`
  y cruza con `n8n_executions`. Con eso en verde, cierre del plan (notas + índice
  + archivar).

---

# Handoff — 2026-09-08 (sesión edición — aplicados los fixes A, B y D-Cerebro del plan maestro de mejora doc 1; Asesor v17 y Cerebro v30 escritos, sin pegar en n8n)

## Contexto

Dueño: "sigamos con la aplicación de los fixes pendientes en
`today's plan/plan maestro de mejora/`". El documento 1 (`1-fixes-de-prompt.md`)
tiene 4 fixes de texto de prompt: C + D(Renegociación) ya se habían aplicado con
el item K (Renegociación v5, misma fecha). Quedaban A (Asesor), B (Cerebro) y la
parte de D que toca el Cerebro. La decisión 2 del doc decía aplicarlos "cuando se
trabaje el área de cada uno"; Dueño pidió aplicarlos ya — se hizo, con nota
fechada en esa decisión (el riesgo que evitaba ya estaba materializado: las 2
copias arrastran varias versiones sin pegar).

## Hecho

- **`prompt-asesor-dentista.md` → v17 (fix A).** Pipeline 1 paso 3: cada línea de
  turno de la agenda propia pasa de `- HH:MM - nombre del paciente` a
  `- HH:MM - nombre del paciente - tratamiento`, formato idéntico al preview del
  pipeline 3 (v15). Verificado que "Consultar agenda propia" (`OiYh8KSPIoyxcnIX`)
  ya devuelve el nombre del tratamiento por turno
  (`nodos/nodos-Asesor dentista/05-call-consultar-agenda-propia.md`) — es solo
  texto de prompt, sin tocar tools. Changelog v17 + título.
- **`prompt-cerebro.md` → v30 (fixes B y D).**
  - **Fix B:** pipeline nuevo `### 9. Consultar mis turnos` después del pipeline
    8 (numerado 9, no intercalado, para no romper la trazabilidad del changelog).
    4 pasos: (1) llamar siempre a "Consultar mis turnos"; (2) respuesta vacía =
    "no tenés turnos", NUNCA error del sistema (guarda del lado del prompt); (3)
    si tiene, contarlos en texto corrido con fecha/hora/dentista, SIN día de la
    semana (el sub-workflow `SuvpnwCy2yUryDpF` todavía no devuelve `dia_semana`
    — pendiente en `fix-fechas-dia-semana.md` paso 3 + "Cambio 2"); (4) si
    después quiere cambiar/cancelar, seguir con pipeline 4 o 3. Línea agregada al
    `## Índice` y disparador agregado en `### 0. Ruteo`.
  - **Fix D:** frase de encuadre de cierre en `## Tono` ("Más allá de hacer de
    secretaria, estás orientada a que el turno quede agendado."), delante del
    bullet actual de "cuando tenga sentido, cerrá con una pregunta corta…", sin
    tocar ese texto ni las guardas de no sonar insistente / de manual /
    vendedora. Misma frase que Renegociación v5.
  - Changelog v30 + título.
- **Parity check** de los dos prompts: `## Índice` ↔ secciones OK (Cerebro suma
  "9. Consultar mis turnos"; Asesor sin cambios de estructura); numeración de
  pipelines intacta (Cerebro 0-9, Asesor 1-9); ninguna regla previa borrada; las
  referencias cruzadas del changelog ("pipeline 2 paso 3", etc.) siguen válidas;
  el bloque "Contexto de esta conversación" del Cerebro sigue último (caching).
- **Docs del plan actualizados:** `1-fixes-de-prompt.md` (tabla de decisión 2 +
  bullets de "Próximos pasos" paso 4 marcados ✅ APLICADO; nota fechada en
  decisión 2), `_LEEME.md` (fila del doc 1: los 4 fixes aplicados en las copias
  `.md`, ninguno en n8n), `fix-fechas-dia-semana.md` (paso 3: cross-ref a que el
  pipeline 9 del Cerebro depende de ese nodo Code).

## Pendiente

1. **Dueño pega en n8n (Testing primero):**
   - Cerebro v30 (arrastra v27 + v28 + v29 + palancas 1-3, todo lo pendiente del
     Cerebro).
   - Asesor v17 (arrastra v11-v16) — **sigue bloqueado por la infra de v15**
     (columnas `dias_atencion` en `clientes` + workflow "Consultar turnos
     afectados por bloqueo", plan `agenda-dentista-y-preview-afectados.md`).
2. **Fix B necesita el arreglo del sub-workflow `Consultar mis turnos`**
   (`SuvpnwCy2yUryDpF`): Code node `Calcular día de la semana` con la guarda
   `if (!$json.fecha)` → envelope `{ sin_turnos, mensaje }` ("Cambio 2" del
   handoff del 2026-09-06 + `fix-fechas-dia-semana.md` paso 3). Hasta entonces el
   pipeline 9 corre igual (la guarda del prompt cubre "sin turnos"), pero sin
   `dia_semana` en la respuesta.
3. **Retest (sección Verificación de `1-fixes-de-prompt.md`):**
   - A: como dentista, "qué tengo esta semana" → lista por día, cada turno con
     hora + paciente + tratamiento. Regresión: preview del pipeline 3 sin
     cambios.
   - B: como paciente, "¿cuándo tengo turno?" (sin pedir agendar/cancelar) → el
     bot llama a "Consultar mis turnos" y devuelve la lista en texto corrido;
     paciente sin turnos → responde natural, nunca "error del sistema".
     Regresión: "quiero cancelar/cambiar mi turno" siguen entrando a los
     pipelines 3 y 4.
   - D: flujo de agendado en el Cerebro → las respuestas intermedias tienden a
     cerrar empujando a agendar, sin repetir fórmula ni sonar forzado; un cierre
     real sigue sin pregunta.
   - Regresión general: `n8n_validate_workflow` sobre `5ap95dap1xBGUVTw` y
     `ATCmt3cnHKezcwZw` en verde; sin ejecuciones `status: error` nuevas.
4. Con el doc 1 cerrado del todo: falta que Dueño confirme los documentos 2
   (`2-revision-de-sistema.md`, registro de 8 items de sistema) y 3
   (`3-info-necesaria-del-dueno.md`, datos que faltan de los dentistas), y que
   priorice cuál item de sistema se abre primero como plan.

## Decisiones abiertas

- Ninguna nueva. El único punto de criterio (aplicar A/B/D-Cerebro ahora vs.
  esperar a abrir el plan de su área) lo decidió Dueño al pedir "sigamos con la
  aplicación de los fixes pendientes".

## Próximo paso

- Dueño pega Cerebro v30 en Testing (con lo demás pendiente del Cerebro) y corre
  el retest de B y D. Asesor v17 espera la infra de v15.

---

# Handoff — 2026-09-07 (sesión diseño + edición — palanca 4 del plan de optimización de tokens: recorte de contenido de los 3 prompts; evaluada la propuesta de Gemini y descartada; recorte real ~2-6 %, menor al objetivo)

## Contexto

Dueño consultó a Gemini por una "estructura nueva" para los prompts del Cerebro
y el Asesor, para cumplir la palanca 4 (diferida) del plan de optimización de
consumo de tokens (`.claude/plans/ya-est-puesto-el-shiny-candy.md` — enfoque
"Moderado", palancas 1-3 ya escritas en las copias `.md`, pendientes de pegar en
n8n).

## Hecho

- **Medición baseline** (System Message = texto tras el primer `---`, con
  `tiktoken` `o200k_base`): Cerebro ~7.688 tok, Asesor ~6.991 tok, Renegociación
  ~1.374 tok.
- **Evaluada la propuesta de Gemini** (blueprint `<role>` / `<intent_routing>` /
  `<action_protocols>` / …): **descartada**. Es la estructura híbrida actual
  (v19+) re-etiquetada con XML, y parte de una premisa falsa ("el modelo solo
  lee la sección que el mapa le manda" — un system prompt de n8n/OpenAI se manda
  entero siempre). Además genérica: menciona "DNI del paciente" (no se usa), un
  blueprint único para 2 agentes distintos, no cubre cascada ni renegociación.
- **Plan nuevo**: `today's plan/optimizacion-tokens-palanca-4.md` (+
  `-proceso.md`). Decisión de profundidad: **"Moderado"** (elegida por Dueño).
  Alcance: los 3 prompts.
- **Recorte aplicado en las 3 copias `.md`** (sin cambiar ninguna regla de
  negocio ni guardrail de grounding; checklist de paridad 1:1 hecho):
  - `prompt-cerebro.md` → **v28**: "Regla dura" de 3 párrafos a 4 invariantes;
    pipeline 4 pasos 1-2 referencian el pipeline 3; verificación de fechas del
    bloque variable movida a "Resolución de fechas ambiguas" (queda en el
    prefijo cacheado); poda de racional en pipeline 2 paso 4 y en "Tono";
    ejemplos del pipeline 8 de 4 a 2. **7.688 → 7.260 tok (−5,6 %)** + ~330 tok
    movidos de no-cacheado a cacheado.
  - `prompt-asesor-dentista.md` → **v16**: pipeline 5 paso 6 y pipeline 6 paso 6
    (texto idéntico) consolidados en un bloque referenciado dentro de "Regla
    dura"; "respuesta vacía ≠ error" (×3 en pipelines 1/2/3) a una invariante de
    "Regla dura" + pointers; "Regla dura" de 6 párrafos a invariantes numeradas.
    **6.991 → 6.843 tok (−2,1 %)**.
  - `prompt-renegociacion-turno.md` → **v4**: `TONO:`/`REGLAS:` a headers
    markdown (+ `## Identidad` / `## Seguridad`); ejemplos de la regla 7 de 4 a
    2; bloque variable (`Quién te escribe` / `Mensaje actual`) movido al final
    para habilitar el prompt caching. **1.374 → 1.312 tok (−4,5 %)**.
- **Verificación estructural**: headings, índice, numeración de pipelines (1-8 /
  1-9) y referencias cruzadas OK en los 3.

## Pendiente

1. **Decisión de Dueño**: el recorte "Moderado" dio ~2-6 %, no 15-25 %. Los
   prompts ya estaban ajustados desde la reorg v19/v4. Opciones: (a) aceptar
   esto + la mejora de caching y seguir; (b) pasar a "Agresivo" (reescribir la
   tabla "Resolución de fechas ambiguas", colapsar pipeline 2 del Cerebro y 3
   del Asesor, cortar más ejemplos → ~12-18 % con retest más pesado); (c)
   diferir (b) hasta ver el consumo real post-palancas 1-3.
2. **Checklist de paridad 1:1 formal** por prompt (tabla regla vieja → ubicación
   nueva) antes de que Dueño pegue — hecho de forma informal durante la edición,
   conviene dejarlo escrito.
3. **Dueño pega en n8n** (Testing primero): Cerebro v28 + Renegociación v4 junto
   con las palancas 1-3. **Asesor v16 espera** a que esté la infra de v15
   (columnas `dias_atencion` + workflow "Consultar turnos afectados por bloqueo",
   plan `agenda-dentista-y-preview-afectados.md`).
4. **Retest en Testing** (sección Verificación del plan): casos de grounding del
   Cerebro, "sin turnos" / "Jose" sin tilde / bloqueo de rango del Asesor,
   camino feliz de renegociación. Cruzar con `n8n_executions`.
5. Con el retest OK: notas de nodo + `index/`, actualizar memorias
   (`feedback_estructura_prompts_hibrida`, `project_reestructuracion_prompt_cerebro`),
   regularizar el plan padre huérfano a `today's plan/` y archivar.

## Decisiones abiertas

- Profundidad final del recorte (Moderado como está / Agresivo / diferir) —
  punto 1 de Pendiente.

## Próximo paso

- Dueño decide si el ~4 % + caching alcanza para esta etapa o si quiere el pase
  "Agresivo". Mientras tanto, Cerebro v28 y Renegociación v4 ya se pueden pegar
  con las palancas 1-3.

---

# Handoff — 2026-09-07 (sesión debugging + diseño — retest del bloqueo destapó 2 bugs del preview del pipeline 3 del Asesor Dentista; plan nuevo `agenda-dentista-y-preview-afectados.md` aprobado, prompt v15 escrito)

## Contexto

Dueño corrió el retest del bloqueo (haciéndose pasar por Dentista A, `dentista_id
9`, atiende martes/miércoles/jueves). Dos errores, los dos en el **preview** del
pipeline 3, antes de `Bloquear horario` (0 ejecuciones nuevas de ese workflow):

1. **El agente no conoce los días de atención del dentista** (ejec.
   `ATCmt3cnHKezcwZw` `7637`). Ante "la semana que viene no voy a atender"
   propuso bloquear "del lunes 14 al domingo 20" y preguntó por bloquear lunes y
   domingo — días en los que Dentista A no atiende.
2. **El preview cuenta mal los turnos afectados** (ejec. `7641`, `Consultar
   agenda propia` `7642`). Con el bloqueo terminando jueves 09:00, marcó como
   afectado el turno del jueves 17 10:00 (queda fuera). El agente arma esa lista
   a ojo desde `Consultar agenda propia`, que no tiene lógica de solapamiento.
   **La cascada real está bien** — `Bloquear horario` inserta una fila de
   `bloqueos_agenda` por día (jueves con `hora_fin=09:00`) y `Detectar turnos
   afectados` corre por día con `t.hora_inicio < hora_fin` → el turno de las
   10:00 no entra. El bug es solo el preview.

## Hecho

- **Diagnóstico completo** con `n8n_executions` + `n8n_get_workflow` (solo
  lectura, PROD). Detalle en
  `today's plan/agenda-dentista-y-preview-afectados-proceso.md`.
- **Plan nuevo aprobado: `today's plan/agenda-dentista-y-preview-afectados.md`
  (+ `-proceso.md`)** — enfoque A+B en los dos bugs (decidido con Dueño):
  - **Supabase:** columnas nuevas en `clientes`: `dias_atencion`,
    `hora_atencion_inicio`, `hora_atencion_fin` (decisión por AskUserQuestion:
    días **y** horario, y en `clientes` no en tabla nueva).
  - **Workflow nuevo `Consultar turnos afectados por bloqueo`** (solo lectura,
    3 nodos): misma query de solapamiento por día que `Detectar turnos
    afectados` pero sin efectos y aceptando el rango completo; envelope
    `{ cantidad, afectados }`.
  - **`Asesor dentista` (`ATCmt3cnHKezcwZw`):** nodo Postgres `Traer agenda del
    dentista` antes del `AI Agent` + tool nueva `Call 'Consultar turnos
    afectados por bloqueo'`.
  - **Prompt v15:** contexto con días/horario de atención; pipeline 3 paso 1
    (acotar el rango a días de atención); pasos 2-3 (preview con la herramienta
    nueva, no a ojo).
- **`prompt-asesor-dentista.md` → v15 escrito** (copia de referencia, sin pegar
  en n8n). Cambios: encabezado/changelog v15, bloque "Contexto de esta
  conversación" (+`dias_atencion`/`hora_atencion_inicio`/`hora_atencion_fin`),
  pipeline 3 pasos 1, 2, 3 y 7.
- **`futuras mejoras/horario-de-atencion-configurable.md`** actualizado: las
  columnas de `clientes` resuelven en parte su punto 1; queda pendiente wire de
  `Consultar disponibilidad` (`O0HPAy2gzbT3uveh`, `Calcular slots libres`) a
  esas columnas — fuera del alcance de este plan.

## Pendiente

Todo lo de "Próximos pasos" de
`today's plan/agenda-dentista-y-preview-afectados.md`:

1. **Supabase (Dueño):** migración de las 3 columnas + carga para las filas de
   dentista. Confirmar forma de `dias_atencion` (`smallint[]` ISO vs `text`).
2. **Workflow nuevo (Dueño, modo profesor):** `Consultar turnos afectados por
   bloqueo`, 3 nodos (SQL y Code en el plan).
3. **`Asesor dentista` (Dueño, modo profesor):** nodo `Traer agenda del
   dentista` + `Set` + tool nueva. `n8n_validate_workflow` en verde.
4. **Prompt (n8n):** pegar v15 en el System Message de `ATCmt3cnHKezcwZw`
   (Testing). Ojo: esto arrastra también v11+v12+v13+v14 si aún no se validó
   que quedaron — pero v14 sí se validó hoy por MCP (ver entrada de abajo).
5. **Retest** (Verificación del plan): semana completa → solo días de atención;
   corte parcial jueves 09:00 → el turno del jueves 10:00 NO figura afectado;
   confirmar → cascada solo para el turno del martes. Cruzar `n8n_executions`.
6. Con todo probado: notas de nodo + `index/`, y volver a
   `no-atiendo-ese-dia-cascada.md` para cerrar la cascada end-to-end.

## Decisiones abiertas

- Forma exacta de `dias_atencion` (`smallint[]` con ISO 1-7 vs `text`
  `'martes,miércoles,jueves'`) — se decide al implementar la migración; afecta
  solo la redacción de la línea de contexto del prompt.

## Próximo paso

- Dueño arranca por la migración de `clientes` (paso 1) o por el workflow nuevo
  (paso 2) — son independientes entre sí; el prompt v15 se pega último.

---

# Handoff — 2026-09-07 (sesión corta — retomado el pendiente opcional "sin turnos" del plan `no-atiendo-ese-dia-cascada.md`; `prompt-asesor-dentista.md` v14 escrito y pegado en n8n por Dueño, falta validar)

## Contexto

Dueño pidió retomar "el problema de Dentista A" (`today's plan/no-atiendo-ese-dia-cascada.md`
— aviso de ausencia que no disparaba bloqueo + cascada). El núcleo de ese plan ya
está aplicado (prompt v10 en n8n, `Bloquear horario` Riesgos A/B, sub-workflows
`Consultar agenda propia` / `Consultar bloqueos propios` con salida explícita).
Lo que quedaba sin hacer era un pendiente **opcional** anotado en el handoff del
2026-09-06 ("### Opcional (prompt) — mención del caso 'sin turnos'"): reforzar el
pipeline 1 del Asesor Dentista para que `sin_turnos: true` de "Consultar agenda
propia" no se lea como error del sistema. Dueño ya había decidido aplicarlo; sólo
faltaba escribirlo e implementarlo.

## Hecho

- **`prompt de agentes/asesor de dentista/prompt-asesor-dentista.md` → v14.**
  Pipeline 1 ("Consultar agenda propia") paso 2: se agregó el refuerzo de que
  `sin_turnos: true` (o lista vacía) es la respuesta normal cuando el dentista no
  tiene turnos futuros, NO un fallo técnico — mismo texto que la v11 ya le dio al
  pipeline 2 para `sin_bloqueos`. Encabezado + bloque de changelog v14 + título de
  la primera línea actualizados. Nada más cambia respecto de v13. El sub-workflow
  `Consultar agenda propia` (`OiYh8KSPIoyxcnIX`) ya devolvía
  `{ sin_turnos: true, mensaje }` desde el 06/09 (probado a nivel nodo con el
  registro de Dentista A, ejec. `7543`/`7544`).
- **Dueño pegó el System Message actualizado en `ATCmt3cnHKezcwZw`** (`AI Agent`
  de "Asesor dentista"). Según el plan, esa pegada arrastra también las v11 + v12
  + v13 que estaban pendientes juntas (v11 `sin_bloqueos` no es error → pipelines
  2 y 3; v12 `Buscar paciente por nombre` / `cantidad: 0` no es error → pipeline
  6; v13 bloque "Contexto de esta conversación" movido al final para habilitar el
  prompt caching de OpenAI).
- **`today's plan/no-atiendo-ese-dia-cascada.md`**, paso 2 de "Próximos pasos":
  estaba desactualizado (decía "✅ v10 en n8n"). Pasado a 🟡 parcial, con el
  detalle de v11 → v14 y la acción pendiente concreta.

## Pendiente

1. ✅ **Validado por MCP (2026-09-07, PROD `<N8N_HOST>`).** El
   System Message vivo del `AI Agent` de `ATCmt3cnHKezcwZw` tiene los 4 cambios
   (chequeo por marcadores, no comparación línea por línea): v14 en pipeline 1
   paso 2 (`sin_turnos`, textual), v11 en pipeline 2 paso 2 y pipeline 3 paso 4
   (`sin_bloqueos`), v12 en pipeline 6 pasos 1-3 (`cantidad` / `encontrados` /
   "ignora tildes" / `cantidad: 0` no es error), v13 con el bloque `## Contexto
   de esta conversación` movido al final + nota de prompt caching + línea del
   Índice. También los arrastres de v10 (columna Duración, `(19:30hs)`). La
   pegada quedó completa.
2. **Sin verificar todavía** (aparte del System Message): modelo del nodo
   (`gpt-5.6-terra` + `reasoningEffort: low`) y `contextWindowLength: 15` en
   `Postgres Chat Memory`; y la descripción nueva del nodo tool `Call 'Buscar
   paciente por nombre'` (otro pendiente de v12, texto en el handoff de abajo).
3. **Pruebas en Testing:**
   - Dentista **sin** turnos futuros (el registro de Dentista A `dentista_id 9`
     sirve) → el Asesor responde natural ("no tenés turnos…"), nunca "error del
     sistema". Cruzar con `n8n_executions`: `Consultar agenda propia`
     (`OiYh8KSPIoyxcnIX`) termina `success` con `{ sin_turnos: true, mensaje }` y
     el nodo tool del Asesor no queda en `error`.
   - Regresión: dentista **con** turnos → lista normal agrupada por día con
     `dia_semana`.
   - Si se aprovecha la misma tanda: caso "Jose" sin tilde + nombre inexistente
     (v12), y retest del bloqueo del martes con "Consultar bloqueos propios" en 0
     filas (v11).
4. Con v14 confirmada en Testing: seguir con el resto del plan
   `no-atiendo-ese-dia-cascada.md` (escenario del martes 15/09, retest end-to-end
   de la cascada, docs + archivar).

## Decisiones abiertas

- Ninguna. El cambio de v14 no tenía trade-off (Dueño ya había decidido aplicar
  el pendiente opcional; el texto replica el patrón ya validado para
  `sin_bloqueos`).

## Próximo paso

- System Message ya validado en vivo. Falta correr en Testing la prueba "dentista
  sin turnos futuros" (Asesor responde natural, nunca "error del sistema") y la
  regresión con turnos, cruzando con `n8n_executions` sobre `OiYh8KSPIoyxcnIX` y
  `ATCmt3cnHKezcwZw`.

---

# Handoff — 2026-09-07 (sesión debugging — "Asesor dentista" dijo "error del sistema" al buscar a "José"; causa doble diagnosticada, fixes 1 y 2 aplicados por Dueño, falta el fix 3 en n8n)

## Contexto

Dueño reportó: le dijo al "Asesor dentista" (gratuita) "agendame un turno para
Jose para el jueves" y el bot respondió *"No pude buscar a José por un error
del sistema"* — no "no lo encontré", sino un error de sistema.

## Diagnóstico (con `n8n_executions`, instancia única PROD `<N8N_HOST>`)

- **Ejec. 7615** (`Asesor dentista` `ATCmt3cnHKezcwZw`, 06/09 23:20 hora
  {{CIUDAD}}): input `chatInput: "agendame un turno para Jose\npara rl jueves"`.
  El nodo tool `Call 'Buscar paciente por nombre'` quedó en `status: error` con
  `"There was an error: \"The workflow did not return a response\""`. El `AI
  Agent` respondió *"No pude buscar a José por un error del sistema…"*. La
  ejecución global igual figura `success`.
- **Ejec. 7616** (`Buscar paciente por nombre` `Tg36zktXWXiLjkjT`): recibió
  `nombre_buscado: "Jose"`, el nodo `Execute a SQL query` corrió OK y devolvió
  **0 filas** (`itemsOutput: 0`). El sub-workflow terminó sin emitir ningún
  item.
- **Causa raíz doble:**
  1. **La query no ignora acentos.** `WHERE c.nombre ILIKE '%' || $1 || '%'` —
     `ILIKE` ignora mayúsculas pero NO tildes. "Jose" sin tilde no matchea
     "José". Verificado en Supabase: `'José' ILIKE '%Jose%'` → `false`. El
     paciente **sí existe** (`clientes` id 7, "Paciente P1", rol
     `cliente`; también id 17 "Juan José"). La extensión `unaccent` no estaba
     instalada.
  2. **"Sin resultados" se transformaba en "error del sistema".** El
     sub-workflow tenía solo 2 nodos (trigger + query), sin `alwaysOutputData`
     ni fallback. Con 0 filas no emitía nada → el nodo `toolWorkflow` del
     Asesor lanza "The workflow did not return a response" → el agente lo lee
     como fallo técnico. Mismo patrón exacto que el bug v11 de "Consultar
     bloqueos propios" (ejec. 7590/7607).

## Hecho

- **Fix 1 (SQL sin acentos) — aplicado por Dueño.** `CREATE EXTENSION unaccent`
  + la query de `Buscar paciente por nombre` ahora usa `unaccent(...)` en los
  dos lados.
- **Fix 2 pasos 1-2 (que "sin resultados" no sea un error) — aplicado por
  Dueño.** `alwaysOutputData` en el nodo Postgres + Code node que siempre
  devuelve `{ cantidad, encontrados }` (cantidad = nº de coincidencias,
  encontrados = lista, vacía si no hubo ninguna).
- **`prompt-asesor-dentista.md` → v12 (en la copia del proyecto, NO en n8n
  todavía):** nota de cabecera nueva + pipeline 6 pasos 1-3 reescritos para
  aclarar el formato `{ cantidad, encontrados }` y que `cantidad: 0` = "no hay
  ningún paciente con ese nombre", nunca un error técnico.

## Pendiente (todo lo hace Dueño en n8n)

1. **Fix 2 paso 3 — descripción del nodo `Call 'Buscar paciente por nombre'`**
   (campo *Description* del nodo `toolWorkflow` en `Asesor dentista`
   `ATCmt3cnHKezcwZw`). Texto nuevo a pegar:

   > Busca pacientes por nombre o nombre completo (coincidencia parcial, ignora
   > tildes y mayúsculas). Siempre responde con `cantidad` (número de
   > coincidencias) y `encontrados` (lista; cada ítem trae id, nombre,
   > nombre_completo, numero y ultima_fecha). `cantidad: 0` con `encontrados`
   > vacío significa que no hay ningún paciente con ese nombre en la base: es
   > una respuesta válida, NO un error ni un fallo de la herramienta — seguí el
   > pipeline avisando que no lo encontrás. Si `cantidad` es 1, seguí con ese
   > cliente_id. Si es mayor a 1, mostrale al dentista el nombre completo (o la
   > fecha de última consulta si falta) de cada uno y pedí que confirme cuál es.

2. **Fix 2 paso 3 — System Message del `AI Agent` de `Asesor dentista`:** pegar
   `prompt-asesor-dentista.md` v12 (Testing primero). El cambio de contenido vs.
   v11 es solo la cabecera + el pipeline 6 pasos 1-3.
3. **Confirmar el shape real del Code node.** El texto de v12 y de la
   descripción asume que el Code node devuelve `{ cantidad, encontrados }`. Si
   Dueño le puso otros nombres de campo (o el patrón `sin_resultados: true` +
   `mensaje` como en "Consultar bloqueos propios"), hay que reajustar las tres
   piezas.
4. **Probar en Testing:** (a) "agendame un turno para Jose" sin tilde → ahora
   encuentra a José (id 7); (b) un nombre inexistente → el agente dice "no lo
   encontré", nunca "error del sistema"; cruzar con `n8n_executions` que
   `Buscar paciente por nombre` termina `success` con `cantidad: 0` y que el
   nodo tool del Asesor ya no queda en `error`.
5. Con el fix confirmado en prod: si algún día se documenta
   `Tg36zktXWXiLjkjT` a nivel nodo, dejar anotado el caso borde.

## Decisiones abiertas

- Ninguna. El enfoque (item explícito `{ cantidad, encontrados }` en vez de
  salida vacía) es el mismo ya validado con Dueño para "Consultar bloqueos
  propios" y "Consultar agenda propia".

## Próximo paso

- Dueño pega la descripción nueva del nodo + el prompt v12 en Testing, corre
  las 2 pruebas del punto 4 y cruza contra `n8n_executions`.

---

# Handoff — 2026-09-06 (sesión corta — Dueño pidió que Claude aplique los planes solo mientras duerme; checkpoints + relevamiento de bloqueos)

## Contexto de la sesión

Dueño, sin acceso a n8n (no está en casa), pidió por voz: (1) habilitar que
Claude pueda editar workflows por MCP, (2) que Claude aplique y valide los
planes solo mientras él duerme, (3) que antes de tocar cualquier workflow
guarde su JSON como checkpoint en una carpeta nueva.

## Hecho

- Creada carpeta **`flujos afectados/`** con `_LEEME.md` +
  `checkpoint-2026-09-06/manifiesto.md`: IDs, `versionId` actual y nodos que
  cada plan tocaría, de los 6 workflows afectados (`pysarHA4RAN2DVit`,
  `ATCmt3cnHKezcwZw`, `qaIjHARdOqVI2nIt`, `QQNHlE4sFH5Lt74l`,
  `5ap95dap1xBGUVTw`, `PG4C3sSwatVgIMjx`). **Todavía sin export JSON completo**
  — se toma en la sesión donde se vaya a editar.
- Leídos por MCP (solo lectura) los 6 workflows. Confirmado que los 2 cambios
  del plan `no-atiendo-ese-dia-cascada.md` en `Bloquear horario` (nodo `Set`
  "Bloqueo ya existente" + `onError: continueRegularOutput`) **ya están
  aplicados** en la versión viva.
- **Escrito `project status/inventario-flujos-2026-09-06.md`** — mapa de los
  24 workflows activos con rol + estado de documentación (opción 1 de Dueño,
  "registrar flujos pendientes"). Deuda: 10 workflows sin documentar (el más
  grave: **Recepción anterior**, 32 nodos, la entrada, cero notas), 6
  parciales (Cerebro 1/40), 6 completos. Incluye orden sugerido y una
  decisión pendiente (¿carpeta de docs por workflow o por iniciativa?). El
  inventario es el mapa, **no** las notas de nodo — eso es una pasada aparte
  y conviene acordar alcance antes.
- **Escrito `evaluacion-arquitectura-2026-09-06.md`** (raíz) — a pedido de
  Dueño: evaluación del rumbo del proyecto con research web. Veredicto corto:
  lo estructural está bien (sub-workflows, Supabase, voz rioplatense = no
  tocar); los 3 dolores reales son (1) modelo 100% conversacional obliga al
  LLM a fechas/grounding → considerar link de autogestión para elegir slot,
  (2) falta entorno DEV (des-diferir), (3) verificar si el transporte de
  WhatsApp bajo Chatwoot es oficial (Cloud API) o no (Baileys/Evolution →
  riesgo de ban permanente). Tabla de riesgos priorizados + recomendaciones
  en el doc. **Nada decidido**, es para que Dueño lo lea.
- **Dos incógnitas de los planes pendientes, resueltas para adelantar la
  sesión hands-on:**
  1. `latest.md` (bug de grounding de duración custom): **no se puede
     investigar** — n8n purgó las ejecuciones (retiene ~2 semanas; el test
     fue antes del 22/08). `lY33QUWMDnhzyZMX` "Reagendar turno (dentista)"
     tiene **0 ejecuciones retenidas**. Hay que re-correr el escenario para
     diagnosticar el "error puntual que hace fallar el tool call".
  2. `fix-enrutamiento-renegociacion.md` y `renegociacion-vencida.md` Parte B
     dejan abierto "confirmar en modo profesor dónde interpolar la nota".
     **Resuelto leyendo el workflow**: el `AI Agent` del Cerebro
     (`5ap95dap1xBGUVTw`) siempre está aguas abajo de `Edit Fields` (la rama
     `false` de `If: ¿tiene renegociación activa?` → `Edit Fields` → `AI
     Agent`), así que ambas notas pueden referenciar
     `$('Edit Fields').item.json.notaRenegociacion*` sin problema. Punto de
     interpolación: dentro del `systemMessage`, sección `## Contexto de esta
     conversación`, justo después de la línea `Fecha y hora actual:` (que ya
     usa `contextoTemporal`). El `AI Agent(reintento)` es otra copia pero la
     cadena de reintento está desconectada en prod — no aplica.

## Por qué NO se aplicó nada (y no se puede autónomo esta noche)

1. **Habilitar edición necesita reiniciar Claude Code.** El `DISABLED_TOOLS`
   de `.mcp.json` (que bloquea `n8n_create_workflow` /
   `n8n_update_partial_workflow` / etc.) se lee al arrancar la sesión. Editar
   el archivo no cambia nada hasta un reinicio, que Claude no puede hacer
   solo. **`.mcp.json` se dejó SIN tocar** a propósito — es una capacidad de
   escritura permanente sobre PROD, se decide con Dueño despierto.
2. **Claude no corre entre mensajes.** No hay modo autónomo/daemon; sin un
   `/loop` andando no hay trabajo "mientras dormís".
3. **Los dos planes están bloqueados en cosas que solo hace Dueño:**
   - `renegociacion-vencida.md`: migración en Supabase (`estado='vencida'` +
     columna `conversation_id`). El MCP de Supabase está `--read-only` y
     además no conectó. Todo el plan depende de esto.
   - `no-atiendo-ese-dia-cascada.md`: rebasar fechas de los turnos de prueba
     (escrituras a Supabase) + retest mandando WhatsApp real como Dentista A.
   - Lo único aplicable por MCP sin depender de Dueño: pegar el prompt v10 en
     el `AI Agent` de `Asesor dentista` — y aun así el plan pide probarlo.

## Pendiente (sin cambios respecto al handoff del 2026-09-05, abajo)

1. `no-atiendo-ese-dia-cascada.md` desde el paso 4.
2. `renegociacion-vencida.md` desde el paso 1 (migración).

## Próximo paso

- Dueño decide si quiere habilitar la escritura por MCP (con qué alcance) y,
  si sí, edita `.mcp.json` / reinicia. Antes de aplicar nada: tomar el export
  JSON completo de los workflows a tocar en `flujos afectados/`.

---

# Handoff — 2026-09-06 (sesión debugging — crash de "Consultar agenda propia" cuando el dentista no tiene turnos; fix aplicado y publicado en n8n, faltan pruebas reales + el gemelo en "Consultar mis turnos")

## Hecho hoy

- **Diagnóstico del error que reportó Dentista B del 26/08.** Reconstruido con
  `n8n_executions` (instancia única PROD `<N8N_HOST>`):
  - Ejecuciones **6872, 6873, 6878** de `Consultar agenda propia`
    (`OiYh8KSPIoyxcnIX`), las 3 con `dentista_id: 10` (Dentista B), 26/08
    ~21:41–21:42 hora Argentina (27/08 00:41–00:42 UTC). Son el `AI Agent` de
    "Asesor dentista" reintentando la misma tool 3× porque falla siempre.
  - Error: `RangeError: Invalid time value` en el nodo `Code in JavaScript`,
    línea 2.
  - **Causa raíz:** el nodo Postgres `Turnos agendados del dentista` tiene
    `alwaysOutputData: true`. Dentista B no tiene turnos `confirmado` a futuro →
    la query devuelve 0 filas → n8n igual emite 1 item vacío `{ json: {} }` →
    el Code node (`runOnceForEachItem`) corre `new Date($json.fecha)` con
    `fecha === undefined` → `Invalid Date` → `Intl.DateTimeFormat().format()`
    tira el `RangeError`. El caso "agenda vacía" nunca se contempló cuando se
    agregó ese Code node el 17/08.
- **Gemelo latente detectado:** `Consultar mis turnos` (`SuvpnwCy2yUryDpF`,
  lado paciente) tiene el mismo Postgres con `alwaysOutputData: true` y el plan
  `fix-fechas-dia-semana.md` paso 3 iba a agregarle un Code node con el mismo
  `new Date($json.fecha)` — habría reintroducido el mismo crash del lado
  paciente. Dueño pidió cubrir los dos flujos.
- **Enfoque (opción A, elegida por Dueño):** cuando el resultado viene vacío,
  la tool devuelve explícitamente `{ sin_turnos: true, mensaje: '...' }` en vez
  de romper. No se toca la query ni el `alwaysOutputData` (es justo lo que
  permite que el Code node llegue a emitir el mensaje de "sin turnos"). El
  detalle completo (cambios de nodo exactos + verificación) estaba en un plan
  de plan-mode fuera del repo — quedó plegado acá abajo en "## Detalle del
  fix". El archivo `.claude/plans/todale-con-ese-contexto-distributed-pony.md`
  ya no es fuente de verdad y se puede borrar.
- **`today's plan/fix-fechas-dia-semana.md` actualizado:** el snippet del nodo
  Code de `Consultar mis turnos` (paso 3 + sección de nodos) ahora ya trae la
  guarda `if (!$json.fecha)`, para no aplicar la versión que crashea.
- **Dueño aplicó y publicó el cambio en n8n** (06/09). Validado por MCP en
  vivo: el nodo `Code in JavaScript` de `OiYh8KSPIoyxcnIX` ya trae la guarda
  exacta (devuelve `{ sin_turnos: true, mensaje: 'El dentista no tiene turnos
  confirmados a futuro.' }`), `alwaysOutputData` intacto, mode sigue en *Run
  Once for Each Item*; `n8n_validate_workflow` 0 errores / 0 warnings.
  **Todavía sin ejecución nueva** desde el publish — la última corrida es la
  7066 del 27/08 (código viejo, camino feliz).
- **Prueba real agregada a `today's plan/pruebas-restantes.md`** → sección "Del
  fix crash de Consultar agenda propia sin turnos (debugging 2026-09-06)":
  caso agenda vacía + regresión camino feliz + lado paciente (condicionado a
  `fix-fechas-dia-semana.md` paso 3).

## Detalle del fix (plegado del plan de plan-mode, 2026-09-06)

Diagnóstico y causa raíz: ver "Hecho hoy" arriba. Acá quedan los cambios de
nodo exactos y la verificación, para no depender de un archivo externo al repo.

### Cambio 1 — `Consultar agenda propia` (`OiYh8KSPIoyxcnIX`), nodo `Code in JavaScript` — ✅ APLICADO Y PUBLICADO (06/09)

Pestaña Parameters → campo JavaScript Code. Lo nuevo es solo el bloque
`if (!$json.fecha)` al principio; el resto queda igual. Mode del nodo sigue en
**Run Once for Each Item**.

```js
// Caso agenda vacía: el nodo Postgres tiene alwaysOutputData, así que cuando
// no hay turnos igual llega 1 item pero sin ningún campo. Sin esta guarda,
// new Date(undefined) tira "RangeError: Invalid time value".
if (!$json.fecha) {
  return {
    json: {
      sin_turnos: true,
      mensaje: 'El dentista no tiene turnos confirmados a futuro.'
    }
  };
}

const fecha = new Date($json.fecha);
const dia_semana = new Intl.DateTimeFormat('es-AR', { weekday: 'long', timeZone: 'UTC' }).format(fecha);

return {
  json: {
    ...$json,
    dia_semana
  }
};
```

### Cambio 2 — `Consultar mis turnos` (`SuvpnwCy2yUryDpF`), nodo Code nuevo — ⬜ PENDIENTE

Va junto con `today's plan/fix-fechas-dia-semana.md` paso 3 (agregar el nodo
Code `Calcular día de la semana` entre `Turnos agendados del paciente` y la
salida del sub-workflow), **no por separado**. Cuando se agregue, usar esta
versión con la guarda — no la del plan original sin guarda:

```js
if (!$json.fecha) {
  return {
    json: {
      sin_turnos: true,
      mensaje: 'No tenés turnos confirmados a futuro.'
    }
  };
}

const fecha = new Date($json.fecha);
const dia_semana = new Intl.DateTimeFormat('es-AR', { weekday: 'long', timeZone: 'UTC' }).format(fecha);

return {
  json: {
    ...$json,
    dia_semana
  }
};
```

- Mensaje en segunda persona: acá quien lee la respuesta es el paciente sobre
  sus propios turnos.
- `timeZone: 'UTC'` correcto igual que en el otro flujo: `fecha` viene de
  Postgres como ISO con `Z`.
- Verificado por MCP el 06/09 ~21:55 UTC: el workflow vivo sigue con solo 2
  nodos (trigger → `Turnos agendados del paciente`), sin Code node. Sin aplicar.

### Los otros dos "Consultar…" — no se tocan

- **`Consultar disponibilidad` (`O0HPAy2gzbT3uveh`)** — no afectado. Su Code
  node (`Calcular slots libres`) lee `fecha` del input del trigger (siempre
  presente), no de una fila de Postgres, y maneja bien la lista vacía de
  turnos ocupados (`[].map(...)`).
- **`Consultar bloqueos propios` (`939oGHOgnuYil45K`)** — 2 nodos, sin Code y
  sin `alwaysOutputData`: con 0 bloqueos devuelve 0 items, no crashea. Una
  señal explícita "sin bloqueos" por consistencia sería un cambio aparte y
  opcional, fuera de este fix.

### Opcional (prompt) — mención del caso "sin turnos"

`prompt-asesor-dentista.md` (v10, `AI Agent` de `ATCmt3cnHKezcwZw`) no
necesita cambios obligatorios: con `{ sin_turnos: true, mensaje: ... }` el
modelo ya responde natural. Si se quiere blindar, una línea en el pipeline 1
("Consultar agenda propia"): si la tool devuelve `sin_turnos`, comunicar ese
`mensaje` tal cual y no listar nada. Decisión menor, no bloquea.

### Verificación (instancia única PROD `<N8N_HOST>`)

1. **Caso que falló:** como dentista sin turnos futuros (Dentista B
   `dentista_id 10`, o cualquiera con agenda vacía), preguntar al "Asesor
   dentista" por la propia agenda. Confirmar con `n8n_executions` que la
   última ejecución de `OiYh8KSPIoyxcnIX` quedó en **success** y que el nodo
   `Code in JavaScript` devolvió `{ sin_turnos: true, mensaje: ... }`.
   → ✅ hecho el 06/09 (ejec. 7543 del "Asesor dentista" + 7544 de
   `OiYh8KSPIoyxcnIX`, ambas success — ver `pruebas-restantes.md`).
2. **Regresión camino feliz:** como dentista **con** turnos futuros, misma
   pregunta → la tool devuelve la lista completa con `dia_semana` en cada
   fila. ⬜
3. **Lado paciente (cuando se aplique el Cambio 2):** paciente sin turnos →
   `Consultar mis turnos` termina en success con `{ sin_turnos: true, ... }`;
   paciente con turnos → lista con `dia_semana`. Cruzar con `n8n_executions`
   sobre `SuvpnwCy2yUryDpF`. ⬜
4. Revisar que no aparezcan nuevas ejecuciones `status: error` en ninguno de
   los dos workflows. ⬜ (al 06/09 ~21:55 UTC: ninguna nueva en
   `OiYh8KSPIoyxcnIX`.)

## Pendiente

1. ✅ **`Consultar agenda propia` (`OiYh8KSPIoyxcnIX`) — aplicado y publicado**
   por Dueño el 06/09, validado por MCP (ver "Hecho hoy").
   - Falta el mismo guard en `Consultar mis turnos` (`SuvpnwCy2yUryDpF`): va
     cuando se retome `fix-fechas-dia-semana.md` paso 3, no por separado.
2. **Prueba real pendiente** (anotada en `today's plan/pruebas-restantes.md`):
   dentista sin turnos futuros → conversación con "Asesor dentista" → la
   ejecución nueva de `OiYh8KSPIoyxcnIX` queda en `success` y el Code node
   devuelve `{ sin_turnos: true, ... }`; regresión con dentista que sí tiene
   turnos → lista completa con `dia_semana`; sin nuevas ejecuciones
   `status: error`. Dueño la corre cuando entre a ese plan de pruebas.
3. Con el fix confirmado en producción: marcar este hallazgo como resuelto acá
   en el handoff. Si en algún momento se documenta `OiYh8KSPIoyxcnIX` a nivel
   nodo, dejar anotado el caso borde.

## Decisiones abiertas

- Ninguna sin resolver. El único trade-off (qué recibe el agente con la agenda
  vacía: respuesta vacía vs. item explícito) se cerró con Dueño → item
  explícito con `mensaje`. La mención del caso `sin_turnos` en
  `prompt-asesor-dentista.md` quedó como opcional, no bloqueante.

## Próximo paso

- Dueño corre la prueba por WhatsApp del fix (dentista sin turnos futuros)
  cuando entre a `today's plan/pruebas-restantes.md`, y cruza la ejecución
  nueva de `OiYh8KSPIoyxcnIX` contra `n8n_executions`.

---

# Handoff — 2026-09-05 (sesión debugging + diseño — `Bloquear horario` Riesgos A y B cerrados; plan nuevo `renegociacion-vencida.md` escrito y aprobado)

## Hecho hoy

- Retomado el problema de Dentista A del 27/08 (aviso "el martes no atiendo" no
  disparó bloqueo + cascada). Dueño confirmó que **ya pegó en n8n** el System
  Message v10 de "Asesor dentista" (`ATCmt3cnHKezcwZw`) y v3 de "Renegociación
  de turno" (`qaIjHARdOqVI2nIt`). Cerebro no se tocó. → los pendientes 1 del
  handoff anterior quedan cerrados.
- **`Bloquear horario` (`pysarHA4RAN2DVit`) — paso 3 de
  `today's plan/no-atiendo-ese-dia-cascada.md` cerrado** (modo profesor,
  verificado contra el workflow real con el MCP):
  - Nodo `Set` **`Bloqueo ya existente`** (`ya_bloqueado: true` + Include
    Other Input Fields, sin salida) colgado de la salida `true` de `If: ¿Hay
    bloqueo existente?` — cierra el **Riesgo A** (rama `true` estaba vacía y
    sin salida: cualquier solapamiento abortaba el workflow sin devolver
    nada).
  - `Crear evento bloque en google calendar` → **`On Error: Continue (using
    regular output)`** (`onError: continueRegularOutput`) — **Riesgo B** (si
    Calendar tira 400, la cascada igual arranca). Dueño lo dejó primero por
    error en `continueErrorOutput` (salida de error sin conectar → mismo
    Riesgo B); corregido.
  - `n8n_validate_workflow`: 0 errores, 0 warnings.
  - `no-atiendo-ese-dia-cascada.md` actualizado: paso 3 marcado ✅; **paso 5
    reescrito** — las fechas del plan (martes 1/09, turnos 88/89, bloqueos
    `id=38..41`) ya pasaron; el retest hay que rebasarlo a una fecha futura.
    Dueño va a crear los turnos de prueba como cliente y el bloqueo
    haciéndose pasar por Dentista A (script propio).
- **Plan nuevo escrito y aprobado: `today's plan/renegociacion-vencida.md`
  (+ `-proceso.md`)** — "Vencimiento automático de renegociaciones
  abandonadas". Tapa el hueco que Fase 3 dejó a propósito: una
  `renegociaciones_activas` fila `pendiente` que nunca cierra si el paciente
  no contesta o rechaza todo (secuestra sus mensajes para siempre, deja el
  turno `confirmado` en un día bloqueado, nadie se entera). Diseño:
  - **Parte A (núcleo, sin dependencias):** migración (`vencida` en el CHECK
    de `renegociaciones_activas` + columna `conversation_id`); workflow nuevo
    **"Vencer renegociaciones"** (`Schedule Trigger` cada hora → SELECT de
    `pendiente` con `now() - created_at > 72h` **o** turno ya pasado → `Loop`
    → marca `vencida` → `Call 'Cancelar turno'` (`PG4C3sSwatVgIMjx`, ya borra
    el evento de Calendar) → WhatsApp de cierre al paciente + fila en
    `mensajes_historial`); nodo nuevo `Guardar conversation_id en
    renegociación` en "Detectar turnos afectados" (`QQNHlE4sFH5Lt74l`);
    aclaración del plazo en el mensaje de apertura de
    `prompt-renegociacion-turno.md`.
  - **Parte B (coordina con `fix-enrutamiento-renegociacion.md` — tocan los
    mismos 3 nodos):** `Buscar renegociación activa` / `If` / `Edit Fields`
    del Cerebro + regla en `prompt-cerebro.md`, para que cuando el paciente
    vuelva después del vencimiento el bot normal reconozca que el turno quedó
    cancelado y ofrezca uno nuevo (comparten memoria de conversación, mismo
    `sessionKey` = conversation_id).
  - Decisión clave de Dueño: el plazo de **72 h es fijo desde `created_at`**,
    **no** se reinicia con cada respuesta del paciente. Sin derivación a
    humano / etiqueta / Telegram en v1 (se vence y el paciente vuelve al
    circuito normal).

## Pendiente

1. **`today's plan/no-atiendo-ese-dia-cascada.md` desde el paso 4:**
   dependencia `fix-enrutamiento-renegociacion.md` (o dejar
   `renegociaciones_activas` limpia — hoy está en 0 filas — y asumir el
   riesgo); rebasar el escenario del retest a fecha futura; retest
   end-to-end guiado; después notas de nodo (`Bloquear horario` + el `Set`
   nuevo) / `index` / `Acciones esperadas` y archivar.
2. **`today's plan/renegociacion-vencida.md` desde el paso 1:** migración en
   Supabase (Dueño), después modo profesor (nodo de "Detectar turnos
   afectados", prompt de apertura, workflow "Vencer renegociaciones" — dejarlo
   inactivo hasta la prueba), y la Parte B coordinada con `fix-enrutamiento`.

## Decisiones abiertas

- Ninguna nueva sin resolver. Las 4 preguntas de diseño de
  `renegociacion-vencida.md` (agresividad del barrido → 72 h fijas; aviso al
  paciente → sí; turno huérfano → cancelar reutilizando "Cancelar turno";
  vuelta tardía → nota de contexto) se cerraron con Dueño en esta sesión.

## Próximo paso

- A elección de Dueño: cerrar el retest de `no-atiendo-ese-dia-cascada.md`, o
  arrancar la migración de `renegociacion-vencida.md`.

---

# Handoff — 2026-09-05 (sesión sincronización de prompts — auditoría de las 3 copias de prompt vs. n8n; Asesor Dentista unificado en v10, falta pegar en n8n)

## Hecho hoy

- **Auditoría de las 3 copias de prompt de agente contra el System Message
  real en n8n** (MCP n8n ✅ PROD `<N8N_HOST>`; Supabase ❌
  timeout; nodos `AI Agent` leídos con `n8n_get_workflow` mode `filtered`):
  - **Cerebro del agente** (`5ap95dap1xBGUVTw`): vivo en n8n = **v26**,
    idéntico a la copia del proyecto. El handoff del 23/08 que decía "falta
    pegar v26" quedó desactualizado — ya está pegado (horario 8:30–19:30 en
    "Datos de la clínica"/"Resolución de fechas ambiguas"/"Ejemplos de
    estilo", y la línea de "a las 18:30 hay algo?" en pipeline 2 paso 2,
    presentes en vivo). **Nada que hacer.** Falta que Dueño confirme si llegó
    a probar el caso de las 18:30 en Testing (sin registrar).
  - **Renegociación de turno** (`qaIjHARdOqVI2nIt`): vivo en n8n = **v2**. La
    copia del proyecto (v3) es un superconjunto limpio — solo agrega el
    párrafo de guardrail anti prompt-injection; en n8n no hay nada propio que
    se pierda (el `SSos` del arranque es un typo, no contenido). → Pegar la v3
    tal cual (líneas 65→fin del archivo). Sin unificación necesaria.
  - **Asesor Dentista** (`ATCmt3cnHKezcwZw`): **divergencia en las dos
    direcciones.** La copia del proyecto estaba 4 versiones adelante (v6
    seguridad, v7 "Resolución de fechas ambiguas" + regla día-semana/fecha, v8
    explicar bloqueo propio, v9 "no atiendo ese día" → cascada) y a la vez
    ATRÁS: el prompt vivo en n8n tenía, editado directo ahí y nunca vuelto a
    la copia, (a) un párrafo en "Regla dura" sobre cómo leer la duración real
    del turno de los `slots`, (b) columna `Duración` en la tabla de
    tratamientos + intro largo, (c) un ejemplo concreto de confirmación de
    rango en el pipeline 3.
- **Asesor Dentista unificado → v10** en `prompt de agentes/asesor de
  dentista/prompt-asesor-dentista.md` (changelog v10 con el detalle de qué
  vino de cada lado). Se juntó todo lo de la v9 + los 3 agregados que estaban
  solo en n8n. Único cambio de contenido más allá del merge: `(18hs)` →
  `(19:30hs)` en "Resolución de fechas ambiguas" (dato viejo; el horario real
  8:30–19:30 ya está confirmado en prod y en `prompt-cerebro.md` v26).
  Estructura revalidada (índice ↔ secciones, sin duplicados).
- **`today's plan/no-atiendo-ese-dia-cascada.md`**: pasos 1 y 2 de "Próximos
  pasos" actualizados de v9 → v10.
- Se dejaron 2 `.txt` con el System Message limpio (sin encabezado de
  changelog) en el scratchpad de la sesión y se enviaron al chat, pero la
  fuente de verdad es el `.md` del proyecto: Asesor desde `## Índice`
  (línea 200) al final; Renegociación desde `Sos la secretaria de Dentech…`
  (línea 65) al final.

## Pendiente

1. **Dueño pega en n8n (Testing primero):**
   - System Message **v10** en `AI Agent` de "Asesor dentista"
     (`ATCmt3cnHKezcwZw`).
   - System Message **v3** en `AI Agent` de "Renegociación de turno"
     (`qaIjHARdOqVI2nIt`) — corrigiendo el `SSos` → `Sos` del arranque.
   - Cerebro NO se toca.
2. Retomar `today's plan/no-atiendo-ese-dia-cascada.md` desde el paso 3: los 2
   ajustes de `Bloquear horario` (`pysarHA4RAN2DVit`, Riesgos A y B),
   dependencia `fix-enrutamiento-renegociacion.md`, preparar `bloqueos_agenda
   id=38`, y el retest end-to-end.
3. Confirmar con Dueño si el caso 18:30 del Cerebro v26 se probó en Testing.

## Decisiones abiertas

- Ninguna nueva. La unificación no tenía trade-off — se conservó todo de ambos
  lados y el único cambio de contenido (`18hs`→`19:30hs`) es una corrección de
  dato, no una decisión.

## Próximo paso

- Dueño pega v10 (Asesor) y v3 (Renegociación) en Testing y avisa. Después se
  sigue con los ajustes de `Bloquear horario` del plan
  `no-atiendo-ese-dia-cascada.md`.

---

# Handoff — 2026-09-03 (sesión debugging + diseño — prueba de Dentista A del 27/08 "no atiendo el martes" no disparó el bloqueo/cascada; prompt-asesor-dentista.md v9 escrito + plan `no-atiendo-ese-dia-cascada.md`, falta aplicar en n8n)

## Hecho hoy

- **Diagnóstico de la prueba fallida de Dentista A (27/08 ~20:00, `conversationId
  9`).** Reconstruido con `n8n_executions` (instancia única PROD
  `<N8N_HOST>`) + Supabase:
  - exec 7064/7065: Dentista A (audio) — *"el martes de la semana que viene no voy
    a atender. Si me podés mover la consulta para otros días en otros
    horarios."* → el `AI Agent` de "Asesor dentista" lo tomó como **pipeline 5**
    (reagendo manual), llamó a `Consultar agenda propia`, listó turno 88 (José
    08:30 Limpieza) y turno 89 (Dueño 10:00 Limpieza) del martes 1/09 y
    preguntó cuál mover.
  - exec 7070/7071: Dentista A pidió mover el de Dueño al jueves 3/09 10:30 →
    "no hay disponibilidad" (el 3/09 son sus vacaciones, `bloqueos_agenda
    id=40`), sin explicar el motivo. Dentista A cortó.
  - **`Bloquear horario`, `Detectar turnos afectados`, `Renegociación de
    turno`, `Reagendar turno (dentista)`: 0 ejecuciones el 27/08.**
    `bloqueos_agenda` sin filas nuevas; turnos 88/89 siguen `confirmado`;
    `renegociaciones_activas` vacía.
- **Causa raíz:** la cascada de renegociación (probada en prod el 2026-08-11)
  tiene un **único disparador: la tool `Bloquear horario`**. Dentista A no pidió
  "bloquear", el agente eligió el reagendo manual (que no bloquea, no avisa,
  no negocia con el paciente) por la palabra "movémelas", y el prompt del
  Asesor Dentista ni menciona que bloquear un día dispara la cascada.
- **Plan escrito:** `today's plan/no-atiendo-ese-dia-cascada.md`
  (+ `-proceso.md`). No se usó `latest.md` porque ahí está abierta la tarea
  "Duración custom de turnos + gancho de cascada", sin cerrar.
- **`prompt de agentes/asesor de dentista/prompt-asesor-dentista.md` → v9**
  (escrito, sin subir a n8n):
  1. Pipeline 3 renombrado ("Bloquear un horario / no atender un día") y con
     disparo ampliado: se activa también con "no voy a atender / no voy a
     estar / no vengo el [día]", aunque lo combine con "reprogramá / movémelas".
  2. Paso 2 nuevo del pipeline 3: llamar a `Consultar agenda propia` y
     mostrarle al dentista `- HH:MM - paciente - tratamiento` de cada turno
     del día, antes de bloquear.
  3. Paso 3 nuevo: explicarle que si bloquea, los pacientes se contactan
     automáticamente uno por uno; ofrecerle confirmar o ver el preview de
     otro día. Paso 7: al bloquear, avisarle que los afectados ya están
     siendo contactados.
  4. Guarda nueva en el paso 1 del pipeline 5: pedidos de "mover todos los
     turnos de un día" / "no atiendo ese día" se redirigen al pipeline 3.
  - Índice actualizado. El texto v8 (explicar bloqueo propio) tampoco estaba
    subido — va en la misma pegada.

## Pendiente

1. **Dueño pega el System Message v9 completo** en el nodo `AI Agent` de
   "Asesor dentista" (`ATCmt3cnHKezcwZw`) — Testing primero.
2. **`Bloquear horario` (`pysarHA4RAN2DVit`), modo profesor** (2 ajustes,
   detalle en el plan sección "Nodos, parámetros..."):
   - Nodo `Set` nuevo `Bloqueo ya existente` cerrando la rama `true` de
     `If: ¿Hay bloqueo existente?` (hoy vacía → si el rango pisa cualquier
     bloqueo, el workflow aborta sin avisar; Riesgo A).
   - `On Error: Continue (using regular output)` en `Crear evento bloque en
     google calendar` (si Calendar tira 400, hoy no se ejecuta `Call
     'Detectar turnos afectados'`; Riesgo B).
   - `n8n_validate_workflow` al terminar.
3. **Dependencia:** aplicar `today's plan/fix-enrutamiento-renegociacion.md`
   antes del retest (o dejar `renegociaciones_activas` limpia y asumir el
   riesgo).
4. **Preparar retest:** ajustar/borrar `bloqueos_agenda id=38` (1/09
   15:00→23:59:59) para poder probar el bloqueo del día completo sin que
   choque con el Riesgo A.
5. **Retest end-to-end** (ver Verificación del plan): aviso de ausencia →
   preview → confirmar → `Bloquear horario` → `Detectar turnos afectados` (2
   filas) → 2× `Renegociación de turno` → José y Dueño reciben WhatsApp →
   negociar → turnos movidos + `renegociaciones_activas` en `resuelta`.
   Regresiones: mover un turno puntual (pipeline 5), bloquear día sin turnos.
6. Con todo probado: notas de nodo (`nodos/nodos-Renegociación de turno/`),
   `index/index-Renegociación de turno.md`, `Acciones esperadas del
   agente.md`; recién ahí archivar el plan.

## Decisiones abiertas

- Ninguna sin resolver — las 3 preguntas de diseño (preview + OK antes de
  avisar / redirigir el reagendo de día completo al bloqueo / liberar el 1/09
  para el retest) ya se cerraron con Dueño vía `AskUserQuestion`.
- Sin resolver del todo, diferido: Riesgo A completo (permitir un bloqueo
  complementario que no pise al existente, en vez de solo el `Set`
  informativo) — a decidir en implementación.

## Próximo paso

- Dueño pega el prompt v9 en Testing, aplica los 2 ajustes de `Bloquear
  horario`, y avisa para hacer el retest end-to-end guiado.

---

# Handoff — 2026-08-23 (sesión debugging — "Cerebro del agente" dijo que no había turno a las 18:30 sin consultar disponibilidad; prompt-cerebro.md v26 escrito, falta pegar en n8n)

## Hecho hoy

- **Dueño reportó un caso concreto**: preguntó "a las 18:30 hay algo?"
  (miércoles 26, limpieza con Dentista B) y el bot contestó que con Dentista B
  no había pero sí con Dentista A, cuando en Google Calendar no hay nada
  anotado ahí. Reconstruido con `n8n_executions` contra "Cerebro del
  agente" (`5ap95dap1xBGUVTw`), ejecución **`6239`**: el `AI Agent`
  respondió directo **sin haber llamado a "Consultar disponibilidad"
  (`O0HPAy2gzbT3uveh`) en ese turno** — no hay ninguna ejecución de esa
  tool en la ventana de tiempo de `6239`, y el nodo no aparece en el trace
  (pasa directo de `AI Agent` a `Filtrar cierre`). Mismo patrón de
  "grounding" ya documentado varias veces (ver `project_plan_cambio_
  prompt_agente` en memoria).
- **Confirmado por qué la red de seguridad no lo agarró**: la cadena de 7
  nodos `Verificar grounding` → reintento → fallback sigue desconectada
  desde el 2026-08-17 (`AI Agent` conecta directo a `Filtrar cierre`),
  a propósito — ver `futuras mejoras/plan-verificar-grounding.md`. **Dueño
  decidió explícitamente no tocar esa cadena en esta sesión** — se retoma
  aparte, sin fecha.
- **Hallazgo secundario, corregido en este mismo fix**: "Datos de la
  clínica" y "Resolución de fechas ambiguas" del prompt decían que el
  horario cierra a las 18hs (dato viejo de la aproximación temporal del
  2026-08-13), pero el horario real usado por `Calcular slots libres` en
  "Consultar disponibilidad" es 08:30–19:30 (verificado en vivo con
  `n8n_get_workflow` modo `active`) — con ese dato mal, el modelo tenía un
  motivo aparente para no llamar a la herramienta a las 18:30 ("ya cerró").
- **Fix escrito**: `prompt-cerebro.md` → v26. Corregido el horario en
  "Datos de la clínica", "Resolución de fechas ambiguas", "Ejemplos de
  estilo" y la nota de "Restricción/aproximación temporal" (10-18 →
  8:30-19:30). Reforzado el paso 2 del pipeline 2 ("Agendar un turno"):
  instrucción explícita de llamar a "Consultar disponibilidad" con la
  `hora_deseada` puntual antes de responder que sí o que no hay, sin
  asumir por el horario de atención. Alcance acotado a solo texto de
  prompt, sin tocar nodos, por decisión de Dueño.

## Pendiente

- **Pegar `prompt-cerebro.md` v26** en el System Message del `AI Agent` de
  "Cerebro del agente" (`5ap95dap1xBGUVTw`) y probar en Testing: repetir el
  caso real (Dentista B, limpieza, miércoles 26, 18:30) y confirmar contra
  `n8n_executions` que ahora sí aparece una ejecución de "Consultar
  disponibilidad" en ese turno. Probar también 1-2 casos más de hora
  puntual con otro dentista/tratamiento, para no confirmar solo el caso
  exacto que falló.
- Como es un fix de solo texto (sin cambio de código), no da garantía
  total — si el mismo patrón reaparece después de subir v26, no seguir
  iterando solo prompt: ahí conviene retomar `futuras mejoras/
  plan-verificar-grounding.md` (reconectar la cadena de `Verificar
  grounding`, pendiente desde el 17/08, con su propio bug de fuga de
  razonamiento interno todavía sin diagnosticar).
- Recién con la prueba confirmada: actualizar `nodos/nodos-Cerebro del
  agente/` (nota del `AI Agent` si documenta el prompt) e `index/
  index-Cerebro del agente.md` si corresponde.

## Decisiones abiertas

- Ninguna nueva sin resolver — Dueño ya decidió el alcance (solo prompt,
  no tocar `Verificar grounding` ahora).

## Próximo paso

- Dueño pega v26 en n8n y prueba el caso real de las 18:30. Si falla de
  nuevo el mismo patrón, retomar `futuras mejoras/
  plan-verificar-grounding.md` en vez de seguir ajustando texto.

---

# Handoff — 2026-08-17 (sesión debugging — Asesor Dentista calculaba mal el día de la semana de un turno; prompt-asesor-dentista.md v5 escrito, falta Code node + pegar en n8n)

## Hecho hoy

- **Dueño reportó un caso concreto**: el "Asesor Dentista" le dijo que
  Gustavo tenía un turno el "viernes 26 de agosto", cuando el 26 de agosto
  de 2026 es miércoles. Reconstruido con `n8n_executions` contra "Asesor
  dentista" (`ATCmt3cnHKezcwZw`), ejecución **`5083`**: el dentista pidió
  "cancela el turno de Gustavo del jueves", el `AI Agent` llamó a "Consultar
  agenda propia" (subworkflow `OiYh8KSPIoyxcnIX`, ejecución `5084`) y esa
  tool devolvió el turno con `"fecha": "2026-08-26T00:00:00.000Z"` — **ISO
  puro, sin el nombre del día de la semana**. El agente lo infirió
  mentalmente contando desde `contextoTemporal` ("hoy es lunes 17 de
  agosto") y se equivocó en la cuenta, respondiendo "viernes 26" en vez de
  "miércoles 26". Confirmado que es un error de cálculo del modelo, no de
  datos: en la ejecución `5088`, más tarde en la misma conversación, el
  mismo agente con la misma fecha sí dijo "Miércoles 26 de agosto"
  correctamente — mismo dato de entrada, dos cálculos distintos.
- **Fix escrito**: `prompt-asesor-dentista.md` → v5. Agregado un párrafo a
  la Regla dura transversal ("nunca calcules vos el día de la semana... usá
  siempre el campo `dia_semana` que te trae la herramienta") + pointer
  `→ Regla dura` en el paso 3 del pipeline 1 (donde arma el nombre del día
  para la lista agrupada de turnos). La regla queda acotada a "Consultar
  agenda propia" — es la única tool para la que se definió el campo nuevo,
  no se generalizó a "Consultar disponibilidad" ni "Consultar bloqueos
  propios" (esas no fueron tocadas).
- **Cambio de nodo necesario, todavía no aplicado**: agregar un Code node
  nuevo en el workflow "Consultar agenda propia" (`OiYh8KSPIoyxcnIX`),
  después del nodo Postgres "Turnos agendados del dentista", que calcule
  `dia_semana` en español a partir de `fecha` (con
  `Intl.DateTimeFormat('es-AR', { weekday: 'long', timeZone: 'UTC' })` —
  `timeZone: 'UTC'` porque `fecha` viene como medianoche UTC, para no
  correrse un día). Explicado a Dueño en modo profesor, sin construirlo en
  esta sesión (el MCP de n8n está en modo lectura a propósito, ver
  `AGENTS.md`).

## Pendiente

- **Agregar el Code node** en "Consultar agenda propia" (detalle completo
  arriba) y confirmar manualmente en n8n que el campo `dia_semana` sale
  correcto (ej. "miércoles" para `2026-08-26`).
- **Pegar `prompt-asesor-dentista.md` v5** en el System Message del `AI
  Agent` de "Asesor dentista" (`ATCmt3cnHKezcwZw`) — recién tiene sentido
  después de que el Code node esté agregado, si no la tool sigue sin
  devolver `dia_semana` y la regla nueva no tiene con qué cumplirse.
- **Probar en Testing**: repetir el escenario de la ejecución `5083`
  (preguntar por un turno en una fecha cuyo día de la semana no sea obvio a
  simple vista) y confirmar que el agente usa el `dia_semana` devuelto en
  vez de calcularlo.

## Decisiones abiertas

- Ninguna nueva sin resolver.

## Próximo paso

- Dueño agrega el Code node en "Consultar agenda propia", pega el prompt
  v5, y prueba el escenario de arriba. Si el día sigue saliendo mal,
  retomar con `n8n_executions` sobre `ATCmt3cnHKezcwZw` y sobre
  `OiYh8KSPIoyxcnIX` para confirmar que el Code node realmente corre y que
  el campo `dia_semana` llega bien formado hasta el `AI Agent`.

---

# Handoff — 2026-08-17 (sesión debugging — pipeline 4 no llamaba "Consultar mis turnos" antes de preguntar cuál turno cambiar; prompt-cerebro.md v22 escrito, falta pegar en n8n)

## Hecho hoy

- **Dueño reportó un caso concreto**: pidió "quiero modificar mi turno" sin
  decir cuál, y el bot preguntó si era el blanqueamiento que él mismo había
  agendado unos mensajes antes en la misma conversación — sin ofrecerle la
  lista real de sus turnos. Reconstruido con `n8n_executions` contra
  "Cerebro del agente" (`5ap95dap1xBGUVTw`), ejecución **`4863`**: el
  `AI Agent` respondió directo sin haber ejecutado `Call 'Consultar mis
  turnos'` en ese turno — se ejecutó solo el nodo `AI Agent`, ningún tool
  call. El pipeline 4 ya tenía como paso 1 llamar a esa herramienta, pero
  sin aclarar que aplica también cuando el turno parece obvio por el
  historial — mismo patrón de fondo que los demás síntomas de grounding ya
  documentados con `gpt-4.1-mini` (ver entradas de arriba de
  `prompt-cerebro.md` y `today's plan/cambio-prompt-agente.md`), acá
  aplicado a "cuál turno es" en vez de a disponibilidad/confirmación de
  acción.
- **Fix escrito**: `prompt-cerebro.md` → v22. Reforzado el paso 1 de los
  pipelines 3 (Cancelar) y 4 (Reagendar/cambiar) — mismo texto en los dos,
  mismo riesgo estructural, aunque el síntoma solo se vio en el 4 — para
  prohibir explícitamente identificar el turno por el historial de
  conversación, con pointer a la regla dura.
- **Discrepancia encontrada, sin resolver**: el handoff de la sesión
  anterior (entrada de abajo) decía "sin construir todavía" para los 7
  nodos de verificación de grounding con reintento (`Verificar grounding`,
  `If: ¿grounded?`, `If: ¿ya reintentó?`, `Preparar reintento`, `AI Agent
  (reintento)`, `Armar mensaje de fallback`, `Avisar dentista
  (verificación)`) — pero `n8n_get_workflow` (modo `structure`) contra
  `5ap95dap1xBGUVTw` muestra que **los 7 ya existen y están cableados** en
  el workflow real (rewiring de `AI Agent`→`Verificar grounding` y de
  `Filtrar cierre` también presente). No se verificó si están completos o
  si ya se corrieron las 8 pruebas pendientes de esa sesión — solo se
  confirmó que existen. Avisado a Dueño en el chat, sin investigar más a
  fondo en esta sesión (fuera de foco del pedido puntual de hoy).

- **Dueño pegó v22 y probó**: encontró un segundo bug relacionado el mismo
  día (ejecución `4885`): con 2 turnos reales de blanqueamiento el mismo día
  con Dentista A a distinta hora (`turnos.id 66` y `70`, confirmado en
  Supabase), pidió mover "el blanqueamiento del jueves 3" sin decir la hora
  y el agente movió el `id=70` sin preguntar cuál de los dos era — otra vez
  sin haber vuelto a llamar a "Consultar mis turnos" en ese turno. Fix
  escrito: `prompt-cerebro.md` → **v23**, pipelines 3 y 4 paso 2, agregada
  la regla de que si la descripción del paciente (tratamiento + fecha)
  sigue matcheando más de un turno de la lista, hay que preguntar la hora
  antes de seguir.
- **Discrepancia del handoff anterior resuelta, con hallazgo nuevo**: los 7
  nodos de verificación de grounding con reintento sí estaban construidos
  (como se anotó arriba), pero al probarlos hoy Dueño encontró que **la
  cadena le devuelve al paciente mensajes de razonamiento interno del
  agente**, no la respuesta pensada — un bug de por sí. Con la demo de hoy
  como prioridad, Dueño decidió **desconectar la cadena manualmente en n8n**
  (`AI Agent` vuelve a conectar directo a `Filtrar cierre`, como estaba
  antes de agregarla) en vez de perder tiempo depurándola ahora — confirmado
  contra el workflow real que el subgrafo de 7 nodos queda huérfano, sin
  borrarse. Se escribió `futuras mejoras/plan-verificar-grounding.md`
  (formato de plan completo, no solo nota) documentando el estado, el gap
  del quinto chequeo (Consultar mis turnos) que también hay que sumar ahí, y
  los próximos pasos para cuando se retome después de la demo.

## Pendiente

- **Pegar `prompt-cerebro.md` v23 en el System Message del `AI Agent` de
  "Cerebro del agente"** y probar en Testing: el caso de 2 turnos mismo
  tratamiento/día distinta hora (mismo escenario que `4885`), pedir cambiar
  sin decir la hora — confirmar que ahora pregunta en vez de asumir. Probar
  también el camino de cancelar (pipeline 3) con el mismo patrón.
- **`futuras mejoras/plan-verificar-grounding.md`**: pospuesto a propósito
  hasta después de la demo de hoy — no es bloqueante, el flujo sin la cadena
  de grounding funciona igual que antes de agregarla.

## Decisiones abiertas

- Ninguna nueva sin resolver — el fix de hoy (v23) es una extensión directa
  de un patrón ya validado, y la decisión de bypassear la cadena de
  grounding para la demo ya quedó tomada con Dueño (ver plan en `futuras
  mejoras/`).

## Próximo paso

- Dueño pega el prompt v23 y prueba junto con v22. Después de la demo de
  hoy: retomar `futuras mejoras/plan-verificar-grounding.md` desde su
  sección "Próximos pasos".

---

# Handoff — 2026-08-17 (sesión debugging — cuarto síntoma de grounding, diseño de verificación por código con reintento, sin construir todavía)

## Hecho hoy

- **Dueño reportó un caso concreto**: el bot le dijo que el turno del 2/9 a
  las 12 con Dentista A estaba ocupado, cuando en realidad no lo estaba.
  Reconstruido con `n8n_executions` contra "Cerebro del agente"
  (`5ap95dap1xBGUVTw`), ejecución **`4717`**: el agente respondió que Dentista A
  no tenía esa hora libre **sin haber ejecutado ningún nodo `Call
  'Consultar disponibilidad'` en ese turno** — lo alucinó. Lo relevante:
  esto pasó **con el prompt v20/v21 ya activo en producción** (subido ese
  mismo día a las 04:00, la ejecución fue a las 04:16) — o sea, la regla
  dura reforzada que ya cubre exactamente este caso no evitó que
  `gpt-4.1-mini` la ignorara. Documentado como "Cuarto síntoma" en
  `today's plan/cambio-prompt-agente.md` y en la memoria
  `project_plan_cambio_prompt_agente`.
- **Decisión con Dueño**: en vez de seguir iterando solo el prompt para este
  mismo patrón, agregar una **verificación por código** (red de seguridad,
  no reemplaza el prompt) que corra después del `AI Agent` y antes de
  mandar el mensaje. Se le presentaron dos diseños (bloquear directo vs.
  bloquear + reintento interno); Dueño pidió específicamente la opción de
  **reintento con corrección interna**: si el chequeo detecta una
  afirmación de disponibilidad/agendado/cancelado/reagendado sin el tool
  call correspondiente en ese turno, se le da al agente una segunda chance
  en el mismo turno con una instrucción correctiva antes de responder; solo
  si falla dos veces cae a un mensaje neutro + se etiqueta la conversación
  `necesita-dentista` (reutilizando "Derivar a dentista", que ya existe).
- **Diseño completo, sin construir todavía**: 7 nodos nuevos + rewiring de
  2 nodos existentes, documentados con código exacto en
  `today's plan/cambio-prompt-agente.md`, sección "Nodos, parámetros y
  conexiones — verificación de grounding" (y el porqué de cada decisión,
  incluida la de por qué el reintento usa un `AI Agent` separado **sin**
  memoria Postgres conectada, en la sección de Decisiones del mismo
  archivo + `cambio-prompt-agente-proceso.md`).
- **Recomendación de modelo**: próximo escalón sin ir a los caros/potentes
  es `gpt-4.1` (versión completa, no `mini`) — mismo proveedor/nodo, mejor
  adherencia a instrucciones complejas. Aviso dado a Dueño: mi conocimiento
  tiene corte enero 2026, conviene chequear el dropdown real de OpenAI en
  n8n y la página de precios antes de decidir, puede haber algo más nuevo.
  Sin decidir todavía si se prueba.

## Pendiente

- **Construir en n8n** (modo profesor) los 7 nodos nuevos de
  `today's plan/cambio-prompt-agente.md`: `Verificar grounding`,
  `If: ¿grounded?`, `If: ¿ya reintentó?`, `Preparar reintento`,
  `AI Agent (reintento)` (con sus conexiones extra hacia los 7 tool nodes y
  hacia `OpenAI Chat Model`), `Armar mensaje de fallback`, `Avisar a
  dentista (verificación)`. Más el rewiring de `AI Agent` (su salida pasa
  de ir a `Filtrar cierre` a ir a `Verificar grounding`) y de `Filtrar
  cierre` (nueva entrada extra desde `Armar mensaje de fallback`).

- **Pruebas a correr en Testing una vez construido**, para garantizar que
  funciona correctamente (ninguna se corrió todavía):

  1. **Caso real que disparó esto**: agendar un turno con un dentista un
     día, después en el mismo mensaje/turno pedir otro horario nuevo con el
     mismo dentista el mismo día (el patrón exacto de la ejecución `4717`).
     Confirmar contra `n8n_executions` que, si el primer intento del `AI
     Agent` no llama a `Consultar disponibilidad`, el flujo entra a
     `Verificar grounding` con `grounded:false`, pasa por `Preparar
     reintento` → `AI Agent (reintento)`, y ese segundo intento sí llama a
     la herramienta. El paciente debería recibir la respuesta correcta sin
     ver ningún mensaje de error de por medio.
  2. **Camino feliz (regresión)**: agendar/cancelar/reagendar/consultar
     disponibilidad en casos normales que ya andaban bien — confirmar que
     `Verificar grounding` da `grounded:true` en el primer intento (no
     dispara el reintento) y que la latencia/comportamiento percibido no
     cambió. Importante para no meter una regresión con la nueva red de
     seguridad.
  3. **Confirmaciones legítimas no deben marcarse como falso positivo**:
     un agendamiento/cancelación/reagendamiento real y exitoso (la tool SÍ
     se llamó) tiene que dar `grounded:true` — verificar que el regex de
     "confirmaAgendamiento"/"confirmaCancelacion"/"confirmaReagendamiento"
     no dispare una alarma innecesaria con el fraseo real que usa el
     agente para confirmar (variás el fraseo real, no solo el literal del
     código de ejemplo).
  4. **Fallo también en el reintento**: forzar (o esperar a que ocurra) un
     caso donde el `AI Agent (reintento)` también responda sin respaldo de
     herramienta. Confirmar que ahí sí cae a uno de los 3 mensajes neutros
     de `Armar mensaje de fallback`, que el paciente lo recibe, y que la
     conversación queda etiquetada `necesita-dentista` en Chatwoot
     (`Avisar a dentista (verificación)`).
  5. **`NO_RESPONDER` no se rompe**: mandar un cierre de conversación
     (agradecimiento después de una despedida) y confirmar que sigue
     cortando en `Filtrar cierre` sin pasar por el chequeo de grounding
     (el código de `Verificar grounding` tiene un `return` temprano para
     `NO_RESPONDER` — confirmar que efectivamente no evalúa nada más).
  6. **`n8n_chat_histories` no se duplica**: en el escenario del punto 1
     (donde sí hay reintento), revisar directo en la tabla
     `n8n_chat_histories` (mismo patrón de query que usa "Limpieza -
     Purgar memoria...") que para ese mensaje del paciente no quedaron dos
     pares humano/IA — el diseño asume que, al no conectar memoria en `AI
     Agent (reintento)`, no se duplica, pero no se validó todavía contra
     una ejecución real.
  7. **`mensajes_historial` siempre refleja lo que se mandó**: en los
     escenarios 1 y 4, confirmar en Supabase que la fila guardada en
     `mensajes_historial` (rol `assistant`) coincide con el mensaje real
     que llegó al paciente por WhatsApp — nunca con el intento fallido
     descartado.
  8. **Verificar el supuesto de n8n sobre nodos revisitados**: confirmar
     con `n8n_executions` (mode: `full` o `summary`) sobre la ejecución del
     escenario 1 que, en la segunda pasada, `$('Call \'Consultar
     disponibilidad\'').all()` (leído desde dentro de `Verificar
     grounding`) refleja la llamada del reintento y no queda pisado o
     mezclado con el primer intento fallido — quedó marcado como supuesto
     a validar en el plan (paso 6 de "Próximos pasos" de
     `cambio-prompt-agente.md`), no confirmado todavía contra una ejecución
     real.

- Sin decidir todavía si se prueba `gpt-4.1` en Testing — puede hacerse en
  paralelo o después de construir la verificación por código, no depende
  una cosa de la otra.

## Decisiones abiertas

- Ninguna nueva sin resolver — Dueño ya eligió la opción de reintento con
  corrección interna sobre bloquear directo. La única limitación conocida
  y aceptada (el primer intento fallido queda igual guardado en
  `n8n_chat_histories`, sin limpiar) está documentada como pendiente menor,
  no bloqueante, en `today's plan/cambio-prompt-agente.md`.

## Próximo paso

- Retomar `today's plan/cambio-prompt-agente.md` desde la sección "Nodos,
  parámetros y conexiones — verificación de grounding": construir los 7
  nodos nuevos en n8n (modo profesor, MCP de n8n en modo lectura) y correr
  la lista de 8 pruebas de arriba antes de dar el fix por confirmado.

---

# Handoff — 2026-08-14 (sesión debugging por chat — 4 fixes de prompt-cerebro.md, ninguno pegado en n8n todavía)

## Hecho hoy

- **Fix 4 — no preguntar "hoy o la semana que viene" cuando hoy ya no es
  opción real**: Dueño reportó que a las 22:23 (viernes), al pedir "turno
  para el próximo viernes", el bot preguntó si era para hoy o para la
  semana que viene. Diagnosticado con `n8n_executions` sobre el workflow
  `5ap95dap1xBGUVTw` (ejecución `4127`): la regla de "RESOLUCIÓN DE FECHAS
  AMBIGUAS" trataba "la ocurrencia más próxima es HOY" como ambiguo
  siempre, sin chequear si hoy seguía siendo una opción real (la clínica
  solo atiende martes/miércoles/jueves 10-18, y encima ya era de noche).
  Separado el caso HOY del caso MAÑANA: para HOY ahora se chequea primero
  si hoy es día de atención y sigue dentro de horario; si no, se asume
  directo la semana que viene sin preguntar. `prompt-cerebro.md` → v17.

- **Fix 1 — no mostrar duración al listar tratamientos en general**: Dueño
  reportó que al pedir "mostrame los tratamientos" el bot respondía nombre +
  duración de cada uno. Causa: la regla 6 no aclaraba qué nivel de detalle
  dar con los datos de la tabla de tratamientos (que siempre tuvo columna
  Duración). Agregada aclaración a la regla 6: listar solo nombres en
  general, contar la duración solo si preguntan puntualmente por eso.
  `prompt-cerebro.md` → v14.
- **Fix 2 — no omitir al dentista original sin horario libre**: Dueño
  reportó que, tras pedir un horario que Dentista A no tenía libre, el bot
  ofreció alternativas con los otros 3 dentistas sin volver a nombrar a
  Dentista A — y en el turno siguiente volvió a preguntar "¿con qué dentista?"
  aunque ya lo había dicho antes. Diagnosticado con `n8n_executions` sobre
  el workflow `5ap95dap1xBGUVTw` (executions 3912-3933, conversación real de
  prueba de Dueño): la memoria (`Postgres Chat Memory`, `sessionKey` por
  `conversationId`, ventana 25) funcionaba bien — el problema era que el
  paso 4 de la regla 2 no cubría el caso "el dentista original no tiene
  NINGÚN horario libre ese día", así que el modelo lo omitía por completo,
  dejando la elección de dentista sin resolver. Agregada instrucción
  explícita para ese caso. `prompt-cerebro.md` → v15.
- **Fix 3 — pedir el nombre completo también al confirmar un turno nuevo**:
  Dueño reportó (sin bug de ejecución de por medio, propuesta directa) que
  el `nombre` corto de un cliente se llena, al crear el registro
  (`Crear cliente nuevo`), directo con el nombre de perfil de WhatsApp
  (puede traer emojis/apodos/números) — y que la regla 1 ("si no contesta,
  no insistas") deja ese nombre sucio para siempre si el cliente ignora la
  pregunta del primer mensaje. Se acordó con Dueño (vía `AskUserQuestion`,
  rechazó la opción de bloquear insistiendo) un enfoque no intrusivo: la
  pregunta del primer mensaje sigue siendo única, pero si sigue faltando se
  vuelve a pedir justo antes de confirmar un turno nuevo, como parte de esa
  confirmación. Diseño completo (incluye nodos de n8n a modificar, no solo
  prompt) documentado como **decisión 6** en `today's plan/latest.md`
  (+ `-proceso.md`) — este pedido es continuación del plan que ya estaba
  abierto ("Habilitar que el dentista agende turnos nuevos"), no un plan
  nuevo. `prompt-cerebro.md` → v16.

**Importante**: los 4 fixes solo están escritos en la copia de referencia
(`prompt de agentes/cerebro/prompt-cerebro.md`) — **ninguno está pegado
todavía en el `AI Agent` real de "Cerebro del agente" en n8n**, y el fix 3
además necesita 3 cambios de nodos (no solo prompt) antes de poder
pegarse. Ver "Pendiente" abajo para el detalle exacto de qué copiar a
dónde.

## Pendiente

- **Fixes 1, 2 y 4** (solo texto de prompt, sin cambios de nodos): pegar el
  `prompt-cerebro.md` actualizado completo (o los fragmentos de las reglas
  6, 2 y de "RESOLUCIÓN DE FECHAS AMBIGUAS" según se prefiera) en el System
  Message del `AI Agent` de "Cerebro del agente" (`5ap95dap1xBGUVTw`).
  Después probar por chat: pedir la lista de tratamientos (debe listar solo
  nombres), forzar un caso donde el dentista elegido no tenga hora libre
  ese día (debe decirlo explícito, no omitirlo), y pedir "el próximo
  [día de atención]" en un momento en que hoy mismo sea ese día pero ya
  esté fuera de horario o no sea día de atención (debe asumir la semana
  que viene sin preguntar).
- **Fix 3** (decisión 6 de `today's plan/latest.md`), 4 pasos en n8n, modo
  profesor:
  1. Nodo `Buscar cliente por telefono`: agregar `nombre_completo` al
     SELECT.
  2. Nodo `Crear cliente nuevo`: agregar `nombre_completo` al RETURNING.
  3. Nodo `Preparar entrada`: agregar el campo `tieneNombreCompleto` (código
     completo ya escrito en `today's plan/latest.md`, sección de nodos).
  4. System Message del `AI Agent`: agregar la variable `Tiene nombre
     completo guardado`, el ajuste de regla 1 (cierre de la instrucción) y
     el ajuste de regla 2 (chequeo antes de "Agendar turno") — todo ya
     escrito en `prompt-cerebro.md` v16.
  Después probar por chat (ver Verificación de `today's plan/latest.md`,
  últimos 2 casos) y confirmar en Supabase que `clientes.nombre`/
  `nombre_completo` quedan bien.
- Recién con los 3 fixes pegados y probados: actualizar `nodos/nodos-Cerebro
  del agente/` (los 3 nodos tocados por el fix 3), `index/index-Cerebro del
  agente.md`, y marcar el paso 9 de `today's plan/latest.md` como completo.
  Ahí también queda pendiente archivar ese plan (paso 7 de `AGENTS.md`),
  que sigue sin archivarse porque el paso 8 original (probar/documentar la
  Fase de "agendar turno nuevo para dentista") tampoco se había cerrado
  todavía antes de esta sesión.

## Decisiones abiertas

- Ninguna nueva sin resolver — el único trade-off de esta sesión (qué tan
  insistente ser pidiendo el nombre completo) ya se cerró con Dueño.

## Próximo paso

- Dueño pega los 3 fixes en n8n (fixes 1 y 2 son solo texto; el fix 3
  necesita los 3 cambios de nodos primero) y los prueba por chat. Si algo
  falla, retomar con `n8n_executions` sobre `5ap95dap1xBGUVTw` para
  diagnosticar, mismo patrón que se usó hoy para el fix 2.

---

# Handoff — 2026-08-11 (sesión detección de cierre de conversación — Asesor Dentista + Renegociación, pendiente de probar)

## Hecho hoy

- **Diagnóstico**: Dueño reportó que el "Asesor Dentista" no sabía cuándo
  terminaba la conversación (seguía respondiendo a un segundo agradecimiento
  después de despedirse) — el mismo mecanismo que ya tiene "Cerebro del
  agente" (regla 7 de `prompt-cerebro.md`, sentinel `NO_RESPONDER` + nodo
  `Filter` "Filtrar cierre", ver `Archivo/cerebro del agente/planes/
  2026-08-10-3.md`) nunca se replicó a los otros dos agentes de pacientes/
  dentista.
- **Asesor Dentista** (`ATCmt3cnHKezcwZw`): agregada regla 8 (cierre de
  conversación, tono formal) a `prompt de agentes/asesor de dentista/
  prompt-asesor-dentista.md` (v2) y pegada en producción por Dueño. Se
  agregó también el nodo `Filter` nuevo en "Cerebro del agente"
  (`5ap95dap1xBGUVTw`) en la rama de `Call 'Asesor dentista'` (antes conectaba
  directo a `Sanitizar formato`/`Execute a SQL query`, sin filtro) — Dueño lo
  armó en n8n, modo profesor, mismo patrón que el `Filter` existente de la
  rama de pacientes.
- **Renegociación de turno** (`qaIjHARdOqVI2nIt`): a pedido de Dueño se
  revisó toda la cascada de renegociación (los 5 workflows) por ser la parte
  que más le preocupaba — sin bugs estructurales en el cableado real contra
  lo documentado en `index-Renegociación de turno.md`. Pero se encontró que
  el nodo `Filter` ("Filtrar cierre") **ya estaba armado y cableado** en este
  workflow (entre `AI Agent` y sus dos salidas), aunque la metadata del
  prompt decía lo contrario (desactualizada) — sin la regla de cierre en el
  prompt, ese `Filter` no hacía nada (mismo bug que el Asesor Dentista).
  Agregada regla 7 (tono informal-cálido) a `prompt de agentes/renegociacion
  de turno/prompt-renegociacion-turno.md` (v2) y metadata corregida. Dueño
  todavía no lo pegó en producción (dijo "pronto").

## Pendiente

- **Pegar el prompt v2 de "Renegociación de turno" en el `AI Agent` real**
  (texto completo ya en `prompt-renegociacion-turno.md`) — no requiere tocar
  nada más en n8n, el `Filter` ya está armado.
- **Probar ambos fixes de punta a punta** (ninguno de los dos se probó
  todavía, por eso no se tocó `node-list`/`index` de ningún flujo):
  - Asesor Dentista: mandar un agradecimiento de más después de que el bot
    cierre una gestión, y confirmar contra `n8n_executions`
    (`ATCmt3cnHKezcwZw` o la ejecución de "Cerebro del agente" que lo llama)
    que el `AI Agent` devuelve `NO_RESPONDER` y que el `Filter` nuevo corta
    antes de `Sanitizar formato`/`Execute a SQL query`.
  - Renegociación de turno: generar una renegociación real (bloquear una
    franja que pise un turno confirmado de un paciente de prueba), negociar
    hasta reagendar, mandar un "gracias" de más, y confirmar contra
    `n8n_executions` (`workflowId: qaIjHARdOqVI2nIt`) que el `AI Agent`
    devuelve `NO_RESPONDER` y que `Filtrar cierre` corta antes de
    `Sanitizar formato`/`Insertar mensaje assistant`. Pasos detallados ya
    conversados con Dueño en esta misma sesión (no escritos en ningún plan
    todavía).
- **Recién con las dos pruebas confirmadas**: actualizar `nodos/nodos-Cerebro
  del agente/` (nodo `Filter` nuevo en la rama de "Asesor dentista"),
  `index/index-Cerebro del agente.md`, y `index/index-Renegociación de
  turno.md` (agregar la regla 7 al resumen del agente). No hace falta un
  plan nuevo en `today's plan/` para esto — es un ajuste puntual sobre algo
  existente, no una construcción nueva.

## Decisiones abiertas

- Ninguna. La regla de cierre y el patrón del `Filter` ya están validados en
  producción para "Cerebro del agente" — acá solo se está replicando, sin
  trade-off de diseño nuevo.

## Próximo paso

- Cuando Dueño tenga tiempo: pegar el prompt de "Renegociación de turno" y
  correr las dos pruebas de punta a punta descriptas arriba.

---

# Handoff — 2026-08-11 (sesión Fase 3 — Paso 8 confirmado y Paso 9 cerrado, plan archivado)

## Hecho hoy

- **Paso 8 confirmado con evidencia real** (no solo el reporte de Dueño de
  que "quedó hecha la prueba"): revisadas las ejecuciones reales de n8n de
  toda la cadena — `Bloquear horario` (`3409`) → `Detectar turnos afectados`
  (`3410`, `renegociaciones_activas.id=12` insertada) → `Renegociación de
  turno` (`3411`→`3419`, 3 rondas de mensaje real por WhatsApp, paciente
  aceptó "sí dale a las 9") → `Reagendar turno` (`3420`, turno movido y
  evento de Google Calendar actualizado). Cruzado con SQL directo en
  Supabase: `renegociaciones_activas.id=12` → `estado='resuelta'`;
  `turnos.id=38` → `fecha=2026-08-26`, `09:00-09:30`, `estado='confirmado'`.
  Sin errores en ningún nodo de la cadena. Detalle completo (queries y
  ejecuciones consultadas) en `Archivo/Renegociación de turno/planes/
  2026-08-11-proceso.md`, sección "Verificación del paso 8".
- **Paso 9 completado**: documentación final de toda la Fase 3 — 26 notas de
  nodo en `nodos/nodos-Renegociación de turno/` (extensión de "Bloquear
  horario", los 2 workflows nuevos completos, el enrutamiento nuevo en
  "Cerebro del agente", y la auto-resolución en "Reagendar turno"),
  `index/index-Renegociación de turno.md`, `project status/node-list-
  Renegociación de turno.md`, fila #8 de `resultados esperados/Acciones
  esperadas del agente.md` marcada ✅.
- **Plan archivado**: `today's plan/renegociacion-turnos.md` (+ `-proceso.md`)
  copiados a `Archivo/Renegociación de turno/planes/2026-08-11.md` (+
  `-proceso.md`, con una sección nueva de verificación del paso 8 agregada),
  originales vaciados.
- **Fase 3 del plan maestro "Asesor Dentista" queda 100% cerrada y
  documentada** — renegociación en cascada confirmada en producción de
  punta a punta.

## Pendiente

- Nada abierto de Fase 3. Pendientes menores que siguen sin tocar (no
  bloquean nada): qué pasa si una negociación nunca se cierra (sin timeout
  ni derivación automática todavía, a propósito — se observa en producción
  antes de diseñar algo); `Call 'Consultar disponibilidad'` de "Asesor
  Dentista" sin el patrón `hora_deseada`; confirmar si se borra el workflow
  duplicado viejo "Bloquear horario" (`GsDehwDC9UZrV8px`); flujo "Calendario"
  nunca probado de punta a punta por chat.

## Decisiones abiertas

- Ninguna.

## Próximo paso

- A elección de Dueño: siguiente iniciativa del plan maestro (Fase 2 — rol
  admin, hoy descartada a favor de compartir calendarios; o "derivación
  activa" con aviso por canal externo, `futuras mejoras/derivacion-a-
  dentistas.md`) o cualquier otro pedido nuevo.

---

# Handoff — 2026-08-11 (sesión Fase 3 — pasos 5, 6 y 7 cerrados)

## Hecho hoy

- **Paso 5 cerrado**: enrutamiento nuevo en "Cerebro del agente"
  (`5ap95dap1xBGUVTw`) — `Buscar renegociación activa` (Postgres,
  `alwaysOutputData` activado, mismo patrón que `Buscar cliente por
  telefono`) + `If: ¿Tiene renegociación activa?` (mismo patrón de condición
  que `Cliente existe`, `$json.id !== undefined`) insertados en la rama
  FALSE de `If: ¿es dentista?`, antes de `Edit Fields`. TRUE → `Call
  'Renegociación de turno'` (executeWorkflow, sin conexión de salida —
  decisión 5 del plan). `n8n_validate_workflow`: 0 errores.
- **Paso 6 cerrado**: auto-resolución en "Reagendar turno" patient-facing
  (`ffX2QZ5G98mx0J4U`) — nodo `Cerrar renegociación si corresponde`
  (Postgres) agregado como nodo final, después de `Actualizar evento`.
  `n8n_validate_workflow`: 0 errores.
- **Paso 7 cerrado**: prompt real de "Renegociación de turno" escrito
  (`prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md`,
  carpeta nueva, mismo patrón que `cerebro/` y `asesor de dentista/`) y
  pegado en el `AI Agent`. **Bug real encontrado antes de escribir el
  prompt**: el trigger de "Renegociación de turno" nunca recibía
  `dentista_id`/`tratamiento_id`, y la tool `Call 'Consultar disponibilidad'`
  los tenía en modo IA — el agente no tenía forma de saber esos datos sin
  arriesgarse a inventarlos. Corregido en cadena a través de 2 workflows:
  `Turnos afectados` (Detectar turnos afectados) suma `t.tratamiento_id` al
  SELECT → `Call 'Renegociación de turno'` (mismo workflow) suma los 2
  inputs → trigger de "Renegociación de turno" los suma también → `Call
  'Consultar disponibilidad'` (Renegociación de turno) pasa esos 2 campos a
  fijo en vez de `fromAI` (quedan `fecha`/`hora_deseada` en modo IA, esos sí
  los decide el modelo). Hubo una vuelta extra por un mismatch de nombre de
  campo (`tratamiento` vs `tratamiento_id`) entre nodos, ya resuelto — el
  nombre final consistente en los 3 puntos de contacto es `tratamiento_id`.
  `n8n_validate_workflow`: 0 errores en los 2 workflows afectados.
- Todo el detalle (SQL, expresiones exactas, mapeos) queda en
  `today's plan/renegociacion-turnos.md`, sección "Próximos pasos" 5-7.

## Pendiente

- **Paso 8**: prueba end-to-end — bloquear una franja real que pise un
  turno de prueba, confirmar el mensaje real recibido por WhatsApp, negociar
  hasta reagendar, y verificar en Supabase que `renegociaciones_activas.
  estado` pasa a `resuelta` y el turno queda actualizado (Supabase + Google
  Calendar). Dueño decidió abrir una conversación nueva para esta prueba, a
  propósito, para no mezclar contexto de construcción con contexto de
  debugging de la prueba.
- **Paso 9**: documentación final (notas de nodo, index, node-list) y
  archivado del plan — recién después de que el paso 8 salga bien.

## Decisiones abiertas

- Ninguna nueva sin resolver.

## Próximo paso

- Nueva sesión: arrancar el Paso 8 de `today's plan/renegociacion-
  turnos.md` — armar el caso de prueba (bloqueo real sobre un turno de
  prueba existente) y probarlo de punta a punta por WhatsApp.

---

# Handoff — 2026-08-11 (sesión Fase 3 — construcción hasta Paso 2 cerrado)

## Hecho hoy

- **Estado real verificado contra n8n al arrancar**, no contra el handoff
  anterior (que decía "nada construido todavía" pero ya había una sesión
  posterior el mismo día con avances reales sin documentar) — regla del
  proyecto de no confiar en handoffs/planes viejos sin cruzarlos contra el
  flujo real.
- **Paso 3 cerrado**: "Detectar turnos afectados" (`QQNHlE4sFH5Lt74l`)
  completo, 7 nodos, `n8n_validate_workflow`: 0 errores. Definida la
  expresión de "conversación vigente" (ordenar `payload` por
  `last_activity_at` descendente, tomar la primera — confirmado que el
  array puede traer 1 o varias conversaciones, no asumir tamaño fijo). Bug
  encontrado y corregido: el `Loop Over Items` no volvía a conectarse a sí
  mismo después de procesar cada turno afectado (reportado por Dueño) — se
  cerró agregando `Call 'Renegociación de turno'` como nodo final del loop.
- **Paso 4 cerrado** (salvo el prompt real, que queda para el paso 7):
  "Renegociación de turno" (`qaIjHARdOqVI2nIt`) completo, 13 nodos —
  trigger + `AI Agent` (systemMessage placeholder) + memoria + 2 tools
  (`Call 'Consultar disponibilidad'`, `Call 'Reagendar turno'` con
  `turno_id` fijo) + cola de salida propia (clon adaptado del tramo final
  de "Cerebro del agente"). `n8n_validate_workflow`: 0 errores. 3 bugs
  encontrados y corregidos durante la construcción: `account_id` del
  trigger sin tipar (mismo patrón que un bug real de Fase 1), código de
  `Dividir respuestas` con texto de instrucción pegado por error (hubiera
  roto con `SyntaxError`), y `Insertar mensaje assistant` conectado en serie
  después de `HTTP Request` en vez de en paralelo desde `AI Agent` (hubiera
  duplicado filas en `mensajes_historial`). Detalle completo de cada uno en
  `today's plan/renegociacion-turnos-proceso.md`.
- **Paso 2 cerrado**: `Call 'Detectar turnos afectados'` agregado al final
  de "Bloquear horario" (`pysarHA4RAN2DVit`), `n8n_validate_workflow`: 0
  errores. **Cadena completa conectada de punta a punta**: "Bloquear
  horario" → "Detectar turnos afectados" → "Renegociación de turno".
- Aclarada una duda de Dueño: `account_id` (cuenta/tenant de Chatwoot, fijo
  en `1` porque solo hay una cuenta) es un concepto distinto y sin relación
  a "agentes de Chatwoot" (usuarios individuales por dentista, tema aparte
  de `today's plan/llenar-datos-consultorio.md`).

## Pendiente

- **Paso 5**: enrutamiento nuevo en "Cerebro del agente" (`5ap95dap1xBGUVTw`)
  — `Buscar renegociación activa` (Postgres) + `If: ¿Tiene renegociación
  activa?` en la rama paciente, antes de `Edit Fields`. Nodos y query ya
  escritos en el plan, listos para armar en modo profesor.
- **Paso 6**: nodo `Cerrar renegociación si corresponde` al final de
  "Reagendar turno" (patient-facing, `ffX2QZ5G98mx0J4U`) — query ya escrita
  en el plan.
- **Paso 7**: prompt real de "Renegociación de turno" (hoy tiene el mismo
  placeholder de prueba usado para validar la estructura).
- **Paso 8**: prueba end-to-end completa (bloqueo real pisando un turno de
  prueba, negociación por WhatsApp hasta reagendar, confirmar
  `renegociaciones_activas.estado = 'resuelta'`).
- **Paso 9**: documentación final (notas de nodo, index, node-list) y
  archivado del plan.

## Decisiones abiertas

- Ninguna nueva sin resolver.

## Próximo paso

- Retomar `today's plan/renegociacion-turnos.md` desde el **Paso 5**: armar
  `Buscar renegociación activa` + el `If` nuevo en "Cerebro del agente",
  modo profesor (MCP de n8n en modo lectura).

---

# Handoff — 2026-08-11 (sesión Fase 3 — diseño completo, sin construir)

## Hecho hoy

- **Chequeo de MCPs**: n8n ✅ | Supabase ✅ | Context7 ✅.
- **Diseño completo de Fase 3 (renegociación en cascada)**, escrito en
  `today's plan/renegociacion-turnos.md` (+ `-proceso.md`). Dos decisiones
  de arquitectura pendientes desde `futuras mejoras/renegociacion-cascada-
  turnos.md` quedaron resueltas con Dueño:
  1. **Mensaje saliente iniciado por el bot**: en vez de reusar un
     `conversation_id` guardado de antes (riesgo de quedar viejo sin forma
     de enterarse) o crear una conversación nueva por API (depende del
     enrutamiento de Evolution API, fuera de nuestro control, más
     fragmenta el historial), se consulta a Chatwoot en el momento de
     mandar (`GET contacts/search` + `GET contacts/{id}/conversations`,
     mismo estilo de credencial que ya usa "Cerebro del agente" para
     enviar). Investigado con Context7 contra la documentación real de
     Chatwoot (ver `-proceso.md` para el detalle).
  2. **Estado de la negociación**: tabla nueva `renegociaciones_activas`
     (no memoria del LLM) — mismo precedente que el bug de Fase 1 (regla 4,
     memoria vieja) que ya obligó a reforzar `prompt-cerebro.md` v9.
  - Investigado y confirmado contra el flujo real en n8n: el mecanismo de
    envío existente (`HTTP Request` en "Cerebro del agente", POST a
    Chatwoot), el nodo final actual de "Bloquear horario" (`Guardar
    google_event_id en bloqueo`, sin conexión de salida — punto de
    enganche), y `account_id = 1` (único valor real, confirmado contra la
    ejecución `3142`).
  - Consulta aparte de Dueño sobre los eventos configurables del webhook de
    Chatwoot (`conversation created`, `conversation opened`, etc.):
    aclarado que es una herramienta distinta (push de eventos, no consulta
    a demanda) — se explicó un camino alternativo posible (cachear
    `conversation_id` vía esos eventos) pero se descartó por reintroducir
    el mismo riesgo de dato desactualizado sin aviso que la Opción A
    original. Plan no cambia, queda anotado por si el volumen crece.
- **Nada construido todavía en n8n ni en Supabase** — sesión fue 100%
  diseño, a pedido de Dueño ("lo seguimos mañana") antes de ejecutar el
  primer paso.

## Pendiente

- **Ejecutar los 6 pasos de construcción** de `today's plan/renegociacion-
  turnos.md`, en orden, modo profesor (MCP de n8n en modo lectura):
  1. Crear tabla `renegociaciones_activas` en Supabase (SQL ya escrito en
     el plan, Dueño en el SQL Editor).
  2. Nodo nuevo `Call 'Detectar turnos afectados'` al final de "Bloquear
     horario" (`pysarHA4RAN2DVit`).
  3. Construir workflow nuevo "Detectar turnos afectados" completo — acá
     se confirman contra la respuesta real de Chatwoot los campos exactos
     de `contacts/search` y `contacts/{id}/conversations` (quedaron
     marcados "a confirmar" en el plan, no bloquean el diseño pero sí la
     construcción).
  4. Construir workflow nuevo "Renegociación de turno" (placeholder de
     prompt primero, como se hizo con "Asesor Dentista" en Fase 1).
  5. Enrutamiento nuevo en "Cerebro del agente" (`5ap95dap1xBGUVTw`):
     `Buscar renegociación activa` + `If` en la rama paciente.
  6. Nodo de auto-resolución al final de "Reagendar turno" (patient-facing).
  - Después: prompt real de "Renegociación de turno", prueba end-to-end
    (bloqueo real pisando un turno de prueba), documentación final y
    archivado del plan — mismo procedimiento que Fase 1.
- Pendientes menores que siguen sin tocar (no bloquean Fase 3): `Call
  'Consultar disponibilidad'` de "Asesor Dentista" sin el patrón
  `hora_deseada`; confirmar si se borra el workflow duplicado "Bloquear
  horario" viejo (`GsDehwDC9UZrV8px`); flujo "Calendario" nunca probado de
  punta a punta por chat.

## Decisiones abiertas

- Ninguna nueva sin resolver — las dos decisiones de arquitectura de Fase 3
  (mensaje saliente, estado de negociación) ya se cerraron con Dueño hoy.

## Próximo paso

- Retomar `today's plan/renegociacion-turnos.md` desde el paso 1: guiar a
  Dueño (SQL Editor de Supabase) para crear la tabla `renegociaciones_
  activas` con el SQL ya escrito en el plan.

---

# Handoff — 2026-08-11 (sesión Asesor Dentista — Fase 1 cerrada, lista para Fase 3)

## Hecho hoy

- **Prueba end-to-end del paso 10 vía el pipeline real de WhatsApp** (a
  diferencia de la sesión anterior, que probó con Dueño-como-Dentista A por un
  mecanismo distinto): se hizo un swap temporal de `numero` en `clientes`
  entre la fila de Dueño (id=5) y la de Dentista A (id=9), para que el WhatsApp
  real de Dueño disparara la rama dentista con el calendario real de Dentista A
  ya vinculado a 3 turnos reales agendados de antemano. Revertido al
  terminar (confirmado en Supabase: id=5 con `<tel-redactado>`/`cliente`,
  id=9 con `dentista-1`/`dentista`, como estaba antes).
- **Bug real encontrado y corregido**: `Call 'Asesor dentista'` (Cerebro del
  agente) nunca se había ejecutado antes por este pipeline completo.
  `dentista_id` llegaba como string (columna `bigint` de Supabase) contra
  un campo `Number` del schema — `n8n-nodes-base.executeWorkflow` valida
  estricto, a diferencia del `toolWorkflow` que usan las tools de
  pacientes. Diagnosticado con `n8n_executions` sobre la ejecución `2922`.
  Fix: `.toNumber()` en `dentista_id`, y `.toString()` en `conversationId`
  (mismatch inverso, mismo nodo). Documentado en
  `nodos/nodos-Asesor dentista/37-call-asesor-dentista.md`.
- **Ajuste de tono en "Asesor dentista"**: Dueño detectó una respuesta
  demasiado "amiguera" ("dame un toque más de datos") durante la prueba de
  ambigüedad. TONO reescrito (secretaria dirigiéndose a un dentista, formal
  de trabajo, sin jerga, sin caer en lo servil) — pegado en n8n y
  reprobado por Dueño, confirmó mejor tono. Reflejado en
  `prompt-asesor-dentista.md` y `04-ai-agent-asesor-dentista.md`.
- **Paso 11 completado**: 41 notas de nodo en `nodos/nodos-Asesor dentista/`,
  `index/index-Asesor dentista.md`, `project status/node-list-Asesor
  dentista.md`, `resultados esperados/Acciones esperadas del agente.md`
  (filas #6, #10, #11, #12 marcadas ✅). Plan archivado en `Archivo/asesor
  dentista/planes/2026-08-11.md` (+ `-proceso.md`); `today's plan/asesor-
  dentista.md` y `-proceso.md` quedaron vacíos.
- **Fase 1 del plan maestro queda probada en producción** — condición
  fijada con Dueño para arrancar el diseño de la Fase 3 (reprogramación
  masiva). Sesión termina acá; Fase 3 arranca en la próxima.

## Pendiente

- **Fase 3 — Reprogramación masiva** (`futuras mejoras/renegociacion-cascada-turnos.md`):
  diseño todavía no abierto en detalle, solo el alcance confirmado
  (renegociación conversacional completa, no solo notificar). Necesita
  pieza de arquitectura nueva: mensajes salientes iniciados por el bot +
  estado conversacional de renegociación en curso.
- `Call 'Consultar disponibilidad'` de "Asesor Dentista" (regla 4,
  reagendar) sigue sin el patrón `hora_deseada`/`hora_deseada_disponible`
  — no bloqueante, ver `09-call-consultar-disponibilidad-asesor-dentista.md`.
- Confirmar con Dueño si se borra el workflow duplicado y viejo "Bloquear
  horario" (`GsDehwDC9UZrV8px`, inactivo).
- Sigue sin resolver el pendiente de la sesión 2026-07-26 (más abajo, sin
  tocar): flujo "Calendario" nunca probado de punta a punta por chat.

## Decisiones abiertas

- Ninguna nueva sin resolver.

## Próximo paso

- Abrir el diseño detallado de la Fase 3 con Dueño (arquitectura de mensaje
  saliente + estado conversacional de renegociación), siguiendo el mismo
  proceso de "Flujo de trabajo: construir una feature nueva" de `AGENTS.md`.

---

# Handoff — 2026-08-11 (sesión Asesor Dentista — paso 10 completado)

## Hecho hoy

- **Paso 10 de `asesor-dentista.md` completado**: prueba real por WhatsApp
  con Dueño como Dentista A (`dentista_id=9`) bloqueando agenda y una segunda
  persona (Paciente P2) escribiendo como paciente para chocar contra ese bloqueo —
  exactamente el escenario que se había pospuesto la sesión anterior. **4
  bugs reales encontrados y corregidos** (diagnóstico completo con
  ejecuciones de n8n y queries de Supabase en `asesor-dentista-proceso.md`,
  sección "2026-08-11"; resumen y decisiones en `asesor-dentista.md`, paso
  10):
  1. `Call 'Bloquear horario'` (Asesor Dentista): `description` ambigua
     sobre qué campo (`hora_inicio`/`hora_fin`) ata a qué extremo del
     rango → el agente pasaba ambos vacíos. Reescrita con ejemplo resuelto,
     confirmado correcto contra Supabase.
  2. `Consultar disponibilidad`: el `UNION ALL` contra `bloqueos_agenda`
     (ya marcado ✅ en el paso 5 de una sesión anterior) existía solo en un
     draft sin publicar — la versión activa en producción no lo tenía.
     Dueño publicó el draft, sin cambios de código.
  3. El AI Agent no comparaba de forma confiable una hora puntual pedida
     contra listas largas de `slots` (hasta 35 items) — un ajuste de solo
     prompt no alcanzó. Fix real: nuevo input `hora_deseada` en el trigger
     de "Consultar disponibilidad" + campo calculado
     `hora_deseada_disponible` en el nodo `Calcular slots libres` (código
     determinístico en vez de inferencia del modelo), `description` de la
     tool actualizada para citar ese campo. Un incidente de pegado (texto
     explicativo mezclado con el código JS) causó 3 fallos intermedios,
     diagnosticados y corregidos sobre la marcha, no relacionados al diseño.
  4. Chequeo cruzado de otros dentistas aplicado de forma inconsistente
     entre horas puntuales del mismo pedido (una hora sí, otra
     estructuralmente igual no). Reforzados los pasos 3-4 de la regla 1 de
     "Cerebro del agente" (`prompt-cerebro.md` → v9) para que el chequeo se
     repita por cada hora no disponible, no solo la primera. Un primer
     reintento pareció empeorar las cosas, pero se confirmó que era un
     artefacto de probar sobre una conversación con historial contaminado
     de intentos previos, no una regresión real — verificación limpia
     (ejecución `3061`) salió correcta y consistente en las tres horas
     pedidas.
- `prompt-cerebro.md` actualizado a v9 (regla 1, pasos 2-4) — texto
  verificado contra el `systemMessage` real del nodo `AI Agent` en n8n,
  idéntico.
- **Pendiente nuevo, no bloqueante**: `Call 'Consultar disponibilidad'` del
  workflow "Asesor Dentista" (usada en la regla 4, reagendar turno de
  paciente) no se actualizó con el mismo patrón `hora_deseada` — no fue la
  que falló en esta prueba, pero le falta el mismo fix para no repetir el
  bug 3 el día que se pruebe reagendar por esa vía.

## Pendiente

- **Paso 11** de `asesor-dentista.md` (documentación final): notas de nodo
  nuevas para "Asesor Dentista" (`nodos/nodos-Asesor dentista/`, carpeta
  todavía no existe), crear `index/index-Asesor dentista.md` y `project
  status/node-list-Asesor dentista.md`, marcar filas en `Acciones esperadas
  del agente.md`. Recién ahí se archiva el plan completo (`asesor-dentista.md`
  → `Archivo/Asesor dentista/planes/`).
- Alinear `Call 'Consultar disponibilidad'` de "Asesor Dentista" con el
  patrón `hora_deseada`/`hora_deseada_disponible` (ver "Hecho hoy" arriba).
- **Bloqueos visibles en Google Calendar — decisión 9, confirmada y
  diseñada**: Dueño confirmó evento-por-fila (no un evento único
  multi-día). Diseño completo ya escrito en `asesor-dentista.md` (decisión
  9 + sección de nodos) y `-proceso.md` (fuentes: `n8n_get_workflow` sobre
  "Agendar turno" para copiar el patrón real ya probado de creación de
  eventos, `list_tables` para confirmar que falta la columna
  `google_event_id` en `bloqueos_agenda`). Falta **aplicarlo en n8n**
  (Dueño en la UI, modo profesor) — ver paso 12 de `asesor-dentista.md`
  para el detalle nodo por nodo:
  1. `ALTER TABLE public.bloqueos_agenda ADD COLUMN google_event_id text;`
     (Dueño en el SQL Editor de Supabase).
  2. En "Bloquear horario" (`pysarHA4RAN2DVit`): cambiar el `RETURNING` de
     `Insertar bloqueo` (agregar `dentista_id, fecha, hora_inicio,
     hora_fin, motivo`), y agregar 3 nodos nuevos en cadena: `Buscar
     calendario del dentista` (Postgres) → `Crear evento de bloqueo en
     Google Calendar` (HTTP Request) → `Guardar google_event_id en
     bloqueo` (Postgres).
- Sigue sin resolver el pendiente de la sesión 2026-07-26 (más abajo, sin
  tocar): flujo "Calendario" nunca probado de punta a punta por chat.

## Decisiones abiertas

- Ninguna nueva sin resolver — evento-por-fila ya quedó confirmado.

## Próximo paso

- Guiar a Dueño (modo profesor, MCP de n8n en modo lectura) por el paso 12
  de `asesor-dentista.md`: primero el `ALTER TABLE` en Supabase, después
  los 3 nodos nuevos de "Bloquear horario", uno por uno, probando con un
  bloqueo real al final (confirmar el evento en el Google Calendar del
  dentista y el `google_event_id` guardado en `bloqueos_agenda`). Después
  de eso, seguir con el paso 11 (documentación final + archivado del plan).

---

# Handoff — 2026-08-10 (sesión Asesor Dentista — paso 7 verificado contra n8n)

## Hecho hoy

- **Verificación independiente del paso 7** (integración del "Asesor
  Dentista" al pipeline de "Cerebro del agente"): confirmado contra el
  workflow real en n8n (`5ap95dap1xBGUVTw`) vía `n8n_get_workflow` +
  `n8n_validate_workflow`, modo lectura. Todo coincide con el diseño de
  `asesor-dentista.md`: `If: ¿es dentista?` evalúa `rol == dentista`, rama
  `true` → `Call 'Asesor dentista'` (mapea los 6 inputs correctos, apunta a
  `ATCmt3cnHKezcwZw`, conecta a `Sanitizar formato` + `Execute a SQL
  query`), rama `false` → `AI Agent` de clientes sin cambios. `Call
  'Consultar agenda propia'` ya no existe en este workflow.
  `n8n_validate_workflow`: **0 errores** (solo warnings/sugerencias falsos
  positivos ya conocidos).
- **`systemMessage` de "Cerebro del agente"** confirmado sin la regla de
  agenda propia, reglas renumeradas 1-6, mención a dentista solo
  aclaratoria — coincide con el paso 8 documentado.
- **Hallazgo no documentado, pero correcto**: nodo `Edit Fields` (nuevo, no
  estaba en la especificación original del plan) entre la rama `false` del
  `If` y `AI Agent`, castea `conversationId`/`accountId` a tipo Number
  antes de que la tool `Call 'Derivar a dentista'` los use (esa tool los
  lee con `$json.accountId`/`$json.conversationId` en vez de referenciar
  `'Llamada de recepción'` directo, como decía el diseño original). Es una
  solución válida al mismo problema — pendiente reflejarlo en la sección de
  nodos de `asesor-dentista.md` recién en el paso 11 (documentación final),
  no bloquea nada.

## Pendiente

- Paso 7, 8, 8ter y 9 de `asesor-dentista.md` quedan confirmados como
  hechos (verificación de hoy corrobora lo que la sesión anterior ya había
  marcado ✅). Sigue pendiente el paso 10: prueba por chat real como
  dentista (agenda/bloqueo/cancelar/reagendar) — pospuesta a propósito a
  esta noche, cuando Dueño tenga a alguien real escribiendo como paciente
  mientras él responde como dentista. La parte paciente del paso 10 (y la
  derivación a dentista) ya está probada y verificada.
- Paso 11 (notas de nodo nuevas — incluir el `Edit Fields` recién
  encontrado —, actualizar `node-list`/`index`, marcar filas en `Acciones
  esperadas del agente.md`, archivar el plan) sigue sin tocar, a la espera
  del paso 10.
- Sigue sin resolver el pendiente de la sesión 2026-07-26 (más abajo, sin
  tocar): flujo "Calendario" nunca probado de punta a punta por chat.

## Decisiones abiertas

- Ninguna nueva sin resolver.

## Próximo paso

- Esperar la prueba de esta noche (paso 10, parte dentista). Si sale bien,
  seguir directo con el paso 11 (documentación final + archivado del plan).

---

# Handoff — 2026-08-10 (sesión Asesor Dentista — paso 6.8 probado y cerrado)

## Hecho hoy

- **Paso 6.8 completado**: se ejecutó el workflow "Asesor dentista"
  (`ATCmt3cnHKezcwZw`) suelto en n8n, probando las 4 reglas del
  `systemMessage` una por una con Dentista A (`dentista_id=9`) y turnos reales de
  prueba (agendados/cancelados durante la sesión vía WhatsApp real y
  Supabase). Las 4 confirmadas contra Supabase y Google Calendar: agenda
  (regla 1), bloqueo de un día (regla 2, fila en `bloqueos_agenda`
  correcta), cancelar (regla 3, turno correcto cancelado tras confirmación),
  reagendar (regla 4, turno movido a fecha/hora nueva). Detalle completo en
  `today's plan/asesor-dentista.md`, paso 6.8.
- **3 bugs reales de configuración encontrados y corregidos** (no eran del
  diseño del plan, sino de cómo quedó cargado el nodo `AI Agent` en n8n):
  1. `Postgres Chat Memory` → `Session Key` apuntaba a un campo inexistente
     (`{{ $json.sessionId }}` en vez de `{{ $json.conversationId }}`) —
     causaba `NodeOperationError: No session ID found` en toda ejecución.
  2. `Postgres Chat Memory` → `Context Window Length` en `5` en vez de `25`
     (valor de diseño del plan).
  3. Faltaba la tabla `tratamiento_id` en el `systemMessage` — sin ella, la
     tool "Consultar disponibilidad" (necesaria en la regla 4) no tenía
     forma de resolver ese parámetro y rompía con "The workflow did not
     return a response".
  Diagnóstico completo de cada uno (ejecuciones de n8n consultadas, queries
  de Supabase, cadena de causa-efecto) en
  `today's plan/asesor-dentista-proceso.md`, sección "2026-08-10".
- **2 refuerzos de prompt** (reglas 3 y 4), no bugs de configuración sino
  ambigüedad de instrucción que se vio en la práctica: el agente eligió un
  turno por su cuenta ante ambigüedad en vez de preguntar (reforzado: nunca
  elegir, solo avanzar si el turno queda identificado sin ambigüedad); y el
  agente confió en memoria vieja de una conversación anterior en vez de
  volver a consultar la agenda (reforzado: siempre re-llamar a "Consultar
  agenda propia" antes de cancelar/reagendar, aunque ya se haya llamado
  antes en la misma conversación).
- Todas las correcciones y refuerzos ya están reflejados en
  `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md` y pegados
  en el nodo `AI Agent` de n8n — no quedan cambios de prompt pendientes de
  aplicar.

## Pendiente

- Seguir `today's plan/asesor-dentista.md` desde el **paso 7**: integrar el
  "Asesor Dentista" al pipeline real de "Cerebro del agente" (que ya está en
  producción atendiendo pacientes) — insertar `If: ¿Es dentista?` y
  `Call 'Asesor Dentista'`, sacar la tool vieja de agenda propia, reconectar
  ramas. Pasos 8 (actualizar `systemMessage`/`prompt-cerebro.md`), 8bis
  (reemplazar "Dentech" por el nombre real de la clínica — bloqueante antes
  del paso 9, todavía sin confirmar si Dueño ya tiene el dato real), 9
  (activar los 3 workflows nuevos), 10 (probar por chat como dentista y como
  paciente) y 11 (documentación final y archivado del plan) siguen sin
  tocar.
- Sigue sin resolver el pendiente de la sesión 2026-07-26 (más abajo, sin
  tocar): flujo "Calendario" nunca probado de punta a punta por chat.

## Decisiones abiertas

- Ninguna nueva sin resolver.

## Próximo paso

- Retomar `today's plan/asesor-dentista.md` desde el paso 7: modificar
  "Cerebro del agente" en n8n (modo profesor, MCP en modo lectura) para
  enrutar por `rol` hacia el nuevo "Asesor Dentista". Antes de arrancar,
  confirmar con Dueño si ya tiene el nombre real de la clínica (paso 8bis),
  ya que conviene resolverlo en la misma tanda que se toca el prompt de
  "Cerebro del agente".

---

# Handoff — 2026-08-09 (sesión Asesor Dentista — paso 6 completo, falta probar)

## Hecho hoy

- **Paso 6.2 completado**: el `systemMessage` real del `AI Agent` de
  "Asesor dentista" (`ATCmt3cnHKezcwZw`) reemplazó al placeholder de
  prueba. Guardado también como referencia en
  `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md` (carpeta
  nueva, siguiendo el mismo patrón que `prompt de agentes/cerebro/`;
  documentada en el mapa de carpetas de `AGENTS.md`).
- **Pasos 6.3 a 6.7 completados**: las 5 tools del `AI Agent` conectadas y
  confirmadas contra n8n (`Consultar agenda propia`, `Bloquear horario`,
  `Cancelar turno (dentista)`, `Reagendar turno (dentista)`, `Consultar
  disponibilidad`), cada una con `dentista_id` fijo en
  `={{ $json.dentista_id }}` y el resto de los parámetros en modo IA según
  corresponda. `n8n_validate_workflow` sobre el workflow completo: **0
  errores** (los warnings/sugerencias que tira son falsos positivos
  conocidos, ver detalle en `asesor-dentista.md` paso 6.2/6.7).
- **Pendiente nuevo registrado**: paso 8bis agregado a "Próximos pasos" de
  `asesor-dentista.md` — reemplazar el dato de clínica genérico ("Dentech")
  del prompt por el nombre real antes de producción, mismo hallazgo que ya
  estaba trackeado en `today's plan/demo-secretaria.md`.

## Pendiente

- **Paso 6.8 (prueba manual del workflow "Asesor dentista" suelto)**:
  todavía no se ejecutó ninguna prueba. Dueño la va a retomar en otra
  sesión/chat. Queda armado un ejemplo de input de prueba para la regla 1
  (agenda) en `asesor-dentista.md`, paso 6.8 — probar cada regla
  (agenda/bloqueo/cancelar/reagendar) una por una, con un dentista real
  (Dentista A `dentista_id=9` o Dentista B `dentista_id=10`), antes de pasar al
  paso 7 (integrar en "Cerebro del agente", que ya está en producción).
- Después del 6.8 siguen los pasos 7, 8, 8bis, 9, 10, 11 de
  `asesor-dentista.md`, todos sin tocar.
- Sigue sin resolver el pendiente de la sesión 2026-07-26 (más abajo, sin
  tocar): flujo "Calendario" nunca probado de punta a punta por chat.

## Decisiones abiertas

- Ninguna nueva sin resolver.

## Próximo paso

- Retomar `today's plan/asesor-dentista.md` desde el paso 6.8: ejecutar el
  workflow "Asesor dentista" suelto en n8n (modo profesor, MCP en modo
  lectura) probando cada regla del prompt una por una, con el input de
  ejemplo ya armado para la regla 1.

---

# Handoff — 2026-08-09 (sesión Asesor Dentista — plan maestro + paso 2 probado)

## Hecho hoy

- **Mapeo "demo secretaria"** (`today's plan/demo-secretaria.md`,
  `-proceso.md`): comparación función por función de una secretaria de
  consultorio real contra el bot, separando lo estructural/bloqueante de la
  demo (2 hallazgos: contradicción ya resuelta en `prompt-cerebro.md`, y
  datos de la clínica todavía placeholder — sigue pendiente, Dueño junta los
  datos reales en una reunión con el consultorio dentro de unos días) de lo
  que puede quedar como roadmap.
- **Plan maestro del "Asesor Dentista" completo**, confirmado con Dueño:
  en vez de tratar cada función del lado dentista como iniciativa aislada,
  se armó la imagen completa y se partió en fases que no requieren rehacer
  trabajo entre sí. Documentado en `today's plan/asesor-dentista.md`
  (sección "Plan maestro") y en los 3 `futuras mejoras/*.md` relacionados:
  - **Fase 1 — Asesor Dentista básico** (agenda/bloqueo/cancelar/reagendar
    propios): la que se está construyendo ahora, ver "Pendiente" abajo.
  - **Fase 2 — Rol admin** (Dueño viendo cualquier agenda): confirmado
    alcance solo lectura, construcción diferida. Diseño de Fase 1 ya deja el
    input `rol` en el trigger del `Asesor Dentista` para no rehacer nada
    (`futuras mejoras/rol-admin-general.md`).
  - **Fase 3 — Reprogramación masiva**: confirmado alcance de
    **renegociación conversacional completa** (no solo notificar) — el bot
    negocia con cada paciente afectado por un bloqueo que pisa turnos ya
    confirmados. Necesita pieza nueva (mensajes salientes iniciados por el
    bot + estado conversacional), se retoma cuando Fase 1 esté en producción
    (`futuras mejoras/renegociacion-cascada-turnos.md`).
  - **Derivación activa**: mecanismo confirmado — mixto, etiqueta
    `necesita-dentista` en Chatwoot + aviso por canal externo (canal exacto
    sin definir). Construcción diferida
    (`futuras mejoras/derivacion-a-dentistas.md`).
  - Se dejó registrada también la razón del orden de construcción de Fase 1
    (piezas atómicas sueltas primero, integración en el agente después,
    tocar `Cerebro del agente` en producción al final) — ver "Próximos
    pasos" de `asesor-dentista.md`.
- **Paso 2 de Fase 1 construido y probado**: workflow "Bloquear horario"
  (id n8n `pysarHA4RAN2DVit`, 2 nodos, `n8n_validate_workflow` sin errores).
  Probado contra Supabase real con caso de un solo día y caso de rango
  multi-día (5 filas, horas puntuales solo en los extremos) — ambos
  correctos. Detalle completo en `asesor-dentista.md`, paso 2.

## Pendiente

- **Retomar Fase 1 desde el paso 3**: clonar "Cancelar turno" →
  "Cancelar turno (dentista)" (cambiar `cliente_id` por `dentista_id` en la
  query "Traer turno"), después paso 4 (mismo patrón con "Reagendar turno"),
  paso 5 (extender "Consultar disponibilidad" con el `UNION ALL` contra
  `bloqueos_agenda`) — los 3 nodos/queries ya están completamente escritos
  en `asesor-dentista.md`, listos para copiar/pegar guiando a Dueño en la
  UI de n8n (MCP en modo lectura, igual que hasta ahora).
- **Confirmar con Dueño si borrar el workflow duplicado** `Bloquear
  horario` viejo (id `GsDehwDC9UZrV8px`, 1 nodo, inactivo, intento suelto de
  2026-08-08) — no bloquea nada, solo puede confundir cuál es el bueno.
- Sigue sin resolver el pendiente de la sesión 2026-07-26 (más abajo, sin
  tocar): flujo "Calendario" nunca probado de punta a punta por chat.

## Decisiones abiertas

- Ninguna nueva sin resolver — las 3 decisiones de alcance del plan maestro
  (Fase 2 solo lectura, Fase 3 renegociación completa, derivación mixta) ya
  se cerraron con Dueño hoy.

## Próximo paso

- Guiar a Dueño (modo profesor, MCP de n8n en modo lectura) por el paso 3
  de `asesor-dentista.md`: clonar "Cancelar turno" → "Cancelar turno
  (dentista)".

---

# Handoff — 2026-08-08 (sesión Asesor Dentista — arrancando)

## Hecho hoy

- Cerrada del todo la etapa "Negociación de disponibilidad al agendar/
  reagendar" (ya venía probada en producción de una sesión anterior el
  mismo día): se dejó constancia en `resultados esperados/Acciones
  esperadas del agente.md` (filas #1/#2) y se archivó el plan a
  `Archivo/cerebro del agente/planes/2026-08-08.md` (+ `-proceso.md`).
  `today's plan/latest.md` y `-proceso.md` quedaron vacíos.
- Arrancado `today's plan/asesor-dentista.md` (flujo separado para que un
  dentista consulte/administre su agenda). **Paso 1 completo**: tabla
  `bloqueos_agenda` creada en Supabase (confirmada con `list_tables`, RLS
  habilitado, 0 filas) — SQL corrido por Dueño en el SQL Editor porque el
  MCP de Supabase está en modo solo lectura.
- **Cambio de diseño sobre la marcha, antes de tocar n8n**: Dueño preguntó
  si el plan original (una `fecha` única por bloqueo) soportaba bloquear
  varios días seguidos (ej. una semana de viaje). No lo soportaba. Se
  extendió el diseño del workflow "Bloquear horario" (todavía no armado en
  n8n) para aceptar `fecha_inicio`/`fecha_fin` en vez de `fecha`, con
  `hora_inicio`/`hora_fin` opcionales que aplican solo al primer/último día
  del rango (Dueño eligió esta opción sobre la alternativa más simple de
  bloquear siempre el día completo en los extremos — quiere precisión ahí).
  La tabla `bloqueos_agenda` no cambió, solo el insert (usa
  `generate_series`) y la regla 2 del `systemMessage` del futuro `Asesor
  Dentista`. Todo el detalle actualizado ya está reflejado en
  `today's plan/asesor-dentista.md` (sección "Decisiones" punto 7bis, nodo
  `Insertar bloqueo`, regla 2 del prompt, y "Verificación").

## Pendiente

- Resto del plan `asesor-dentista.md`, desde el **paso 2**: crear el
  workflow n8n "Bloquear horario" (2 nodos: trigger con 6 inputs +
  `Insertar bloqueo` con la query de `generate_series`, ambas ya escritas en
  el plan, listas para copiar/pegar en n8n). Pasos 3-11 siguen sin tocar
  (clonar `Cancelar turno`/`Reagendar turno` para dentista, extender
  `Consultar disponibilidad`, armar el workflow `Asesor Dentista`, enrutar
  desde `Cerebro del agente`, probar, documentar y archivar).
- Sigue sin resolver el pendiente de la sesión 2026-08-06 (más abajo, sin
  tocar): confirmar que `Call 'Cancelar turno'` mapea `cliente_id`.
- Sigue sin resolver el pendiente de la sesión 2026-07-26 (más abajo, sin
  tocar): flujo "Calendario" nunca probado de punta a punta por chat.

## Decisiones abiertas

- Ninguna nueva sin resolver — el único punto de diseño que estaba abierto
  (bloqueo multi-día) ya se cerró y quedó reflejado en el plan.

## Próximo paso

- Retomar `today's plan/asesor-dentista.md` desde el paso 2: guiar a Dueño
  (modo profesor, MCP de n8n en modo lectura) para armar el workflow
  "Bloquear horario" con el diseño ya definido (trigger de 6 inputs +
  nodo `Insertar bloqueo` con la query de `generate_series`, ambos
  copiables directo del plan).

---

# Handoff — 2026-08-07 (cierre: flujo "Limpieza de memoria" documentado)

## Hecho hoy

Cerrado el ciclo completo del bug de error 400 documentado abajo. La
hipótesis original de este handoff ("fila corrupta") quedó descartada en
una sesión posterior el mismo día: la causa real era que la ventana de 25
mensajes de `Postgres Chat Memory` podía cortar en medio de un par
`assistant(tool_calls)` → `tool`. Se diseñó, construyó y activó el workflow
`Limpieza - Purgar memoria n8n_chat_histories` (id n8n `JEBhk4uylKdWfKNZ`),
confirmado con **63 ejecuciones exitosas** en producción (cada 10 min,
desde 02:57 hasta 13:00). Documentado como flujo nuevo **"Limpieza de
memoria"**: `flows/Limpieza de memoria/`, `nodos/nodos-Limpieza de
memoria/` (6 notas), `index/index-Limpieza de memoria.md`, `project
status/node-list-Limpieza de memoria.md`. Plan archivado en
`Archivo/Limpieza de memoria/planes/2026-08-07.md` (+ `-proceso.md`).
`today's plan/latest.md` queda vacío, listo para la próxima tarea.

## Pendiente

- No resuelto el caso límite de una sesión que supera el umbral de 25
  mensajes *entre* dos corridas del Schedule Trigger (10 min) — riesgo bajo
  pero no nulo. Si el error 400 reaparece en producción, la alternativa más
  robusta (purgar al final de cada turno del AI Agent, no por Schedule)
  queda para una iteración futura — no es urgente ahora.
- Sigue sin resolver el pendiente de la sesión 2026-08-06 (más abajo, sin
  tocar): confirmar que `Call 'Cancelar turno'` mapea `cliente_id`.
- Sigue sin resolver el pendiente de la sesión 2026-07-26 (más abajo, sin
  tocar): flujo "Calendario" nunca probado de punta a punta por chat, y su
  documentación (`flows/Calendario/`, `nodos/nodos-Calendario/`,
  `index/index-Calendario.md`, `project status/node-list-Calendario.md`)
  sigue vacía.

## Próximo paso

- A elección de Dueño: probar el flujo "Calendario" de punta a punta (más
  viejo, ver sesión 2026-07-26 abajo), o seguir con la advertencia de
  seguridad detectada de paso en la auditoría de Supabase (RLS deshabilitado
  en `n8n_chat_histories`, no bloqueante, ver `latest-proceso.md` archivado).

---

# Handoff — 2026-08-07 (sesión debugging AI Agent — error 400 tool, hipótesis descartada)

## Hecho hoy

Dueño reportó un error en el `AI Agent` de "Cerebro del agente"
(`5ap95dap1xBGUVTw`). Diagnosticado sobre la ejecución real (id n8n `2029`,
`conversation_id = 7`, mensaje de prueba "intenta de nuevo... porfa"):

- **Error exacto**: `400 Invalid parameter: messages with role 'tool' must
  be a response to a preceeding message with 'tool_calls'.` — viene de
  OpenAI a través del nodo `OpenAI Chat Model`, no es un bug del nodo AI
  Agent en sí.
- **Se descartó que sea por la opción "Use responses API"** (que Dueño
  desactivó durante la sesión, `responsesApiEnabled: false` confirmado en el
  nodo). La ejecución `2024` ya fallaba con el mismo error **antes** de
  desactivarla (01:43) y la `2029` volvió a fallar **después** (01:48) — el
  toggle no tiene relación causal con el bug. Decisión: dejarla desactivada
  como quedó, pero no volver a tocarla en caliente (evita mezclar formatos
  de mensajes viejos/nuevos en el historial).
- **Causa real identificada**: el flujo tiene **dos historiales distintos**
  que no hay que confundir:
  - `mensajes_historial` (tabla propia, vía nodo "Traer historial de
    conversacion") → solo arma texto para el `systemMessage`, y es la que
    purga/resume el flujo `Limpieza - Resumir y purgar mensajes_historial`.
    No es la fuente del bug.
  - **`Postgres Chat Memory`** (nodo `memoryPostgresChat`, `sessionKey =
    conversation_id`, ventana 25 mensajes) → esta es la memoria real que
    arma LangChain y manda como array de `messages` a OpenAI. Nadie la
    audita ni la purga. El error indica que, para `session_id = '7'`, quedó
    guardado un mensaje `role: tool` sin el mensaje `assistant` con
    `tool_calls` que lo precede — probablemente porque una ejecución
    anterior se cortó a mitad de una llamada a herramienta (timeout, error
    de la tool, o el workflow se detuvo). Como la fila queda corrupta,
    cualquier reintento del paciente sobre esa misma conversación vuelve a
    fallar igual (consistente con que Dueño reintentó varias veces sin
    éxito).
- **No se pudo confirmar/arreglar en esta sesión** por falta de acceso
  directo a Supabase (sin MCP de base de datos conectado todavía).

## Pendiente — plan para la próxima sesión (con MCP de Supabase)

1. Confirmar el nombre real de la tabla que usa `Postgres Chat Memory`
   (default de LangChain: `n8n_chat_histories`, no confirmado todavía por
   SQL).
2. Inspeccionar la fila rota:
   ```sql
   SELECT id, message FROM n8n_chat_histories WHERE session_id = '7' ORDER BY id;
   ```
3. Confirmar visualmente el mensaje `"role":"tool"` sin un
   `"role":"assistant"` con `tool_calls` inmediatamente antes.
4. Desatascar la conversación de prueba borrando las filas rotas (o toda la
   sesión `7` si no importa perder ese historial):
   ```sql
   DELETE FROM n8n_chat_histories WHERE session_id = '7';
   ```
5. Verificación: volver a mandar un mensaje por chat sobre `conversation_id
   = 7` y confirmar que el AI Agent responde sin el error 400.
6. *(Opcional, no bloqueante)* Evaluar si conviene alguna protección a
   futuro para que un tool call cortado a mitad no deje la memoria en
   estado inconsistente — no se definió nada todavía, queda para discutir
   si el bug se repite.

## Decisiones abiertas

- `responsesApiEnabled` del nodo `OpenAI Chat Model`: queda **desactivada**,
  no tocar de nuevo sin motivo (ver "Hecho hoy").

## Próximo paso

- Empezar la próxima sesión conectando el MCP de Supabase, y seguir los
  pasos 1-5 de "Pendiente" arriba para confirmar y resolver la memoria
  corrupta de `conversation_id = 7`.

---

# Handoff — 2026-08-06 (sesión Reagendar turno)

## Bug encontrado hoy, pendiente de confirmar en n8n

`Call 'Cancelar turno'` (nodo `Call n8n Sub-Workflow Tool` en `Cerebro del
agente`) **no mapea `cliente_id`** en Workflow Inputs, pese a que el
trigger de `Cancelar turno` sí lo espera y la query "Traer turno" lo usa en
`WHERE t.cliente_id = $2`. Comparado contra `Call 'Agendar turno'` y `Call
'Consultar mis turnos'` (ambos sí fijan `cliente_id: {{
$('Preparar entrada').item.json.clienteId }}`), confirma que falta ese
campo. Efecto esperado: al invocarse desde una conversación real,
`cliente_id` llega `null`/vacío y la query nunca matchea → "Cancelar turno"
cae siempre en la rama "turno no encontrado", aunque el turno exista.
Instrucción de fix ya dada a Dueño en la sesión (agregar el campo fijo,
mismo patrón que las otras 2 tools). **Falta confirmar que Dueño lo
aplicó y probarlo por chat** (cancelar un turno real de punta a punta).

---

# Handoff — 2026-07-26 (sesión Calendario)

## Hecho hoy

- **Construidos y validados 2 workflows nuevos** (`validate_workflow`: 0
  errores en ambos):
  - `Cancelar turno` (id n8n `PG4C3sSwatVgIMjx`): Execute Workflow Trigger →
    Traer turno (join con `clientes` para `google_calendar_id`) → Marcar
    cancelado (update, solo `id`/`estado`) → Eliminar evento (Google
    Calendar delete). Bug corregido: la query original referenciaba
    `$('Cancelar turno')` (nombre del workflow, no de un nodo).
  - `Consultar mis turnos` (id n8n `SuvpnwCy2yUryDpF`): workflow nuevo, no
    estaba en el plan original. Se agregó porque "Cancelar turno" (y a
    futuro "Reagendar turno") necesitan el `turno_id` real, que el paciente
    nunca va a poder dar de palabra — el AI Agent llama primero a esta tool
    para mostrarle sus turnos vigentes y conseguir el id real. Decisión
    documentada en `today's plan/latest.md`, sección 2b.
- **Bug encontrado y corregido en `Consultar disponibilidad`** (ya existía
  de antes, sin probar): el campo del trigger se llamaba `dentista_id = 9`
  (con salto de línea, un valor de prueba tipeado dentro del nombre del
  campo) en vez de `dentista_id` — la query de "Turnos ocupados del día"
  quedaba siempre sin ese dato.
- **Conectadas las 4 tools construidas hasta ahora al AI Agent** de
  "Cerebro del agente" (`5ap95dap1xBGUVTw`):
  - `Preparar entrada`: se agregó `clienteId` a la salida (antes el AI Agent
    no tenía forma de saber el `cliente_id` real de quien escribe).
  - 4 nodos `Call n8n Sub-Workflow Tool`: Consultar disponibilidad, Agendar
    turno, Consultar mis turnos, Cancelar turno. Cada uno con su
    `Description` redactada. `cliente_id` queda **fijo** (nunca lo decide
    la IA) en los que lo necesitan; el resto de los campos los completa el
    modelo.
  - Bug corregido: `Call 'Cancelar turno'` había quedado con `turno_id`
    fijo en `0` en vez de en modo IA.
  - `prompt-cerebro.md` actualizado a v2: sin la restricción de "no puedo
    agendar/cancelar", con la tabla de los 4 dentistas → `dentista_id`
    (9-12) y la de tratamientos → `tratamiento_id` (solo `Consulta de
    prueba`, id 1, por ahora — no hay tratamientos reales cargados).
    "Reagendar turno" sigue sin conectar, se deriva a la clínica.
- **Ninguna prueba real todavía.** La nota de una sesión anterior decía que
  "Agendar turno" ya estaba "probado con datos reales de punta a punta" —
  Dueño confirmó que en realidad no se probó nunca. Corregido en
  `today's plan/latest.md`.

## Pendiente

1. **Dueño va a probar por WhatsApp/chat** — agendar y cancelar un turno de
   punta a punta — más tarde (fuera de esta sesión). Antes de esa prueba,
   confirmar en el editor de n8n que no haya cambios sin publicar en
   `Cerebro del agente` (se detectó que `versionId` de borrador y
   `activeVersionId` publicado no coincidían al revisar por MCP; no se pudo
   confirmar si ya se resolvió — la conexión del MCP falló al pedir la
   versión activa).
2. Una vez probado agendar/cancelar con éxito: completar el punto 6 del
   flujo de trabajo (nota de nodo por cada nodo agregado en
   `nodos/nodos-Calendario/`, actualizar `project status/node-list-Calendario.md`
   e `index/index-Calendario.md`, marcar ✅ en
   `resultados esperados/Acciones esperadas del agente.md` filas #1, #3, #4,
   #5). Recién ahí se archiva el plan (`today's plan/latest.md` →
   `Archivo/Calendario/planes/`).
3. Seguir con `Calendario - Reagendar turno` y `Calendario - Recordatorios`
   (Schedule Trigger + ventanas 24h/2h) — ver especificación completa en
   `today's plan/latest.md`, sección 3.
4. **Compartir los 4 calendarios con los dentistas** cuando se tengan sus
   emails — `futuras mejoras/compartir-calendarios-con-dentistas.md`.
5. Pendientes de sesiones previas que siguen abiertos (sin tocar hoy):
   - ~~Borrar manualmente la key de Redis `{conversation_id}_humano` de la
     conversación de prueba (2026-07-20).~~ **Resuelto por vencimiento
     natural (2026-08-05)**: la key tiene TTL de 900s (15 min, ver
     `Archivo/recepción de mensajes/nodes/26-marcar-humano-activo.md`) y
     pasaron más de dos semanas — ya expiró sola, no hacía falta borrarla a
     mano.
   - Evaluar a futuro limpieza periódica de `mensajes_historial` (no
     urgente).

## Próximo paso

- Esperar el resultado de la prueba de Dueño (agendar + cancelar por
  chat). Si algo falla, revisar primero si es un problema del sub-workflow
  llamado o de cómo el AI Agent completó los parámetros (ver
  `Description` y modo IA/fijo de cada campo en `Cerebro del agente`).
  Si sale bien, seguir con el punto 2 de "Pendiente" arriba.
