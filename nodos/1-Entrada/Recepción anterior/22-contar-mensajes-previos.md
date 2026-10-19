# Nodo 22: Contar Mensajes Previos

- **ID en n8n**: `a989b170-e7a5-465b-9b31-b24f45bcaf43`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Contar Mensajes Previos
- **Grupo funcional**: Persistencia — historial de conversación
- **Estado**: Productivo

- **Descripción**:
  Cuenta cuántos mensajes ya existen guardados en la tabla `mensajes_historial` para esta conversación, antes de guardar el mensaje actual.

- **Rol en el sistema**:
  Es la forma que tiene el flujo de saber si este es el primer contacto de la conversación (útil para decidir, por ejemplo, si el bot debe mandar un saludo/onboarding distinto a una respuesta de seguimiento).

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - `{ content, conversation_id, telefono, nombre, account_id }`.
  - Viene de: `Unir mensajes`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operación: `executeQuery`.
  - Query:
    ```sql
    SELECT COUNT(*) as total
    FROM mensajes_historial
    WHERE conversation_id = $1;
    ```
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
  - Depende de que la tabla `mensajes_historial` ya exista en Postgres.
  - Este nodo solo cuenta; el guardado real del mensaje en `mensajes_historial` ocurre en el flujo `Cerebro del agente` (nodo `Guardar mensaje del usuario`), no acá — ver `index/2-Paciente/Cerebro del agente.md` (se escribe en el L2).

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-07-24: Actualizada nota sobre la creación de la tabla `mensajes_historial` y sobre dónde ocurre el guardado real del mensaje.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n y el ID de la credencial; movida a `nodos/1-Entrada/Recepción anterior/`.
