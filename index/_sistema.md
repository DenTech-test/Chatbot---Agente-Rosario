# Mapa del sistema

## Recorrido de un mensaje

WhatsApp (Chatwoot) → `Recepción anterior` (filtra, agrupa por debounce,
transcribe audio) → `Cerebro del agente` (paciente) o, si quien escribe es un
dentista, `Asesor dentista` (vía `Call 'Asesor dentista'` del Cerebro) → cada
agente llama a sus tools (agendar/reagendar/cancelar/consultar turnos,
bloquear agenda, derivar a Stock) → la respuesta vuelve al paciente/dentista
por el mismo hilo de Chatwoot. Un bloqueo de agenda puede además disparar la
cascada de `5-Renegociación` (`Detectar turnos afectados` → `Renegociación de
turno`, que el Cerebro deriva mientras la negociación siga `pendiente`).
`6-Calendar` (`Sincronizar turno con Calendar`) es el único punto que habla
con Google Calendar; `8-Programados` corre solo, sin que ningún mensaje lo
dispare. `7-Stock` mezcla las dos formas: el dentista le escribe al Asesor,
que pasa a `Stock` lo que su clasificador marca como stock; y 6 crons (apagados hasta el paso 46): 3 le escriben ellos
al dentista por Chatwoot (cierre de día, pregunta por turno terminado y
recuento), uno cierra turnos sin avisar (barrido) y dos refrescan la planilla y
arman la lista de compra.

Al resolver una charla, Chatwoot dispara `Devolver charla al bot` (`bT36b1QCEpSZhNfr`, grupo `1-Entrada`): quita el silencio de Redis, la asignación y necesita-dentista. No invoca al Cerebro; el próximo mensaje vuelve a entrar por Recepción. La asignación de una derivación permite continuar al bot mientras exista la etiqueta y no haya silencio humano.

## Grupos

| Grupo | Qué hace | Índice |
|---|---|---|
| `1-Entrada` | Entrada desde Chatwoot: Recepción filtra y entrega mensajes al Cerebro; Devolver charla al bot libera la charla al resolverla | `index/1-Entrada/_grupo.md` |
| `2-Paciente` | Agente conversacional del paciente ("Cerebro del agente") y sus 6 tools del grupo (agendar, reagendar, cancelar, consultar turnos y precios, guardar nombre) | `index/2-Paciente/_grupo.md` |
| `3-Dentista` | Agente conversacional del dentista ("Asesor dentista"), sus tools de agenda/bloqueo, y los 3 clones "(dentista)" de agendar/cancelar/reagendar | `index/3-Dentista/_grupo.md` |
| `4-Compartidas` | Sub-workflows que usa más de un agente: `Consultar disponibilidad`, `Derivar a dentista`, `Avisar derivación a dentista` y `Avisar al paciente` (publicado) | `index/4-Compartidas/_grupo.md` |
| `5-Renegociación` | Fase 3 del plan maestro: negocia con el paciente afectado cuando un dentista bloquea una franja que pisa turnos confirmados | `index/5-Renegociación/_grupo.md` |
| `6-Calendar` | Único punto que centraliza la integración con Google Calendar (`Sincronizar turno con Calendar`) | `index/6-Calendar/_grupo.md` |
| `7-Stock` | Control de stock de insumos: agente Stock (lo deriva el Asesor dentista) con sus 8 tools, la planilla espejo de Google Sheets, la lista de compra y 6 crons (planilla, lista de compra, cierre de día, barrido, pregunta por turno terminado, recuento; hoy apagados a propósito hasta el paso 46) | `index/7-Stock/_grupo.md` |
| `8-Programados` | 2 barridos de limpieza, Notificación de error y Enviar recordatorios de turnos (cada 15 min; BORRADOR sin publicar y APAGADO hasta salida) | `index/8-Programados/_grupo.md` |

## Todas las llamadas entre workflows

