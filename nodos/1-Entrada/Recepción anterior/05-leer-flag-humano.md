# Nodo 05: Leer flag humano

- **ID en n8n**: `ca28ee23-f6e6-4b76-8c9f-0aada4cce856`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Redis (`n8n-nodes-base.redis`, v1)
- **Nombre visible**: Leer flag humano
- **Grupo funcional**: Handoff bot-humano (Opción C — timeout)
- **Estado**: Productivo

- **Descripción**:
  Lee en Redis si hay un flag activo que indique que un humano respondió esta conversación en los últimos 15 minutos.

- **Rol en el sistema**:
  Es la mitad "timeout" del mecanismo de handoff bot→humano. Sin este nodo, el bot no tendría forma de saber que un agente humano tomó la conversación manualmente (sin usar el sistema de `assignee` de Chatwoot) y seguiría respondiendo por encima del humano.

- **Credenciales**:
  - `Redis account` (id `aXg4118Ge2gpTbDW`).

- **Entradas**:
  - Body del webhook (mensaje incoming del cliente).
  - Viene de: `¿es incoming?` (rama TRUE).

- **Parámetros técnicos**:
  - Operación: `get`.
  - Property name de salida: `flag_humano`.
  - Key: `{{ $('Webhook').item.json.body.conversation.id }}_humano`.

- **Expresiones clave**:
  - `{{ $('Webhook').item.json.body.conversation.id }}_humano` → arma la key `<conversation_id>_humano` para esta conversación puntual.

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
  - Depende de que `Marcar humano activo` (nodo 27) sea el que setea esta misma key con TTL 900s cuando un humano escribe.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n, el ID de la credencial y la referencia `Webhook1` → `Webhook`; movida a `nodos/1-Entrada/Recepción anterior/`.

## Estado y buffer

- **Key pattern**: `{{ $('Webhook').item.json.body.conversation.id }}_humano` (ej. `7_humano`).
- **Operación**: `get`.
- **TTL**: N/A en este nodo (solo lee; el TTL de 900s lo fija `Marcar humano activo`, nodo 27).
- **Propósito del buffer/debounce**: no es un buffer de mensajes — es el flag de silencio del bot. Si la key existe, un humano respondió hace menos de 15 minutos y el bot debe callarse.
