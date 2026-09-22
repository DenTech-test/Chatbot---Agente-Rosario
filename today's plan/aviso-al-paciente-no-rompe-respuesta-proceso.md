# Proceso de investigación — 2026-09-16

### 1. Marcar "On Error: Continue" en toda la cadena de aviso/historial de los 3 flujos
Fuente: `n8n-mcp` en modo lectura — `n8n_get_workflow` (`mode: structure`)
sobre `2LPXRyLlHfLdU4lH`, `dOYqA4iAM1OVenKT` y `lY33QUWMDnhzyZMX`, confirmando
que los 3 tienen un nodo de respuesta de éxito en paralelo a la cadena de
aviso/historial (no depende de ella). Confirmado empíricamente con
`n8n_executions` (`action: get`, `mode: error`/`summary`) sobre las
ejecuciones 8464 y 8465 del 2026-09-16: `Guardar aviso en historial
(reagendar dentista)` tiró `NodeOperationError` (bug de `$json.conversationId`
ya corregido aparte) y la ejecución completa del sub-workflow quedó en
`status: error`, con `Call 'Reagendar turno (dentista)'` devolviendo
`itemsOutput: 0` al workflow padre ("Asesor dentista") — es decir, el `AI
Agent` llamador nunca vio el dato de `Responder éxito`, solo la excepción.
