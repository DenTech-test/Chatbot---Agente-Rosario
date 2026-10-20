# Grupo: 1-Entrada

## Qué hace este grupo

Punto único de entrada de mensajes desde Chatwoot (WhatsApp) hacia el resto del sistema. Filtra, agrupa por debounce, normaliza texto/audio y entrega el mensaje ya armado al Cerebro del agente.

## Workflows

| Workflow | ID | Tipo de doc | Qué hace (1 línea) | Documentación |
|---|---|---|---|---|
| Recepción anterior | `v0AU0ExcDt4flZK9` | Por nodo | Recibe webhooks de Chatwoot, filtra, agrupa por debounce, transcribe audio y arma el payload para el Cerebro del agente | `nodos/1-Entrada/Recepción anterior/`, `index/1-Entrada/Recepción anterior.md` |
| Devolver charla al bot | `bT36b1QCEpSZhNfr` | Por nodo | Al resolver una charla en Chatwoot, borra silencio, asignación y necesita-dentista; no llama al Cerebro | `nodos/1-Entrada/Devolver charla al bot/`, `index/1-Entrada/Devolver charla al bot.md` |

## Cómo se llaman entre sí y con otros grupos

| Desde (workflow → nodo) | Llama a (workflow, ID) | Para qué |
|---|---|---|
| Recepción anterior → `Call 'Cerebro del agente'` | Cerebro del agente (`5ap95dap1xBGUVTw`) | Entregar el mensaje ya procesado al cerebro del bot (primer mensaje de la conversación) |
| Recepción anterior → `Call 'Cerebro del agente'1` | Cerebro del agente (`5ap95dap1xBGUVTw`) | Entregar el mensaje ya procesado al cerebro del bot (conversación en curso) |

Devolver charla al bot recibe directamente el webhook externo de Chatwoot (conversation_status_changed, resolved). Comparte la clave Redis de silencio con Recepción; no procesa mensajes ni llama a Recepción. Su `settings.errorWorkflow` apunta a Notificación de error (`GauPCQRT2vpzfG9C`).

## Historial de cambios

- 2026-09-24 (L1, operación `documentacion-flujos.md`): grupo creado con el único workflow de `1-Entrada`.

- 2026-10-20: agregado Devolver charla al bot al grupo de entrada; leído del publicado con n8n-nativo.
