# Nodo 08: Enviar pregunta al dentista

- **ID en n8n**: `efa690e1-5c26-4df4-8acf-7c0c02fbdc64`
- **Workflow / archivo**: "Preguntar por turno terminado" (`anwvewnEPNwMX41E`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.5)
- **Nombre visible**: Enviar pregunta al dentista
- **Grupo funcional**: Cron de la pregunta por turno terminado (cada 15 min): pregunta al dentista 15 minutos después de que termina un turno
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Manda la pregunta por el turno terminado al dentista como mensaje de Chatwoot (sale por WhatsApp) en su conversación.

- **Rol en el sistema**:
  Es el envío real. Va por la API de Chatwoot con la credencial del agente bot, así el mensaje sale por el mismo canal que el resto de las respuestas del bot.

- **Credenciales**: "Header Auth - Agent Bot (Recepción Anterior)" (id `FYcxpI51skYx27JV`), Header Auth (Chatwoot).

- **Entradas**: El ítem de `Armar pregunta`; el `conversation_id` sale de `Loop Over Items` y el texto de `Armar pregunta`.

- **Parámetros técnicos**:
  - Método `POST`. URL (la expresión tiene un salto de línea dentro de `{{ }}`):

```
=https://<CHATWOOT_HOST>/api/v1/accounts/<redactado>/conversations/{{
 $('Loop Over Items').item.json.conversation_id }}/messages
```
  - `authentication`: `genericCredentialType`, `genericAuthType`: `httpHeaderAuth`.
  - `sendHeaders`: sí, un header `Content-Type: application/json` (el token de la credencial va aparte y no se copia).
  - `sendBody`: sí, un parámetro `content` = `={{ $('Armar pregunta').item.json.mensajePregunta }}`.
  - `options`: `{}`.
  - El id de la cuenta de Chatwoot de la URL no tiene marcador en el repo: se escribe `<redactado>`.

- **Expresiones clave**:   - URL: `$('Loop Over Items').item.json.conversation_id`.
  - Body `content`: `={{ $('Armar pregunta').item.json.mensajePregunta }}`.

- **Comportamiento**: POST del mensaje a la conversación. Si Chatwoot responde bien, sigue por Output 0 para guardar el mensaje en el historial; si responde error, sigue por Output 1 y avisa por Telegram.

- **Salidas**: Respuesta de Chatwoot (el mensaje creado) por Output 0; el ítem de error por Output 1.

- **Conexiones**:
  - Nodo(s) anterior(es): `Armar pregunta`.

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 | envío correcto | `Guardar pregunta en el historial` |
    | Output 1 (error) | falló el POST | `Avisar falla de envío por telegram` |

- **Manejo de errores (configuración)**: `onError: continueErrorOutput` (rama de error conectada al aviso). Sin `retryOnFail`, sin `alwaysOutputData`.

- **Notas / gotchas**:
  - El envío usa la credencial "Agent Bot (Recepción Anterior)"; el mensaje queda como del bot en la conversación del dentista.
  - Si Chatwoot falla, el dentista no recibe nada y el aviso a Telegram es lo único que queda.

- **Historial de cambios**:
  - 2026-09-23 (`today's plan/control-de-stock.md`, paso 34c, decisión 32): workflow creado como duplicado de `Enviar cierre de día`.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T15:12:59.142Z).
