# Nodo 34: Aviso tope

- **ID en n8n**: `60452f43-4db2-41e6-95ee-90b933715ea2`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Telegram (`n8n-nodes-base.telegram`, v1.2)
- **Nombre visible**: Aviso tope
- **Grupo funcional**: Tope de 40 respuestas por hora (escalón 2)
- **Estado**: Productivo desde el 2026-09-29; probado aparte (el aviso llegó).

- **Descripción**:
  Le avisa a Dueño por Telegram que una conversación pasó las 40 respuestas
  en una hora y que el bot se calló.

- **Rol en el sistema**:
  Sin este aviso, el bot dejaría de contestarle a alguien sin que nadie se
  entere.

- **Credenciales**:
  - `Aviso de errores` (Telegram API, id `MPve2V985WcfShFv`), la misma que
    usa `Notificación de error`.

- **Entradas**: rama `true` de `¿Recién pasó?`.

- **Parámetros técnicos**:
  - Chat ID: `<TELEGRAM_CHAT_ID>` (chat privado de Dueño; literal en n8n:
    `chatId: "<TELEGRAM_CHAT_ID>"`, el mismo de `Notificación de error`).
  - Texto:
    ```
    =⚠️ Tope de respuestas: la conversación {{ $('Guardar en buffer').item.json.conversation_id }} ({{ $('Webhook').item.json.body.sender?.phone_number }}) pasó 40 respuestas en 1 hora. El bot se calló hasta que termine esta hora.
    ```
  - `additionalFields`: `{}`.

- **Expresiones clave**:
  - `$('Guardar en buffer').item.json.conversation_id` → conversación de
    Chatwoot.
  - `$('Webhook').item.json.body.sender?.phone_number` → teléfono de quien
    escribe (el `?.` evita un error si no viene `sender`).

- **Comportamiento**: manda un mensaje de texto.

- **Salidas**: la respuesta de Telegram. No va a ningún nodo.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Recién pasó?` (rama `true`).
  - Nodo(s) siguiente(s): `None`.

- **Manejo de errores (configuración)**: N/A (sin `onError`). Si Telegram
  falla, la ejecución termina en error; el mensaje del usuario igual ya no
  se iba a contestar.

- **Notas / gotchas**:
  - El texto dice "40" fijo: si se cambia el tope en `¿Dentro del tope?`,
    también hay que cambiarlo acá.

- **Historial de cambios**:
  - 2026-09-29 (escalón 2): nodo creado por Dueño como `Send a text message`.
  - 2026-09-29: renombrado a `Aviso tope` por Dueño (pendiente chico 2 del
    handoff); el workflow no cambió después de las 17:47 UTC de ese día.
  - 2026-10-01: nota nueva, escrita contra n8n (updatedAt
    2026-09-29T17:47:46.865Z).
