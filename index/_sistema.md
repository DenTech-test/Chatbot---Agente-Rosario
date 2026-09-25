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
dispare.

## Grupos

| Grupo | Qué hace | Índice |
|---|---|---|
| `1-Entrada` | Punto único de entrada de mensajes desde Chatwoot (WhatsApp): filtra, agrupa por debounce, normaliza texto/audio y entrega al Cerebro | `index/1-Entrada/_grupo.md` |
| `2-Paciente` | Agente conversacional del paciente ("Cerebro del agente") y sus 5 tools (agendar, reagendar, cancelar, consultar turnos, guardar nombre) | `index/2-Paciente/_grupo.md` |
| `3-Dentista` | Agente conversacional del dentista ("Asesor dentista"), sus tools de agenda/bloqueo, y los 3 clones "(dentista)" de agendar/cancelar/reagendar | `index/3-Dentista/_grupo.md` |
| `4-Compartidas` | Sub-workflows que usa más de un agente: `Consultar disponibilidad` y `Derivar a dentista` | `index/4-Compartidas/_grupo.md` |
| `5-Renegociación` | Fase 3 del plan maestro: negocia con el paciente afectado cuando un dentista bloquea una franja que pisa turnos confirmados | `index/5-Renegociación/_grupo.md` |
| `6-Calendar` | Único punto que centraliza la integración con Google Calendar (`Sincronizar turno con Calendar`) | `index/6-Calendar/_grupo.md` |
| `7-Stock` | Control de stock de insumos (aún sin documentar, ver `today's plan/documentacion-flujos.md`, `### L10`) | *(pendiente, L10)* |
| `8-Programados` | Mantenimiento que corre solo: 2 barridos de limpieza + el mini-flujo que avisa por Telegram cuando otro workflow falla | `index/8-Programados/_grupo.md` |

## Todas las llamadas entre workflows

| Desde (workflow → nodo) | Llama a (workflow, ID) | Tipo (Execute Workflow / toolWorkflow / errorWorkflow) |
|---|---|---|
| Recepción anterior → `Call 'Cerebro del agente'` | Cerebro del agente (`5ap95dap1xBGUVTw`) | Execute Workflow |
| Recepción anterior → `Call 'Cerebro del agente'1` | Cerebro del agente (`5ap95dap1xBGUVTw`) | Execute Workflow |
| Cerebro del agente → `Call 'Asesor dentista'` | Asesor dentista (`ATCmt3cnHKezcwZw`) | Execute Workflow |
| Cerebro del agente → `Call 'Renegociación de turno'` | Renegociación de turno (`qaIjHARdOqVI2nIt`) | Execute Workflow |
| Cerebro del agente → `Avisar dentista (verificación)` | Derivar a dentista (`z976901fyjbuhaBy`) | Execute Workflow — **desconectada** (cadena de grounding apagada, `today's plan/hallazgos-documentacion.md`, tema 3) |
| Cerebro del agente → `Call 'Agendar turno'` | Agendar turno (`mzjO31ZGj9opz0d4`) | toolWorkflow |
| Cerebro del agente → `Call 'Consultar mis turnos'` | Consultar mis turnos (`SuvpnwCy2yUryDpF`) | toolWorkflow |
| Cerebro del agente → `Call 'Cancelar turno'` | Cancelar turno (`PG4C3sSwatVgIMjx`) | toolWorkflow |
| Cerebro del agente → `Call 'Consultar disponibilidad'` | Consultar disponibilidad (`O0HPAy2gzbT3uveh`) | toolWorkflow |
| Cerebro del agente → `Call 'Reagendar turno'` | Reagendar turno (`ffX2QZ5G98mx0J4U`) | toolWorkflow |
| Cerebro del agente → `Call 'Derivar a dentista'` | Derivar a dentista (`z976901fyjbuhaBy`) | toolWorkflow |
| Cerebro del agente → `Call 'Guardar nombre completo'` | Guardar nombre completo (`2aHYnB21hGXWIoKQ`) | toolWorkflow |
| Agendar turno → `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`) | Execute Workflow |
| Reagendar turno → `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`) | Execute Workflow |
| Cancelar turno → `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`) | Execute Workflow |
| Asesor dentista → `Call 'Consultar agenda propia'` | Consultar agenda propia (`OiYh8KSPIoyxcnIX`) | toolWorkflow |
| Asesor dentista → `Call 'Bloquear horario'` | Bloquear horario (`pysarHA4RAN2DVit`) | toolWorkflow |
| Asesor dentista → `Call 'Cancelar turno (dentista)'` | Cancelar turno (dentista) (`dOYqA4iAM1OVenKT`) | toolWorkflow |
| Asesor dentista → `Call 'Reagendar turno (dentista)'` | Reagendar turno (dentista) (`lY33QUWMDnhzyZMX`) | toolWorkflow |
| Asesor dentista → `Call 'Consultar disponibilidad'` | Consultar disponibilidad (`O0HPAy2gzbT3uveh`) | toolWorkflow |
| Asesor dentista → `Call 'Consultar bloqueos propios'` | Consultar bloqueos propios (`939oGHOgnuYil45K`) | toolWorkflow |
| Asesor dentista → `Call 'Buscar paciente por nombre'` | Buscar paciente por nombre (`Tg36zktXWXiLjkjT`) | toolWorkflow |
| Asesor dentista → `Call 'Agendar turno (dentista)'` | Agendar turno (dentista) (`2LPXRyLlHfLdU4lH`) | toolWorkflow |
| Asesor dentista → `Call 'Consultar turnos afectados por bloqueo'` | Consultar turnos afectados por bloqueo (`PNAjDFEmBDfemoZP`) | toolWorkflow |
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
| Recepción anterior (`settings.errorWorkflow`) → Notificación de error | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Cerebro del agente (`settings.errorWorkflow`) → Notificación de error | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |

**Nota sobre `errorWorkflow`**: solo se confirmó `settings.errorWorkflow` en 3
workflows de los ~25 ya documentados (Recepción anterior y Cerebro del agente
sí lo tienen seteado; Agendar turno confirmó que no). El resto no se releyó
solo para chequear este campo — ver "A confirmar con Dueño" del node-list
(fila del 2026-09-25, `Notificación de error / Error Trigger`). No se agregó
ninguna fila más de `errorWorkflow` a la tabla de arriba porque no está
confirmado en el resto.

**Conteo**: 34 llamadas por nodo (16 Execute Workflow + 18 toolWorkflow) + 2
relaciones `errorWorkflow` confirmadas = 36 filas. `7-Stock` queda fuera de
este mapa hasta el L10 (incluye al menos `Asesor dentista → Call 'Stock'`, ya
listada arriba porque el nodo vive en "Asesor dentista", documentado en el
L5; las llamadas *dentro* de Stock se agregan recién en el L10).

## Historial de cambios
- 2026-09-25: `index/_sistema.md` creado en el L9, juntando las tablas "Cómo
  se llaman entre sí" de los 8 `_grupo.md` ya escritos (L1-L8) y el tipo de
  cada nodo (Execute Workflow / toolWorkflow) verificado contra las notas de
  nodo ya escritas, sin volver a leer n8n (baranda del L9: "sin MCP").
- 2026-09-25 (L9b): marcada la fila `Cerebro del agente → Avisar dentista
  (verificación)` como desconectada (cadena de grounding apagada, ver
  `today's plan/hallazgos-documentacion.md`, tema 3).