| Desde (workflow → nodo) | Llama a (workflow, ID) | Tipo (Execute Workflow / toolWorkflow / errorWorkflow) |
|---|---|---|
| Recepción anterior → `Call 'Cerebro del agente'` | Cerebro del agente (`5ap95dap1xBGUVTw`) | Execute Workflow |
| Devolver charla al bot → `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Recepción anterior → `Call 'Cerebro del agente'1` | Cerebro del agente (`5ap95dap1xBGUVTw`) | Execute Workflow |
| Cerebro del agente → `Call 'Asesor dentista'` | Asesor dentista (`ATCmt3cnHKezcwZw`) | Execute Workflow |
| Cerebro del agente → `Call 'Renegociación de turno'` | Renegociación de turno (`qaIjHARdOqVI2nIt`) | Execute Workflow |
| Cerebro del agente → `Avisar dentista (verificación)` | Derivar a dentista (`z976901fyjbuhaBy`) | Execute Workflow — **desconectada** (cadena de grounding apagada, `today's plan/hallazgos-documentacion.md`, tema 3) |
| Cerebro del agente → `Call 'Agendar turno'` | Agendar turno (`mzjO31ZGj9opz0d4`) | toolWorkflow |
| Cerebro del agente → `Call 'Consultar mis turnos'` | Consultar mis turnos (`SuvpnwCy2yUryDpF`) | toolWorkflow |
| Cerebro del agente → `Call 'Consultar precios'` | Consultar precios (`8zsPQItpmQqBjxc6`) | toolWorkflow |
| Cerebro del agente → `Call 'Cancelar turno'` | Cancelar turno (`PG4C3sSwatVgIMjx`) | toolWorkflow |
| Cerebro del agente → `Call 'Consultar disponibilidad'` | Consultar disponibilidad (`O0HPAy2gzbT3uveh`) | toolWorkflow |
| Cerebro del agente → `Call 'Reagendar turno'` | Reagendar turno (`ffX2QZ5G98mx0J4U`) | toolWorkflow |
| Cerebro del agente → `Call 'Derivar a dentista'` | Derivar a dentista (`z976901fyjbuhaBy`) | toolWorkflow |
| Cerebro del agente → `Call 'Guardar nombre completo'` | Guardar nombre completo (`2aHYnB21hGXWIoKQ`) | toolWorkflow |
| Derivar a dentista → `Call 'Avisar derivación a dentista'` | Avisar derivación a dentista (`pU7IB0AHZpsh0brO`) | Execute Workflow — `waitForSubWorkflow: false` |
| Agendar turno → `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`) | Execute Workflow |
| Reagendar turno → `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`) | Execute Workflow |
| Cancelar turno → `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`) | Execute Workflow |
| Cancelar turno → `Call 'Avisar cambio al dentista'` | Avisar cambio al dentista (`30sSU3xC2lEeiRWb`) | Execute Workflow; asíncrono (`waitForSubWorkflow: false`), publicado; verificado 2026-11-10 |
| Asesor dentista → `Call 'Consultar agenda propia'` | Consultar agenda propia (`OiYh8KSPIoyxcnIX`) | toolWorkflow |
| Asesor dentista → `Call 'Bloquear horario'` | Bloquear horario (`pysarHA4RAN2DVit`) | toolWorkflow |
| Asesor dentista → `Call 'Cancelar turno (dentista)'` | Cancelar turno (dentista) (`dOYqA4iAM1OVenKT`) | toolWorkflow |
| Asesor dentista → `Call 'Reagendar turno (dentista)'` | Reagendar turno (dentista) (`lY33QUWMDnhzyZMX`) | toolWorkflow |
| Asesor dentista → `Call 'Consultar disponibilidad'` | Consultar disponibilidad (`O0HPAy2gzbT3uveh`) | toolWorkflow |
| Asesor dentista → `Call 'Consultar bloqueos propios'` | Consultar bloqueos propios (`939oGHOgnuYil45K`) | toolWorkflow |
| Asesor dentista → `Call 'Buscar paciente por nombre'` | Buscar paciente por nombre (`Tg36zktXWXiLjkjT`) | toolWorkflow |
| Asesor dentista → `Call 'Agendar turno (dentista)'` | Agendar turno (dentista) (`2LPXRyLlHfLdU4lH`) | toolWorkflow |
| Asesor dentista → `Call 'Consultar turnos afectados por bloqueo'` | Consultar turnos afectados por bloqueo (`PNAjDFEmBDfemoZP`) | toolWorkflow |
| Asesor dentista → `Call 'Stock'2` | Stock (`p3z8kXAtFMURi26C`) | Execute Workflow |
| Asesor dentista → `Call 'Stock'` | Stock (`p3z8kXAtFMURi26C`) | Execute Workflow |
| Bloquear horario → `Call 'Detectar turnos afectados'` | Detectar turnos afectados (`QQNHlE4sFH5Lt74l`) | Execute Workflow |
| Agendar turno (dentista) → `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`) | Execute Workflow |
| Cancelar turno (dentista) → `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`) | Execute Workflow |
| Reagendar turno (dentista) → `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`) | Execute Workflow |
| Detectar turnos afectados → `Call 'Renegociación de turno'` | Renegociación de turno (`qaIjHARdOqVI2nIt`) | Execute Workflow |
| Renegociación de turno → `Call 'Consultar disponibilidad'` | Consultar disponibilidad (`O0HPAy2gzbT3uveh`) | toolWorkflow |
| Renegociación de turno → `Call 'Reagendar turno'` | Reagendar turno (`ffX2QZ5G98mx0J4U`) | toolWorkflow |
| Renegociación de turno → `Call 'Cancelar turno (renegociación)'` | Cancelar turno (renegociación) (`D13joDImr3hO0bnL`) | toolWorkflow |
| Cancelar turno (renegociación) → `Call 'Cancelar turno'` | Cancelar turno (`PG4C3sSwatVgIMjx`) | Execute Workflow |
| Vencer renegociaciones → `Call 'Cancelar turno'` | Cancelar turno (`PG4C3sSwatVgIMjx`) | Execute Workflow |
| Stock → `Call 'Consultar stock'` | Consultar stock (`BcSkTYcF7NFZAuyK`) | toolWorkflow |
| Stock → `Call 'Ajustar stock'` | Ajustar stock (`EDgQdsBlFBtw5kWW`) | toolWorkflow |
| Stock → `Call 'Consultar turnos pendientes de cierre'` | Consultar turnos pendientes de cierre (`JJPA73cGR1wTesUs`) | toolWorkflow |
| Stock → `Call 'Registrar cierre de día'` | Registrar cierre de día (`fsXcGxrDrZO6IbQS`) | toolWorkflow |
| Stock → `Call 'Registrar recuento'` | Registrar recuento (`dMjF0o2XoLA8Ykgn`) | toolWorkflow |
| Stock → `Call 'Agregar insumo'` | Agregar insumo (`8vA87uY3ucUcZoJ7`) | toolWorkflow |
| Ajustar stock → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Execute Workflow |
| Registrar cierre de día → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Execute Workflow |
| Registrar recuento → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Execute Workflow |
| Agregar insumo → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Execute Workflow |
| Actualizar planilla de stock → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Execute Workflow |
| Generar lista de compra (borrador sin publicar, paso 46) → `Call 'Generar lista de compras'` | Generar lista de compras (`01UuCF3kex78L22W`) | Execute Workflow |
| Enviar cierre de día → `Call 'Consultar turnos pendientes de cierre'` | Consultar turnos pendientes de cierre (`JJPA73cGR1wTesUs`) | Execute Workflow |
| Preguntar por turno terminado → `Call 'Consultar turnos pendientes de cierre'` | Consultar turnos pendientes de cierre (`JJPA73cGR1wTesUs`) | Execute Workflow |
| Barrido de turnos sin confirmar → `Call 'Registrar cierre de día'` | Registrar cierre de día (`fsXcGxrDrZO6IbQS`) | Execute Workflow |
| Recepción anterior (`settings.errorWorkflow`) → Notificación de error | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Cerebro del agente (`settings.errorWorkflow`) → Notificación de error | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Vencer renegociaciones (`settings.errorWorkflow`) → Notificación de error | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Avisar derivación a dentista (`settings.errorWorkflow`) → Notificación de error | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Stock → `Call 'Consultar listas de compra'` | Consultar listas de compra (`27GBsHNEeRAzJe98`) | toolWorkflow |
| Stock → `Call 'Registrar compra'` | Registrar compra (`nYSR0XPXOvnZEz0b`) | toolWorkflow |
| Sincronizar pantalla de stock → `Call 'Avisar críticos'` | Avisar críticos (`GQnLCLDo45VTzuBd`) | Execute Workflow |
| Registrar compra → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Execute Workflow |
| Registrar compra → `Call 'Avisar a dentistas del consultorio'` | Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`) | Execute Workflow |
| Avisar críticos → `Call 'Avisar a dentistas del consultorio'` | Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`) | Execute Workflow |
| Generar lista de compra (borrador sin publicar, paso 46) → `Call 'Avisar a dentistas del consultorio'` | Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`) | Execute Workflow |
| Generar lista de compra (borrador sin publicar, paso 46) → `Call 'Avisar a dentistas del consultorio'1` | Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`) | Execute Workflow |
| Generar lista de compra (borrador sin publicar, paso 46) → `Call 'Avisar críticos'` | Avisar críticos (`GQnLCLDo45VTzuBd`) | Execute Workflow |
| Avisar a dentistas del consultorio (`settings.errorWorkflow`) → Notificación de error | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Registrar compra (`settings.errorWorkflow`) → Notificación de error | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Avisar críticos (`settings.errorWorkflow`) → Notificación de error | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Agendar turno (dentista) (`2LPXRyLlHfLdU4lH`, publicado) → `Call 'Avisar al paciente'` | Avisar al paciente (`JZEfWBgoX5MWKhxJ`) | Execute Workflow; espera el resultado (`waitForSubWorkflow: true`) |
| Cancelar turno (dentista) (`dOYqA4iAM1OVenKT`, publicado) → `Call 'Avisar al paciente'` | Avisar al paciente (`JZEfWBgoX5MWKhxJ`) | Execute Workflow; espera el resultado (`waitForSubWorkflow: true`) |
| Reagendar turno (dentista) (`lY33QUWMDnhzyZMX`, publicado) → `Call 'Avisar al paciente'` | Avisar al paciente (`JZEfWBgoX5MWKhxJ`) | Execute Workflow; espera el resultado (`waitForSubWorkflow: true`) |
| Avisar demora a pacientes (`Yjdh37M8CtBZx34R`, borrador sin publicar, apagado) → `Call 'Avisar al paciente'` | Avisar al paciente (`JZEfWBgoX5MWKhxJ`) | Execute Workflow; espera el resultado (`waitForSubWorkflow: true`) |
| Avisar cambio al dentista (`30sSU3xC2lEeiRWb`, publicado) → `Call 'Avisar al paciente'` | Avisar al paciente (`JZEfWBgoX5MWKhxJ`) | Execute Workflow; espera el resultado (`waitForSubWorkflow: true`) |
| Agendar turno (`mzjO31ZGj9opz0d4`) → `Call 'Avisar cambio al dentista'` | Avisar cambio al dentista (`30sSU3xC2lEeiRWb`) | Execute Workflow; asíncrono (`waitForSubWorkflow: false`), publicado |
| Reagendar turno (`ffX2QZ5G98mx0J4U`) → `Call 'Avisar cambio al dentista'` | Avisar cambio al dentista (`30sSU3xC2lEeiRWb`) | Execute Workflow; asíncrono (`waitForSubWorkflow: false`, `onError: continueRegularOutput`), publicado; verificado 2026-11-11 |
| Enviar recordatorios de turnos (borrador sin publicar, apagado hasta la salida) → `Call 'Avisar al paciente'` | Avisar al paciente (`JZEfWBgoX5MWKhxJ`) | Execute Workflow — `waitForSubWorkflow: true` |
| Avisar al paciente (`settings.errorWorkflow`) → Notificación de error | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Enviar recordatorios de turnos (borrador; `settings.errorWorkflow`) → Notificación de error | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Enviar recuento (borrador apagado, paso 46) → `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Enviar cierre de día (borrador apagado, paso 46) → `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Preguntar por turno terminado (borrador apagado, paso 46) → `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Barrido de turnos sin confirmar (borrador apagado, paso 46) → `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Actualizar planilla de stock (borrador apagado, paso 46) → `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Generar lista de compra (borrador apagado, paso 46) → `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |

