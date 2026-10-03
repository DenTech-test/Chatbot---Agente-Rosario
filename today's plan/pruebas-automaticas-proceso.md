# Pruebas automáticas — proceso

*2026-10-01.*

## Qué se revisó

- **Camino del mensaje** (notas de `nodos/1-Entrada/Recepción anterior/`):
  `Webhook` recibe el evento de Chatwoot (`message_created`, `incoming`,
  `sender.phone_number`, `conversation.id`), `Edit Fields` lo aplana y el
  resto sale de ahí. Nada depende de que la bandeja sea de WhatsApp.
- **Respuestas y avisos**: el Cerebro (nodo 39) y los avisos de Agendar/
  Cancelar/Reagendar (dentista), Renegociación y Stock hacen POST a
  `/api/v1/accounts/1/conversations/{id}/messages`. Los avisos encuentran la
  conversación con `contacts/search?q=<teléfono>` y después toman la más
  reciente (`Archivo/Renegociación de turno/planes/2026-08-11.md`). Por eso
  van teléfonos falsos: si no, el aviso podría ir a la conversación de
  WhatsApp de ese número.
- **Agent Bot**: hay credencial `Header Auth - Agent Bot (Recepción
  Anterior)` y el nodo 26 distingue `agent_bot` de `user`. No se confirmó si
  la entrada a n8n es por Agent Bot conectado a la bandeja o por webhook de
  cuenta (E1 paso 2).
- **Debounce**: `Wait` de 10 s (nodo 09). El script manda los mensajes
  seguidos con 2 s entre uno y otro, así entran en el mismo lote, y da la
  respuesta por terminada tras 15 s sin mensajes nuevos del bot.
- **Rol dentista**: sale de `clientes.rol`. Hay 4 dentistas con número
  `+549…` y `google_calendar_id`. El dentista falso necesita un calendario
  propio.

## Por qué la API pública de Chatwoot

Para bandejas tipo API, Chatwoot tiene una API "del cliente"
(`/public/api/v1/inboxes/{identificador}/contacts/...`). Con ella se crea el
contacto, se abre una conversación y se mandan mensajes **como si fuera el
contacto**, y solo pide el identificador de la bandeja (no hace falta token).
Los mensajes entran como `incoming` con remitente `contact`, igual que uno de
WhatsApp. La API de administración con `message_type: incoming` es menos
segura: no está claro qué remitente pone.

## Alternativas descartadas

- **Mandarle el JSON directo al webhook de n8n**: la respuesta del bot iría a
  una conversación de Chatwoot que no existe y fallaría. Con la bandeja, el
  camino es real de punta a punta, salvo WhatsApp.
- **2º chip probador conectado a Evolution**: cubre también el tramo de
  WhatsApp. Dueño lo dejó fuera por ahora (01/10).
