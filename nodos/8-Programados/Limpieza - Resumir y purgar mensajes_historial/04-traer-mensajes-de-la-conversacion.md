# Nodo 04: Traer mensajes de la conversación

- **ID en n8n**: `802c7c49-ca0b-461d-82a9-ef6adec16706`
- **Workflow / archivo**: "Limpieza - Resumir y purgar mensajes_historial" (`JdPyPr0gZHzYdD3z`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, Execute Query)
- **Nombre visible**: Traer mensajes de la conversación
- **Grupo funcional**: forma parte de la limpieza periódica de `mensajes_historial`
- **Estado**: Productivo

- **Descripción**:
  Trae todos los mensajes de la conversación actual del loop, en orden
  cronológico.

- **Rol en el sistema**:
  Provee la materia prima completa que el resumen de IA necesita — sin este
  paso no habría transcript para resumir.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `{ conversation_id }` desde `Loop conversaciones`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: Execute Query
  - Query:
    ```sql
    SELECT rol, contenido, created_at
    FROM mensajes_historial
    WHERE conversation_id = $1
    ORDER BY created_at ASC;
    ```
  - Query Parameters (`queryReplacement`): `={{ [ $json.conversation_id ] }}`

- **Expresiones clave**:
  - `{{ [ $json.conversation_id ] }}` → arma el array de parámetros
    posicionales de la query (`conversation_id`), como item real (no
    string con comas) para no truncar valores.

- **Comportamiento**:
  Devuelve una fila por mensaje de la conversación, ordenadas por fecha —
  la secuencia exacta que necesita `Armar transcript` para reconstruir la
  conversación en orden.

- **Salidas**:
  - Un item por mensaje: `{ rol, contenido, created_at }`.
  - Va a `Armar transcript`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Loop conversaciones`
  - Nodo(s) siguiente(s): `Armar transcript`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  Ninguna conocida.

- **Historial de cambios**:
  - 2026-08-05: Creación del nodo, activo desde entonces.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-08-07T15:53:11.167Z); sin cambios de contenido (solo formato del campo "Workflow / archivo").