**Nota sobre `errorWorkflow`**: el 2026-10-08 se confirmó en n8n-nativo la nueva relación `Vencer renegociaciones → Notificación de error` (`settings.errorWorkflow = GauPCQRT2vpzfG9C`, tanda 2). La revisión inicial solo confirmó `settings.errorWorkflow` en 3
workflows (antes de sumar el aviso asíncrono de esta tanda) de los ~25 ya documentados (Recepción anterior y Cerebro del agente
sí lo tienen seteado; Agendar turno confirmó que no). El resto no se releyó
solo para chequear este campo — ver "A confirmar con Dueño" del node-list
(fila del 2026-09-25, `Notificación de error / Error Trigger`). Avisar derivación a dentista sumó la cuarta relación confirmada. En esta documentación se confirmaron otras tres: Avisar a dentistas del consultorio, Registrar compra y Avisar críticos. Avisar al paciente y Enviar recordatorios de turnos también lo tienen configurado; el segundo solo en borrador. Las demás no se releyeron.

**Conteo**: 32 Execute Workflow + 28 toolWorkflow + 16 relaciones errorWorkflow. Las filas de los seis crons de Stock describen borradores apagados hasta el paso 46; las relaciones fuera del alcance mantienen su última verificación.

## Historial de cambios
- 2026-10-18: nueva llamada del Cerebro a Consultar precios, contrastada con n8n-nativo publicado; consulta de lectura sin llamadas a otros workflows.
- 2026-09-25: `index/_sistema.md` creado en el L9, juntando las tablas "Cómo
  se llaman entre sí" de los 8 `_grupo.md` ya escritos (L1-L8) y el tipo de
  cada nodo (Execute Workflow / toolWorkflow) verificado contra las notas de
  nodo ya escritas, sin volver a leer n8n (baranda del L9: "sin MCP").
