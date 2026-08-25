# Nodo 26: Marcar humano activo

- **ID en n8n**: `a92c9071-91eb-47f1-82a0-a459740a2cab`
- **Workflow / archivo**: `flows/flow.json` (Agente rosario)
- **Tipo**: Redis (`n8n-nodes-base.redis`, v1)
- **Nombre visible**: Marcar humano activo
- **Grupo funcional**: Handoff bot-humano (Opción C — timeout)
- **Estado**: Productivo

- **Descripción**:
  Setea en Redis el flag que indica que un humano está atendiendo esta conversación, con un TTL de 15 minutos.

- **Rol en el sistema**:
  Es la otra mitad del mecanismo de handoff por timeout (la primera mitad es `Leer flag humano`, nodo 05): cada vez que un agente humano escribe, este nodo reinicia el "contador" de silencio del bot.

- **Credenciales**:
  - `Redis account` (Redis).

- **Entradas**:
  - Body del webhook (mensaje outgoing confirmado como de un humano).
  - Viene de: `¿Es agente humano?` (rama TRUE).

- **Parámetros técnicos**:
  - Operación: `set`.
  - Key: `{{ $('Webhook1').item.json.body.conversation.id }}_humano`.
  - Value: `"1"`.
  - Key type: `string`.
  - Expire: `true`.
  - TTL: `900` segundos (15 minutos).

- **Expresiones clave**:
  - `{{ $('Webhook1').item.json.body.conversation.id }}_humano` → misma key que lee `Leer flag humano` (nodo 05).

- **Comportamiento**:
  Setea (o resetea) la key con TTL de 900s. Si ya existía, el TTL se reinicia — así, mientras el humano siga escribiendo, el silencio del bot se extiende.

- **Salidas**:
  - Confirmación de la operación set.
  - Va a: `None` (nodo final de esta rama).

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Es agente humano?` (rama TRUE).
  - Nodo(s) siguiente(s): `None`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Nota del propio nodo en n8n: "Opción C. Setea/refresca la key {conversation_id}_humano con TTL 900s (15 min). Cada mensaje del humano reinicia el contador. Cuando expira sin actividad humana, el bot se reactiva solo. Cambiar TTL para ajustar la ventana de silencio."
  - Si se quiere ajustar cuánto tiempo se calla el bot después de que un humano interviene, este es el único lugar donde cambiar el valor (900).

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado.
