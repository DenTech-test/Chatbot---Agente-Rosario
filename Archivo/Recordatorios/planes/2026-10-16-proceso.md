# Recordatorios configurables — investigación (2026-10-12)

Detalle de lo que se leyó para escribir `recordatorios-configurables.md`. Se
lee solo si hace falta revisar una decisión.

## Workflow viejo `Recordatorios de Turnos (Polling 24h y 2h)` (`UOo3hU205nVtblCs`)

Leído con `n8n-mcp` (con `n8n-nativo` no se puede: `availableInMCP: false`).
Tiene 8 nodos:
- Schedule cada 15 min;
- Google Sheets "Get Many Rows" (`$env.GSHEET_ID`);
- Code que normaliza fechas de la planilla y elige entre 24 h y 2 h con
  ventanas de 1 h;
- Switch v1 sin reglas;
- dos nodos de Twilio sin parámetros;
- dos Google Sheets "Update".

La única conexión que tiene es Switch → Twilio. No lee Supabase. Conclusión:
no sirve de base; se archiva al cerrar el plan nuevo.

## Base (lectura por MCP, 12/10)

- `turnos`: tiene `recordatorio_24h_enviado` y `recordatorio_2h_enviado`
  (boolean, default false), 5 de 39 filas en true (pruebas viejas). Estados
  que existen: `confirmado` 24, `cancelado` 11, `atendido` 3, `error` 1. Las
  columnas se nombran en los `Insertar turno` (`nodos/2-Paciente/Agendar
  turno/17-insertar-turno.md`, `nodos/3-Dentista/Agendar turno
  (dentista)/17-insertar-turno.md`) y en `config/esquema-base.sql`.
- `turnos` tiene un solo trigger, `registrar_evento_turno` (BEFORE). Escribe
  `turnos_eventos` con `creado`, `cambio_estado` y `reprogramado`, y vacía
  `modificado_por`. **No toca `updated_at`**. `turnos_eventos` tiene índice
  `(turno_id, created_at)`.
- `n8n_chat_histories`: `id` integer, `session_id` varchar, `message` jsonb.
  Un mensaje `ai` del agente se guarda como
  `{"type":"ai","content":"…","tool_calls":[],"additional_kwargs":{},"response_metadata":{},"invalid_tool_calls":[]}`.
- Roles: `n8n_app` y `postgres` con BYPASSRLS; `claude_pruebas` sin él.
  `claude_pruebas` no escribe en `n8n_chat_histories`.

## Cómo se le escribe al paciente hoy

`nodos/3-Dentista/Cancelar turno (dentista)/`, nodos 10-14:
- búsqueda de contacto (`contacts/search?q=`, credencial
  `Go0HhtlskCjSC2sV`);
- conversaciones del contacto;
- la más reciente por `last_activity_at`;
- POST de `messages` (credencial `FYcxpI51skYx27JV`);
- INSERT en `mensajes_historial`.

Se repite el mismo armado en `Agendar` y `Reagendar (dentista)`, y en `Vencer
renegociaciones`, que usa el `conversation_id` guardado en la renegociación.

## El Cerebro no ve `mensajes_historial`

- `nodos/2-Paciente/Cerebro del agente/15-ai-agent.md`: `text` =
  `$('Preparar entrada').item.json.chatInput`.
- `06-preparar-entrada.md` no usa `Traer historial de conversacion`: lo único
  que lo lee es `28-preparar-reintento.md` (grounding, apagado desde el 06/10).
- La memoria es `17-postgres-chat-memory.md` (`sessionKey` =
  `conversationId`, ventana 15).

Por eso la nota 14 de `Cancelar turno (dentista)` ("sin este registro, el
Cerebro no tendría en su contexto que el paciente ya fue avisado") describe
algo que no pasa. Va como tema 47 en `hallazgos-documentacion.md`.

## Costos y plantillas

`integrador-whatsapp.md` (bloque 1): desde el 1/10, Meta cobra cada aviso que
inicia el bot, desde el primero, a tarifa de utilidad (~US$0,012 en
Argentina). El mismo archivo pide "que los recordatorios no se manden dos
veces y que el de 2 h realmente sirva". De ahí salen la reserva antes de
mandar (decisión 5) y la regla de "creado antes del momento" (decisión 6).
