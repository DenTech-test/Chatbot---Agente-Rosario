# Nodo 39: HTTP Request

- **ID en n8n**: `bf5e13d3-08f5-4978-8bd2-fba7d6db179f`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.4)
- **Nombre visible**: HTTP Request
- **Grupo funcional**: Envío de la respuesta por WhatsApp
- **Estado**: Productivo

- **Descripción**:
  Envía un mensaje individual a la API de Chatwoot, que lo entrega al
  paciente/dentista por WhatsApp.

- **Rol en el sistema**:
  Es el nodo que efectivamente saca el mensaje del sistema — todo el resto
  del workflow (generación, verificación, sanitizado, división) existe
  para llegar a esta llamada con el texto correcto.

- **Credenciales**: "Header Auth - Agent Bot (Recepción Anterior)"
  (`FYcxpI51skYx27JV`).

- **Entradas**: `{ mensaje, conversationId, accountId }` de `Esperar 2
  segundos`. Viene de: `Esperar 2 segundos`.

- **Parámetros técnicos**:
  - Método: `POST`.
  - URL: `https://n8n-chatwoot.<EASYPANEL_HOST>/api/v1/accounts/{{ $('Llamada de recepción').item.json.account_id }}/conversations/{{ $('Llamada de recepción').item.json.conversation_id }}/messages`
  - Autenticación: `httpHeaderAuth`.
  - Body (JSON): `{ "content": "={{ $json.mensaje }}" }`.

- **Expresiones clave**:
  - `{{ $('Llamada de recepción').item.json.account_id }}` /
    `.conversation_id` → path de la URL, tomado del trigger original.
  - `{{ $json.mensaje }}` → el texto de este ítem puntual del loop.

- **Comportamiento**: Manda una request POST por cada ítem del loop (uno
  por mensaje dividido).

- **Salidas**: respuesta de la API de Chatwoot. Nodo hoja, sin conexión de
  salida.

- **Conexiones**:
  - Nodo(s) anterior(es): `Esperar 2 segundos`.
  - Nodo(s) siguiente(s): ninguno — nodo terminal.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - El host real de Easypanel se redactó como `<EASYPANEL_HOST>` en esta
    nota (regla de datos de infraestructura de la operación de
    documentación) — el subdominio (`n8n-chatwoot`) y el path
    (`/api/v1/accounts/…/conversations/…/messages`) sí se citan
    completos, no son secretos.

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
