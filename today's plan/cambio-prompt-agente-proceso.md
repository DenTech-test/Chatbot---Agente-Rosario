# Proceso de investigación — 2026-08-17

### 1. Chequeo por código, no por otro LLM
Fuente: ejecuciones n8n `4717`/`4712`/`4724` (`n8n_executions`, action=get,
mode=summary) — confirmé nodo por nodo que en el turno donde el agente
alucinó "ocupado", ningún nodo `Call 'Consultar disponibilidad'` aparece en
la lista de nodos ejecutados. Mismo patrón ya visto en los síntomas 2 y 3
de este mismo plan (ejecuciones `4666`/`4667`/`4670` y `4681`). Cuatro de
cuatro incidentes reales son "no llamó a la herramienta", ninguno es
"la llamó pero interpretó mal el resultado" — de ahí que el chequeo se
limite a eso y no intente parsear qué dijo la herramienta.

### 2. Reintento interno con corrección antes de fallback
Fuente: decisión de Dueño en conversación, después de que le presenté las
dos opciones vía `AskUserQuestion` (rechazó la pregunta estructurada, pidió
aclaración en texto plano sobre si existía la opción de "aviso y
corrección interna" — coincidía con la opción 2 que ya había planteado,
solo hacía falta explicarla mejor).

### 3. AI Agent (reintento) sin memoria conectada
Fuente: lectura de `n8n_get_workflow` sobre "Cerebro del agente"
(`5ap95dap1xBGUVTw`) — nodo "Postgres Chat Memory"
(`@n8n/n8n-nodes-langchain.memoryPostgresChat`, `sessionIdType:
customKey`, `sessionKey: conversationId`). Confirmé el nombre real de la
tabla que usa (`n8n_chat_histories`, columnas `id`/`session_id`/`message`)
leyendo el workflow "Limpieza - Purgar memoria n8n_chat_histories"
(`JEBhk4uylKdWfKNZ`), que ya la consulta/purga con esas columnas exactas —
de ahí la certeza de que un segundo llamado al mismo nodo AI Agent
duplicaría filas ahí. También confirmé leyendo "Derivar a dentista"
(`z976901fyjbuhaBy`) que ese workflow solo agrega la etiqueta
`necesita-dentista` en Chatwoot (no pausa al bot ni lo deriva a un agente
humano automáticamente) — por eso el mensaje de fallback + aviso son dos
pasos separados y necesarios, no alcanza con derivar solo.
