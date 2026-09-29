# Nodo 07: Edit Fields

- **ID en n8n**: `4497de0b-71ad-4da2-89c1-7ac1a16d6e6a`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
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

- **Parámetros técnicos** (asignaciones, tipo `string`/`number` según corresponda):
  - `Contenido` = `{{ $('Webhook').item.json.body.content }}`
  - `account_id` = `{{ $('Webhook').item.json.body.account.id }}` (number)
  - `conversation_id` = `{{ $('Webhook').item.json.body.conversation.id }}` (number)
  - `Número de teléfono` = `{{ $('Webhook').item.json.body.sender.phone_number }}`
  - `created_at` = `{{ $('Webhook').item.json.body.created_at.toDateTime().toLocal().toISO() }}`
  - `Nombre` = `{{ $('Webhook').item.json.body.sender.name }}`
  - `sender.identifier` = `{{ $('Webhook').item.json.body.sender.identifier }}`
  - `source_id` = `{{ $('Webhook').item.json.body.source_id }}`
  - `content_type` = `{{ $('Webhook').item.json.body.content_type }}`
  - `body.id` = `{{ $('Webhook').item.json.body.id }}` (number)
  - `file_type` = `{{ $('Webhook').item.json.body.conversation.messages.find(m => m.id === $('Webhook').item.json.body.id)?.attachments?.[0]?.file_type }}`
  - `attachment_url` = `{{ ...attachments?.[0]?.data_url }}`
  - `attachment_extension` = `{{ ...attachments?.[0]?.extension }}`
  - `attachment_content_type` = `{{ ...attachments?.[0]?.content_type }}`

- **Expresiones clave**:
  - `{{ $('Webhook').item.json.body.created_at.toDateTime().toLocal().toISO() }}` → convierte el timestamp Unix del mensaje a ISO local.
  - `{{ ...conversation.messages.find(m => m.id === $('Webhook').item.json.body.id)?.attachments?.[0]... }}` → ubica el mensaje disparador exacto dentro del array de mensajes de la conversación y extrae su primer adjunto (si existe), usando `?.` para no romper si no hay adjunto.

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
  - **Zona horaria**: `created_at` se convierte con `.toDateTime().toLocal()`, es decir a la hora local del servidor de n8n (Nueva York), no a la de {{CIUDAD}}/Montevideo — ver `Archivo/Reagendar turno/planes/2026-09-28.md`. No se usa para comparar contra `now()`/`CURRENT_DATE` en este flujo, solo se propaga como metadato del mensaje, así que no aplica el gotcha de zona horaria de ese plan en este nodo puntual.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n y la referencia `Webhook1` → `Webhook` en todas las expresiones; movida a `nodos/1-Entrada/Recepción anterior/`.
