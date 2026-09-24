# Nodo 24: Datos para Flujo Principal

- **ID en n8n**: `880c8a11-74dd-4fb9-baee-2a7a2a2ca0d8`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Datos para Flujo Principal
- **Grupo funcional**: Salida hacia el flujo principal (Cerebro del agente)
- **Estado**: Productivo

- **Descripción**:
  Arma el payload final que se le pasa al "cerebro" del bot (`Cerebro del agente`) cuando el mensaje es el primer contacto de la conversación.

- **Rol en el sistema**:
  Es uno de los dos puntos de salida de este flujo de recepción hacia el flujo que realmente decide qué responder — marca explícitamente `es_primer_mensaje: true` para que el cerebro pueda, por ejemplo, mandar un mensaje de bienvenida distinto.

- **Credenciales**: N/A.

- **Entradas**:
  - `{ content, conversation_id, telefono, nombre, account_id }`.
  - Viene de: `Es Primer Mensaje` (rama TRUE).

- **Parámetros técnicos**:
  - `content` = `{{ $('Unir mensajes').item.json.content }}` (string).
  - `conversation_id` = `{{ $('Unir mensajes').item.json.conversation_id }}` (number).
  - `telefono` = `{{ $('Unir mensajes').item.json.telefono }}` (string).
  - `nombre` = `{{ $('Unir mensajes').item.json.nombre }}` (string).
  - `account_id` = `{{ $('Unir mensajes').item.json.account_id }}` (number).
  - `es_primer_mensaje` = `true` (boolean, fijo).

- **Expresiones clave**:
  - Todas apuntan a `$('Unir mensajes').item.json...` en vez de `$json...`, para asegurar que se lee el objeto armado por `Unir mensajes` sin importar qué nodo haya corrido más recientemente en el árbol de ejecución.

- **Comportamiento**:
  Mapeo directo, sin condiciones (la condición ya se resolvió en el nodo anterior).

- **Salidas**:
  - `{ content, conversation_id, telefono, nombre, account_id, es_primer_mensaje: true }`.
  - Va a: `Call 'Cerebro del agente'`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Es Primer Mensaje` (rama TRUE).
  - Nodo(s) siguiente(s): `Call 'Cerebro del agente'`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Nota del propio nodo en n8n: "Payload para el cerebro (Flujo B) cuando ES el primer mensaje de la conversación."

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado.
  - 2026-07-24: Corregidos ID, ruta de workflow y conexión saliente (ahora conecta a `Call 'Cerebro del agente'`) para reflejar `Recepción anterior(1).json`.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); sin cambios (ID y parámetros coinciden exactamente con lo ya documentado). Movida a `nodos/1-Entrada/Recepción anterior/`.
