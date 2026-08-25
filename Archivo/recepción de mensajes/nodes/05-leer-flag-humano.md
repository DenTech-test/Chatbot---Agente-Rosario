# Nodo 05: Leer flag humano

- **ID en n8n**: `203cb773-48df-447a-8b9c-5694be9f7760`
- **Workflow / archivo**: `flows/flow.json` (Agente rosario)
- **Tipo**: Redis (`n8n-nodes-base.redis`, v1)
- **Nombre visible**: Leer flag humano
- **Grupo funcional**: Handoff bot-humano (Opción C — timeout)
- **Estado**: Productivo

- **Descripción**:
  Lee en Redis si hay un flag activo que indique que un humano respondió esta conversación en los últimos 15 minutos.

- **Rol en el sistema**:
  Es la mitad "timeout" del mecanismo de handoff bot→humano. Sin este nodo, el bot no tendría forma de saber que un agente humano tomó la conversación manualmente (sin usar el sistema de `assignee` de Chatwoot) y seguiría respondiendo por encima del humano.

- **Credenciales**:
  - `Redis account` (Redis).

- **Entradas**:
  - Body del webhook (mensaje incoming del cliente).
  - Viene de: `¿es incoming?` (rama TRUE).

- **Parámetros técnicos**:
  - Operación: `get`.
  - Property name de salida: `flag_humano`.
  - Key: `{{ $('Webhook1').item.json.body.conversation.id }}_humano`.

- **Expresiones clave**:
  - `{{ $('Webhook1').item.json.body.conversation.id }}_humano` → arma la key `<conversation_id>_humano` para esta conversación puntual.

- **Comportamiento**:
  - Si la key existe en Redis → significa que un humano escribió en los últimos 15 minutos → el bot debe callarse (se resuelve en el siguiente nodo, `Verificar label humano`).
  - Si la key no existe (nunca se seteó, o expiró) → devuelve `flag_humano` vacío/null → el bot puede responder.

- **Salidas**:
  - `flag_humano`: string `"1"` si existe la key, vacío/null si no.
  - Va a: `Verificar label humano`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿es incoming?` (rama TRUE).
  - Nodo(s) siguiente(s): `Verificar label humano`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Nota del propio nodo en n8n: "Opción C (timeout). Lee la key {conversation_id}_humano. Si existe = un humano escribió en los últimos 15 min -> el bot debe callarse. Si no existe (o expiró) -> el bot puede responder. Key inexistente devuelve flag_humano vacío/null."
  - Depende de que `Marcar humano activo` (nodo 26) sea el que setea esta misma key con TTL 900s cuando un humano escribe.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado.
