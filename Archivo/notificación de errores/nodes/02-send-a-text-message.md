# Nodo 02: Send a text message

- **ID en n8n**: `ed79c845-f4db-467e-b501-98a2d2d8d671`
- **Workflow / archivo**: "Notificación de error" (n8n, id `GauPCQRT2vpzfG9C`)
- **Tipo**: Telegram (`n8n-nodes-base.telegram`, v1.2)
- **Nombre visible**: Send a text message
- **Grupo funcional**: Notificación de errores (workflow completo)
- **Estado**: Productivo

- **Descripción**:
  Envía al chat de Telegram de Dueño un mensaje con los datos del error que disparó el `Error Trigger`.

- **Rol en el sistema**:
  Es el paso que convierte un error silencioso en n8n en un aviso push inmediato al celular. Telegram se eligió sobre Email o WhatsApp: nodo nativo de n8n, configuración rápida con bot token, notificación instantánea, y separado del WhatsApp de clientes para que un aviso de error nunca se mezcle con una conversación real.

- **Credenciales**:
  - `Aviso de errores` (Telegram API, id `MPve2V985WcfShFv`) — bot `agente_rosario_dentech_bot`.

- **Entradas**:
  - `{ execution: { workflow: { name }, execution: { lastNodeExecuted, error: { message }, url } } }` (salida del `Error Trigger`).
  - Viene de: `Error Trigger`.

- **Parámetros técnicos**:
  - Resource: `Message` / Operation: `Send Message` (`sendMessage`).
  - Chat ID: `<TELEGRAM_CHAT_ID>` (chat privado de Dueño).
  - Text: expresión armada con los datos del error (ver Expresiones clave).

- **Expresiones clave**:
  - `{{ $json.workflow.name }}` → nombre del workflow que falló.
  - `{{ $json.execution.lastNodeExecuted }}` → nodo donde ocurrió el error.
  - `{{ $json.execution.error.message }}` → mensaje de error.
  - `{{ $json.execution.url }}` → link directo a la ejecución fallida en n8n.

- **Comportamiento**:
  Arma y envía un único mensaje de texto: `⚠️ Error en workflow "..." Nodo que falló: ... Mensaje: ... Ejecución: ...`. Sin lógica condicional — cualquier error de cualquiera de los dos flujos activos genera el mismo aviso (decisión documentada: no filtrar por tipo/severidad de error por ahora).

- **Salidas**:
  - Respuesta de la API de Telegram (`{ ok, result: { message_id, chat, text, ... } }`).
  - Va a: nada (nodo final).

- **Conexiones**:
  - Nodo(s) anterior(es): `Error Trigger`.
  - Nodo(s) siguiente(s): ninguno.

- **Manejo de errores (configuración)**: N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  - Confirmado en producción el 2026-07-25: entregó el aviso 3 veces seguidas ante un error real (bug de INSERT en "Cerebro del agente"), sin fallar ninguna.

- **Historial de cambios**:
  - 2026-07-25: Nodo creado junto con `Error Trigger`, probado con un error real de producción.