- 2026-09-25 (L9b): marcada la fila `Cerebro del agente → Avisar dentista
  (verificación)` como desconectada (cadena de grounding apagada, ver
  `today's plan/hallazgos-documentacion.md`, tema 3).
- 2026-09-28 (L10c): agregadas las 15 llamadas de `7-Stock` (tools de "Stock", sincronización de la planilla, lista de compra y llamadas de los crons), leídas de los index y `workflow.md` de L10a/L10b y de los 4 crons de L10c; la fila del grupo `7-Stock` deja de estar pendiente. `Asesor dentista → Call 'Stock'` ya estaba (L5).
- 2026-09-28 (L11): puesta al día de 6 workflows (Asesor dentista, Consultar agenda propia, Consultar bloqueos propios, Consultar mis turnos, Reagendar turno, Reagendar turno (dentista)); las llamadas entre workflows no cambiaron.
- 2026-10-01: puesta al día de los escalones 0-4 del plan de tokens (Asesor dentista, Stock, Cerebro del agente, Renegociación de turno, Recepción anterior, Limpieza - Resumir y purgar mensajes_historial). Única llamada nueva entre workflows: `Asesor dentista → Call 'Stock'2`.
- 2026-10-08: tanda 2 — Vencer renegociaciones incorpora Notificación de error como `errorWorkflow`, confirmado contra el workflow real publicado.

