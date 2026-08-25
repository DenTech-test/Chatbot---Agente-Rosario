# Nodo 15: HTTP Request

- **ID en n8n**: `ae6d4be1-290e-45ca-9906-1e5b6188468a`
- **Workflow / archivo**: `flows/Cerebro/Cerebro del agente(4).json`
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.4)
- **Nombre visible**: HTTP Request
- **Grupo funcional**: Envío de la respuesta (salida hacia Chatwoot)
- **Estado**: Productivo

- **Descripción**:
  Manda el mensaje individual a la API de Chatwoot, como respuesta dentro de la conversación correspondiente.

- **Rol en el sistema**:
  Es el punto de salida real del bot hacia el cliente — sin este nodo, todo lo generado por el `AI Agent` se quedaría dentro de n8n sin llegar a WhatsApp.

- **Credenciales**:
  - `Header Auth account` (Header Auth genérico, id `mgF9bRykfd8RWLKH`).

- **Entradas**:
  - `{ mensaje, conversationId, accountId }` (un item del loop, después de la espera).
  - Viene de: `Esperar 2 segundos`.

- **Parámetros técnicos**:
  - Método: POST.
  - URL: `https://<CHATWOOT_HOST>/api/v1/accounts/{{ $('Llamada de recepción').item.json.account_id }}/conversations/{{ $('Llamada de recepción').item.json.conversation_id }}/messages`.
  - Autenticación: `genericCredentialType` → `httpHeaderAuth`.
  - Headers: `Content-Type: application/json`.
  - Body (form/JSON): `content = {{ $json.mensaje }}`.

- **Expresiones clave**:
  - `{{ $('Llamada de recepción').item.json.account_id }}` y `{{ $('Llamada de recepción').item.json.conversation_id }}` → arman la URL del endpoint de Chatwoot, tomados del trigger original (no de `$json`, que en este punto trae los datos del item del loop).
  - `{{ $json.mensaje }}` → el texto puntual de este mensaje del loop.

- **Comportamiento**:
  Hace el POST a Chatwoot con el mensaje individual. Se ejecuta una vez por cada item que sale del loop (uno por "párrafo" de la respuesta original).

- **Salidas**:
  - Respuesta de la API de Chatwoot (confirmación del mensaje creado).
  - No tiene nodos siguientes conectados — es el final de esta rama.

- **Conexiones**:
  - Nodo(s) anterior(es): `Esperar 2 segundos`.
  - Nodo(s) siguiente(s): `None` (fin de rama).

- **Manejo de errores (configuración)**: N/A (comportamiento por defecto de n8n — si Chatwoot devuelve error, esa iteración del loop falla).

- **Notas / gotchas**:
  - Usa `account_id`/`conversation_id` del trigger (`Llamada de recepción`) en vez de los campos `accountId`/`conversationId` que trae el propio item (armados en `Dividir respuestas`) — funcionalmente da el mismo resultado porque son los mismos valores propagados, pero es una inconsistencia de estilo a tener en cuenta si se refactoriza este nodo.
  - Si esta request falla para un mensaje del medio del loop, los mensajes restantes de la respuesta no se envían (no hay manejo de error ni reintento configurado) — el cliente vería una respuesta cortada.

- **Historial de cambios**:
  - 2026-07-24: Nota creada a partir de `Cerebro del agente(4).json`.
