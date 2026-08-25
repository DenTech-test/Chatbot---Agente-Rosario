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