- 2026-10-12: tanda-renegociacion; Derivar llama sin esperar a Avisar derivación a dentista, que usa Notificación de error como errorWorkflow. Ambas relaciones verificadas contra la versión publicada.

- 2026-10-15: stock-lista-y-criticos: 4 workflows nuevos, 9 llamadas nuevas (2 tools de Stock, 1 de Sincronizar, 2 de Registrar compra, 1 de Avisar críticos y 3 del cron en borrador); 3 errorWorkflow propios nuevos. Generar lista de compra sigue sin publicar hasta paso 46.

- 2026-10-16: recordatorios-configurables; Avisar al paciente publicado y Enviar recordatorios de turnos en borrador apagado hasta salida. Llamada y errorWorkflow de ambos contrastados con n8n-nativo.

- 2026-10-20: entrada externa Chatwoot → Devolver charla al bot, y su errorWorkflow, confirmados en el publicado; no agrega Execute Workflow ni toolWorkflow.

- 2026-10-26: llamadas al aviso compartido verificadas con n8n-nativo; se distingue lo publicado de los borradores apagados.

- 2026-11-03: tanda 4; los seis crons en borrador apagado tienen `settings.errorWorkflow = GauPCQRT2vpzfG9C`, verificado en n8n-nativo. Hasta el paso 46 no se publican ni ejecutan automáticamente.
