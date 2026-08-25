# Proceso de investigación — 2026-08-09

### 1. Mapeo de funciones de secretaria vs. estado real del bot

Fuente: `AGENTS.md` (mapa de carpetas y flujo de trabajo del proyecto),
`CONTEXT.md` (objetivo y alcance del proyecto), `resultados esperados/
Acciones esperadas del agente.md` (tabla viva de acciones/estado),
`pickup/handoff/latest.md` (historial de sesiones recientes, incluye el
handoff 2026-08-08 sobre "Asesor Dentista" y "Bloquear horario"),
`Archivo/recepción de mensajes/index.md` y `Archivo/cerebro del agente/
index.md` (arquitectura documentada de ambos flujos activos), `futuras
mejoras/derivacion-a-dentistas.md` (estado de la derivación activa,
todavía sin mecanismo elegido).

Contrastado contra el estado real de n8n: `mcp__n8n-mcp__n8n_list_workflows`
(lista completa de workflows, confirma cuáles están `active: true` — ej.
"Bloquear horario" existe pero inactivo con 1 solo nodo, "Recordatorios de
Turnos (Polling 24h y 2h)" existe pero inactivo y viejo, de marzo) y
`mcp__n8n-mcp__n8n_get_workflow` (`mode: structure`) sobre `Cerebro del
agente` (id `5ap95dap1xBGUVTw`) para confirmar las 6 tools realmente
conectadas al `AI Agent`: Agendar turno, Reagendar turno, Cancelar turno,
Consultar disponibilidad, Consultar mis turnos, Consultar agenda propia.

### 2. Hallazgos bloqueantes encontrados

Fuente: `prompt de agentes/cerebro/prompt-cerebro.md` comparado directo
contra `mcp__n8n-mcp__n8n_get_workflow` (`mode: filtered`, `nodeNames:
["AI Agent"]`) sobre el mismo workflow — se confirmó que el `systemMessage`
desplegado en n8n es idéntico al archivo del proyecto, incluyendo el bloque
"EJEMPLOS" que contradice la Regla 1 (deriva por teléfono en vez de
agendar).

Para el bug de `cliente_id` en "Cancelar turno" reportado en el handoff
2026-08-06 (nunca confirmado como resuelto en handoffs posteriores): se
usó `mcp__n8n-mcp__n8n_get_workflow` (`mode: filtered`, `nodeNames: ["Call
'Cancelar turno'", "Call 'Agendar turno'", "Call 'Consultar mis turnos'"]`)
para inspeccionar el `workflowInputs` real del nodo `Call 'Cancelar
turno'` — se confirmó que `cliente_id` **ya está mapeado**
(`{{ $('Preparar entrada').item.json.clienteId }}`), por lo tanto el bug ya
fue corregido en algún momento posterior al handoff, solo que nunca se
actualizó la documentación ni se reprobó por chat.

### 3. Priorización propuesta

Síntesis propia a partir de los puntos 1 y 2 de arriba, sin consulta
adicional — la lógica fue separar "riesgo de verse roto frente a los
dentistas" (prompt contradictorio, datos inventados) de "función ausente
que se puede presentar como roadmap".
