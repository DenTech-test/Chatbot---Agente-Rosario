# Nodo 25: Datos para Flujo Principal (No es primer mensaje)

- **ID en n8n**: `5586e665-92f5-4d4d-b472-b45f3f04c8e9`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Datos para Flujo Principal (No es primer mensaje)
- **Grupo funcional**: Salida hacia el flujo principal (Cerebro del agente)
- **Estado**: Productivo

- **Descripción**:
  Arma el mismo payload que `Datos para Flujo Principal`, pero para cuando el mensaje NO es el primer contacto de la conversación.

- **Rol en el sistema**:
  Es el segundo punto de salida hacia el cerebro del bot — marca `es_primer_mensaje: false` para que `Cerebro del agente` trate esto como continuación de una conversación existente en vez de un saludo inicial.

- **Credenciales**: N/A.

- **Entradas**:
  - `{ content, conversation_id, telefono, nombre, account_id }`.
  - Viene de: `Es Primer Mensaje` (rama FALSE).

- **Parámetros técnicos**:
  - `content` = `{{ $('Unir mensajes').item.json.content }}` (string).
  - `conversation_id` = `{{ $('Unir mensajes').item.json.conversation_id }}` (number).
  - `telefono` = `{{ $('Unir mensajes').item.json.telefono }}` (string).
  - `nombre` = `{{ $('Unir mensajes').item.json.nombre }}` (string).
  - `account_id` = `{{ $('Unir mensajes').item.json.account_id }}` (number).
  - `es_primer_mensaje` = `false` (boolean, fijo).

- **Expresiones clave**:
  - Idénticas a las de `Datos para Flujo Principal`, todas leyendo de `$('Unir mensajes').item.json...`.

- **Comportamiento**:
  Mapeo directo, sin condiciones.

- **Salidas**:
  - `{ content, conversation_id, telefono, nombre, account_id, es_primer_mensaje: false }`.
  - Va a: `Call 'Cerebro del agente'1`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Es Primer Mensaje` (rama FALSE).
  - Nodo(s) siguiente(s): `Call 'Cerebro del agente'1`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Nota del propio nodo en n8n: "Payload para el cerebro (Flujo B) cuando NO es el primer mensaje."
  - La única diferencia con su par (`Datos para Flujo Principal`, nodo 24) es el valor fijo `es_primer_mensaje`.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado.
  - 2026-07-24: Corregidos nombre visible (antes "Datos para Flujo Principal (No)"), ID, ruta de workflow y conexión saliente (ahora conecta a `Call 'Cerebro del agente'1`) para reflejar `Recepción anterior(1).json`.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); sin cambios (ID y parámetros coinciden exactamente con lo ya documentado). Movida a `nodos/1-Entrada/Recepción anterior/`.
