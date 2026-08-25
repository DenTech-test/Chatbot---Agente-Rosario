# Proceso de investigación — 2026-08-23

Un ítem por cada decisión de la sección "Decisiones" de
`fix-enrutamiento-renegociacion.md`, mismo orden y título corto.

### 1. Guardia de "primera respuesta", no clasificador por IA en cada mensaje

- `mcp__n8n-mcp__n8n_executions` (`action:list`, `workflowId:
  5ap95dap1xBGUVTw`, luego `action:get`, `id:6189` y `id:6194`, `mode:full`)
  confirmó la secuencia real: mensaje de Dueño pidiendo turno nuevo →
  `Buscar renegociación activa` encontró `id:15, turno_id:66` → derivó a
  "Renegociación de turno" en las dos ejecuciones.
- `mcp__n8n-mcp__n8n_executions` sobre `qaIjHARdOqVI2nIt` (`id:6190`,
  `id:6195`, `mode:full`) confirmó que el `AI Agent` de "Renegociación de
  turno" recibió `turno_id:66` como dato fijo (no inventado) e hizo el
  reagendo real vía `Call 'Reagendar turno'`.
- SQL directo sobre `turnos` (`mcp__supabase__execute_sql`) confirmó que el
  turno `66` tenía `fecha:'2024-06-25'` (dos años desalineado) — dato viejo
  de prueba, no repetible: no requiere fix de código.
- SQL sobre `renegociaciones_activas` confirmó `id:15, turno_id:66,
  motivo:'vacaciones', estado:'resuelta'` (se resolvió justo en la
  ejecución `6195`) y otra fila `id:13, turno_id:67, estado:'pendiente'`
  desde el 18/08 — evidencia de que el problema no es puntual, cualquier
  mensaje futuro de ese cliente la habría vuelto a interceptar. Dueño borró
  ambas filas manualmente después de esta conversación.
- `mcp__n8n-mcp__n8n_get_workflow` (`id:5ap95dap1xBGUVTw`, `mode:filtered`,
  `nodeNames:["Buscar renegociación activa","If: ¿tiene renegociación
  activa?","Call 'Renegociación de turno'"]`) trajo la query real (nodo 23,
  sin filtro de fecha/recencia) y la condición real del `If` (nodo 24,
  `$json.id !== undefined` sin ningún chequeo de contenido del mensaje) —
  confirma el bug de diseño tal cual se sospechaba.
- Lectura de `nodos/nodos-Renegociación de turno/24-if-tiene-renegociacion-activa.md`
  y `23-buscar-renegociacion-activa.md`: notas ya escritas coinciden
  exactamente con la config real leída por MCP — sin discrepancias.
- Referencia de por qué se descarta un clasificador por IA en cada mensaje:
  memoria de sesiones previas (`project_plan_manejo_errores_agente`,
  `project_plan_cambio_prompt_agente`) — las reglas 9/10 del prompt del
  Cerebro nunca se aplicaron en la práctica pese a estar escritas, precedente
  de que depender del juicio del modelo para reglas de control de flujo no es
  confiable en este proyecto. También la propia `Verificar grounding` (nodo
  de "Cerebro del agente", código real leído vía `n8n_get_workflow` filtered)
  usa regex/heurística determinística, no una llamada a IA, para el mismo
  tipo de decisión de control.

### 2. El caso "se retoma más tarde" ya lo cubren las herramientas genéricas existentes

- `mcp__n8n-mcp__n8n_get_workflow` (`id:5ap95dap1xBGUVTw`, `mode:filtered`,
  `nodeNames:["Call 'Reagendar turno'","Call 'Consultar disponibilidad'"]`)
  confirmó que ambas ya son tools genéricos del `AI Agent` principal (no
  exclusivos de "Renegociación de turno"), con `turno_id`/`dentista_id`
  resueltos vía `$fromAI(...)` — el modelo puede completarlos solo si tiene
  el dato en contexto (de ahí la nota de la decisión 3).
- `index/index-Renegociación de turno.md`, sección "Auto-resolución al
  reagendar": confirma que `Cerrar renegociación si corresponde` vive en el
  workflow "Reagendar turno" (`ffX2QZ5G98mx0J4U`) y corre siempre que se
  reagenda ese `turno_id`, sin importar qué camino disparó el reagendo — por
  eso no hace falta un mecanismo de cierre nuevo para el camino "agente
  principal resuelve directo".

### 3. Nota de contexto en vez de silencio total

- `mcp__n8n-mcp__n8n_get_workflow` (`nodeNames:["Edit Fields","Preparar
  entrada"]`, `mode:filtered`) confirmó la estructura real de `Edit Fields`
  (`n8n-nodes-base.set`, ya con `conversationId`/`accountId`) como el punto
  de inserción natural — es el único nodo que recibe control en la rama
  `false` del `If`, antes del `AI Agent`.
- El campo `motivo` y `fecha`/`hora_inicio` del turno no estaban en el
  `SELECT` original de `Buscar renegociación activa` (nodo 23) — hubo que
  sumarlos a la query para poder armar la nota sin queries adicionales.
- Confirmado con `mcp__n8n-mcp__n8n_get_workflow` (`mode:structure`,
  `id:5ap95dap1xBGUVTw`) que `Edit Fields` conecta directo a `AI Agent`, sin
  nodos intermedios — la nota llega sin transformación extra.
- No se leyó el `systemMessage` completo del `AI Agent` (nodo pesado, ya
  documentado en memoria como reestructurado v18→v19) para no inflar el
  contexto de esta sesión — el punto exacto de interpolación de
  `notaRenegociacionPendiente` queda pendiente de confirmar en modo profesor,
  citado explícitamente en `latest.md`.

## Contexto adicional de exploración

- Agente `Explore` (fork async) leyó `AGENTS.md` completo, la plantilla de
  planes (`guías de escritura/3. plans/readme-plans.md`), y confirmó que la
  documentación de "Renegociación de turno" vive repartida en
  `Archivo/Renegociación de turno/` (índice/flow archivados) pero
  `nodos/nodos-Renegociación de turno/` sigue activo (no archivado) — posible
  inconsistencia entre el índice ("implementado") y el estado real de las
  carpetas, no confirmada ni resuelta en esta tarea (fuera de alcance).
- `today's plan/latest.md` tenía un plan activo distinto (duración custom de
  turnos, "Asesor Dentista") sin terminar — por eso este plan se escribió con
  nombre propio (`fix-enrutamiento-renegociacion.md`) en vez de pisar
  `latest.md`, siguiendo el mismo patrón ya usado por otros archivos sueltos
  de esta misma carpeta (ej. `bloqueos-dentista.md`, `renegociacion-turnos.md`).
