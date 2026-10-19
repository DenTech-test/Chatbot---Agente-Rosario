# Nodo 04: Traer mensajes de la sesión

- **ID en n8n**: `8ed98b3c-0710-485e-a788-2c3eb9c621a3`
- **Workflow / archivo**: "Limpieza - Purgar memoria n8n_chat_histories" (`JEBhk4uylKdWfKNZ`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, Execute Query)
- **Nombre visible**: Traer mensajes de la sesión
- **Grupo funcional**: forma parte de la limpieza periódica de memoria del AI Agent
- **Estado**: Productivo

- **Descripción**:
  Trae todos los mensajes de la sesión actual del loop, ordenados por `id`
  ascendente (orden real de inserción).

- **Rol en el sistema**:
  Provee el set completo de mensajes que necesita `Calcular corte seguro`
  para decidir hasta qué punto se puede purgar sin cortar un par
  `tool_calls`/`tool` a la mitad.

- **Credenciales**:
  - Postgres account (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - Item actual de `Loop sesiones`: `{ session_id, cantidad }`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: Execute Query
  - Query:
    ```sql
    SELECT id, message
    FROM n8n_chat_histories
    WHERE session_id = $1
    ORDER BY id ASC;
    ```
  - Query Parameters (`queryReplacement`): `={{ [ $json.session_id ] }}`

- **Expresiones clave**:
  - `{{ [ $json.session_id ] }}` → arma el array de parámetros posicionales
    de la query, tomando el `session_id` del item actual de `Loop sesiones`.

- **Comportamiento**:
  Devuelve todas las filas de la sesión (no solo las que sobran), en orden
  de inserción. `Calcular corte seguro` necesita ver la secuencia completa
  para poder avanzar el punto de corte si cae en medio de un mensaje `tool`.

- **Salidas**:
  - Un item por mensaje: `{ id, message }` (`message` es jsonb con
    `{ type: "human" | "ai" | "tool", ... }`, formato LangChain).
  - Va a `Calcular corte seguro`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Loop sesiones`.
  - Nodo(s) siguiente(s): `Calcular corte seguro`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  El campo `type` dentro del jsonb `message` toma los valores `"human"`,
  `"ai"` o `"tool"` — confirmado contra datos reales de Supabase el
  2026-08-10 (`today's plan/investigacion-n8n-chat-histories.md`).

- **Historial de cambios**:
  - 2026-08-07: Creación del nodo, activo desde entonces.
  - 2026-09-24: primera documentación (L8); revisada contra n8n (updatedAt
    del workflow 2026-08-29T15:13:21.797Z), sin cambios de contenido salvo
    formato del campo "Workflow / archivo".
