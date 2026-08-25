# Nodo 21: Contar Mensajes Previos

- **ID en n8n**: `1a3d331e-01a5-4e1c-891b-209acd335525`
- **Workflow / archivo**: `flows/flow.json` (Agente rosario)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Contar Mensajes Previos
- **Grupo funcional**: Persistencia — historial de conversación
- **Estado**: Productivo

- **Descripción**:
  Cuenta cuántos mensajes ya existen guardados en la tabla `mensajes_historial` para esta conversación, antes de guardar el mensaje actual.

- **Rol en el sistema**:
  Es la forma que tiene el flujo de saber si este es el primer contacto de la conversación (útil para decidir, por ejemplo, si el bot debe mandar un saludo/onboarding distinto a una respuesta de seguimiento).

- **Credenciales**:
  - `Postgres account` (Postgres).

- **Entradas**:
  - `{ content, conversation_id, telefono, nombre, account_id }`.
  - Viene de: `Unir mensajes`.

- **Parámetros técnicos**:
  - Operación: `executeQuery`.
  - Query: `SELECT COUNT(*) as total FROM mensajes_historial WHERE conversation_id = $1;`.
  - Query replacement: `{{ $json.conversation_id }}` (parámetro `$1`).

- **Expresiones clave**:
  - `{{ $json.conversation_id }}` → id de conversación usado como filtro del COUNT.

- **Comportamiento**:
  Ejecuta el conteo y devuelve `total` como string (comportamiento típico del driver de Postgres en n8n para agregaciones numéricas).

- **Salidas**:
  - `total`: cantidad de mensajes previos guardados para esta conversación (como string).
  - Va a: `Es Primer Mensaje`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Unir mensajes`.
  - Nodo(s) siguiente(s): `Es Primer Mensaje`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Nota del propio nodo en n8n: "Cuenta cuántos mensajes ya hay guardados para esta conversación. total = 0 => es el primer contacto. Se cuenta ANTES de guardar el mensaje actual."
  - Depende de que la tabla `mensajes_historial` ya exista en Postgres — si no existe o cambia de nombre, este query falla. El nodo utilitario que la creaba (`Execute a SQL query`) ya no forma parte del flujo activo `Recepción anterior(1).json` (ver historial de `project status/node-list-recepción de mensajes.md`).
  - Este nodo solo cuenta; el guardado real del mensaje en `mensajes_historial` ocurre en el flujo `Cerebro del agente` (nodo `Guardar mensaje del usuario`), no acá — ver `index/index-cerebro-del-agente.md`.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado.
  - 2026-07-24: Actualizada nota sobre la creación de la tabla `mensajes_historial` (el nodo utilitario que la creaba ya no existe en el flujo activo) y sobre dónde ocurre el guardado real del mensaje (flujo `Cerebro del agente`).
