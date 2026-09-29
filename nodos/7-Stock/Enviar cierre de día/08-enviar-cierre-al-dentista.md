# Nodo 08: Enviar cierre al dentista

- **ID en n8n**: `2636e689-d98d-4beb-821f-26dbef0aaaa0`
- **Workflow / archivo**: "Enviar cierre de día" (`1nqFcnLYryrgBMPw`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.5)
- **Nombre visible**: Enviar cierre al dentista
- **Grupo funcional**: Cron del cierre de día (20:00): pregunta al dentista por los turnos sin marcar
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Manda el cierre de día al dentista como mensaje de Chatwoot (sale por WhatsApp) en su conversación.

- **Rol en el sistema**:
  Es el envío real. Va por la API de Chatwoot con la credencial del agente bot, así el mensaje sale por el mismo canal que el resto de las respuestas del bot.

- **Credenciales**: "Header Auth - Agent Bot (Recepción Anterior)" (id `FYcxpI51skYx27JV`), Header Auth (Chatwoot).

- **Entradas**: El ítem de `Armar mensaje de cierre`; el `conversation_id` sale de `Loop Over Items` y el texto de `Armar mensaje de cierre`.

- **Parámetros técnicos**:
  - Método `POST`. URL (la expresión tiene un salto de línea dentro de `{{ }}`):

```
=https://<CHATWOOT_HOST>/api/v1/accounts/<redactado>/conversations/{{
 $('Loop Over Items').item.json.conversation_id }}/messages
```
  - `authentication`: `genericCredentialType`, `genericAuthType`: `httpHeaderAuth`.
  - `sendHeaders`: sí, un header `Content-Type: application/json` (el token de la credencial va aparte y no se copia).
  - `sendBody`: sí, un parámetro `content` = `={{ $('Armar mensaje de cierre').item.json.mensajeCierre }}`.
  - `options`: `{}`.
  - El id de la cuenta de Chatwoot de la URL no tiene marcador en el repo: se escribe `<redactado>`.

- **Expresiones clave**:   - URL: `$('Loop Over Items').item.json.conversation_id`.
  - Body `content`: `={{ $('Armar mensaje de cierre').item.json.mensajeCierre }}`.

- **Comportamiento**: POST del mensaje a la conversación. Si Chatwoot responde bien, sigue por Output 0 para guardar el mensaje en el historial; si responde error, sigue por Output 1 y avisa por Telegram.

- **Salidas**: Respuesta de Chatwoot (el mensaje creado) por Output 0; el ítem de error por Output 1.

- **Conexiones**:
  - Nodo(s) anterior(es): `Armar mensaje de cierre`.

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 | envío correcto | `Guardar cierre en el historial` |
    | Output 1 (error) | falló el POST | `Avisar falla de envío por telegram` |

- **Manejo de errores (configuración)**: `onError: continueErrorOutput` (rama de error conectada al aviso). Sin `retryOnFail`, sin `alwaysOutputData`.

- **Notas / gotchas**:
  - El envío usa la credencial "Agent Bot (Recepción Anterior)"; el mensaje queda como del bot en la conversación del dentista.
  - Si Chatwoot falla, el dentista no recibe nada y el aviso a Telegram es lo único que queda.

- **Historial de cambios**:
  - 2026-09-20 (`today's plan/control-de-stock.md`, paso 34): workflow creado.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T14:06:17.569Z).
