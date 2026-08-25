# Nodo 07: Edit Fields

- **ID en n8n**: `74b1163a-d195-4eaa-8b61-7046cacc3620`
- **Workflow / archivo**: `flows/flow.json` (Agente rosario)
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Edit Fields
- **Grupo funcional**: Normalización de datos del mensaje entrante
- **Estado**: Productivo

- **Descripción**:
  Extrae y aplana del body crudo de Chatwoot todos los campos que el resto del flujo va a necesitar (contenido, IDs, teléfono, nombre, adjuntos), dejándolos como campos planos y fáciles de referenciar.

- **Rol en el sistema**:
  A partir de acá, los nodos siguientes ya no necesitan navegar la estructura anidada de Chatwoot (`body.conversation.messages.find(...)`) — leen directo `$json.Contenido`, `$json.conversation_id`, etc. Simplifica todo el resto del flujo, sobre todo lo que se guarda en el buffer de Redis como JSON plano.

- **Credenciales**: N/A.

- **Entradas**:
  - Body del webhook (ya pasó el gate de handoff).
  - Viene de: `Verificar label humano`.

- **Parámetros técnicos** (asignaciones, todas tipo `string`/`number` según corresponda):
  - `Contenido` = `{{ $('Webhook1').item.json.body.content }}`
  - `account_id` = `{{ $('Webhook1').item.json.body.account.id }}` (number)
  - `conversation_id` = `{{ $('Webhook1').item.json.body.conversation.id }}` (number)
  - `Número de teléfono` = `{{ $('Webhook1').item.json.body.sender.phone_number }}`
  - `created_at` = `{{ $('Webhook1').item.json.body.created_at.toDateTime().toLocal().toISO() }}`
  - `Nombre` = `{{ $('Webhook1').item.json.body.sender.name }}`
  - `sender.identifier` = `{{ $('Webhook1').item.json.body.sender.identifier }}`
  - `source_id` = `{{ $('Webhook1').item.json.body.source_id }}`
  - `content_type` = `{{ $('Webhook1').item.json.body.content_type }}`
  - `body.id` = `{{ $('Webhook1').item.json.body.id }}` (number)
  - `file_type` = `{{ $('Webhook1').item.json.body.conversation.messages.find(m => m.id === $('Webhook1').item.json.body.id)?.attachments?.[0]?.file_type }}`
  - `attachment_url` = `{{ ...attachments?.[0]?.data_url }}`
  - `attachment_extension` = `{{ ...attachments?.[0]?.extension }}`
  - `attachment_content_type` = `{{ ...attachments?.[0]?.content_type }}`

- **Expresiones clave**:
  - `{{ $('Webhook1').item.json.body.created_at.toDateTime().toLocal().toISO() }}` → convierte el timestamp Unix del mensaje a ISO local.
  - `{{ ...conversation.messages.find(m => m.id === $('Webhook1').item.json.body.id)?.attachments?.[0]... }}` → ubica el mensaje disparador exacto dentro del array de mensajes de la conversación y extrae su primer adjunto (si existe), usando `?.` para no romper si no hay adjunto.

- **Comportamiento**:
  Es un mapeo puro campo a campo, no hay lógica condicional. Corre siempre igual sobre cualquier mensaje que llegue hasta acá.

- **Salidas**:
  - Objeto plano con: `Contenido`, `account_id`, `conversation_id`, `Número de teléfono`, `created_at`, `Nombre`, `sender.identifier`, `source_id`, `content_type`, `body.id`, `file_type`, `attachment_url`, `attachment_extension`, `attachment_content_type`.
  - Va a: `Guardar en buffer`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Verificar label humano`.
  - Nodo(s) siguiente(s): `Guardar en buffer`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Si en algún momento se necesita más de un adjunto por mensaje, este nodo solo toma `attachments?.[0]` — habría que rediseñar para soportar arrays de adjuntos.
  - Este es el objeto que después se serializa completo con `JSON.stringify($json)` y se guarda en el buffer de Redis (`Guardar en buffer`) — cualquier campo agregado acá se propaga automáticamente al mensaje reconstruido más adelante en `Parsear mensaje`.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado.
