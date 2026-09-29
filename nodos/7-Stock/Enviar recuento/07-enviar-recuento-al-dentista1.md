# Nodo 07: Enviar recuento al dentista1

- **ID en n8n**: `c506b2ec-d613-4e38-b761-bac16b0ae3be`
- **Workflow / archivo**: "Enviar recuento" (`edqoK2zhxq12Gl84`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.5)
- **Nombre visible**: Enviar recuento al dentista1
- **Grupo funcional**: Cron del recuento de stock (07:00): pide al dentista que cuente los insumos cuando el recuento está vencido
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Manda el mensaje de recuento al dentista como mensaje de Chatwoot (sale por WhatsApp) en su conversación.

- **Rol en el sistema**:
  Es el envío real. Va por la API de Chatwoot con la credencial del agente bot, por el mismo canal que el resto de las respuestas del bot.

- **Credenciales**: "Header Auth - Agent Bot (Recepción Anterior)" (id `FYcxpI51skYx27JV`), Header Auth (Chatwoot).

- **Entradas**: El ítem de `Armar mensaje de recuento`; el `conversation_id` sale de `Loop Over Items1` y el texto de `Armar mensaje de recuento`.

- **Parámetros técnicos**:
  - Método `POST`. URL (la expresión tiene un salto de línea dentro de `{{ }}`):

```
=https://<CHATWOOT_HOST>/api/v1/accounts/<redactado>/conversations/{{
 $('Loop Over Items1').item.json.conversation_id }}/messages
```
  - `authentication`: `genericCredentialType`, `genericAuthType`: `httpHeaderAuth`.
  - `sendHeaders`: sí, un header `Content-Type: application/json` (el token de la credencial va aparte y no se copia).
  - `sendBody`: sí, un parámetro `content` = `={{ $('Armar mensaje de recuento').item.json.mensajeRecuento }}`.
  - `options`: `{}`.
  - El id de la cuenta de Chatwoot de la URL no tiene marcador en el repo: se escribe `<redactado>`.

- **Expresiones clave**:   - URL: `$('Loop Over Items1').item.json.conversation_id`.
  - Body `content`: `={{ $('Armar mensaje de recuento').item.json.mensajeRecuento }}`.

- **Comportamiento**: POST del mensaje a la conversación. Si Chatwoot responde bien, sigue por Output 0 para guardar el mensaje en el historial; si responde error, por Output 1 avisa por Telegram.

- **Salidas**: Respuesta de Chatwoot por Output 0; el ítem de error por Output 1.

- **Conexiones**:
  - Nodo(s) anterior(es): `Armar mensaje de recuento`.

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 | envío correcto | `Guardar recuento en el historial` |
    | Output 1 (error) | falló el POST | `Avisar falla de envío por telegram` |

- **Manejo de errores (configuración)**: `onError: continueErrorOutput` (rama de error conectada al aviso). Sin `retryOnFail`, sin `alwaysOutputData`.

- **Notas / gotchas**:
  - El nombre termina en `1` por venir de un duplicado.
  - Si Chatwoot falla, el dentista no recibe nada y el aviso a Telegram es lo único que queda.

- **Historial de cambios**:
  - 2026-09-22 (`today's plan/control-de-stock.md`, paso 36): workflow creado; se armó copiando `Enviar cierre de día` y se corrigieron 4 bugs de la copia.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-26T19:18:33.152Z).
