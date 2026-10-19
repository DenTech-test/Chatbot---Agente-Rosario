# Nodo 02: Sesiones a purgar

- **ID en n8n**: `d18a1888-53f1-4100-8a47-fc3f3f8c4bb7`
- **Workflow / archivo**: "Limpieza - Purgar memoria n8n_chat_histories" (`JEBhk4uylKdWfKNZ`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, Execute Query)
- **Nombre visible**: Sesiones a purgar
- **Grupo funcional**: forma parte de la limpieza periódica de memoria del AI Agent
- **Estado**: Productivo

- **Descripción**:
  Detecta qué sesiones de `n8n_chat_histories` superaron el umbral de
  riesgo (más de 25 mensajes acumulados).

- **Rol en el sistema**:
  Filtra de entrada solo las sesiones que necesitan purga, para no procesar
  innecesariamente sesiones cortas en cada corrida del `Loop sesiones`. El
  umbral de 25 coincide con el `contextWindowLength` del nodo `Postgres Chat
  Memory` en "Cerebro del agente" — ese es exactamente el punto donde
  empieza el riesgo de que la ventana corte en medio de un par
  `tool_calls`/`tool`.

- **Credenciales**:
  - Postgres account (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - Recibe el trigger de `Schedule Trigger`, sin datos relevantes.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: Execute Query
  - Query:
    ```sql
    SELECT session_id, COUNT(*) AS cantidad
    FROM n8n_chat_histories
    GROUP BY session_id
    HAVING COUNT(*) > 25;
    ```

- **Expresiones clave**: N/A (query estática, sin parámetros de reemplazo).

- **Comportamiento**:
  Agrupa todos los mensajes de `n8n_chat_histories` por `session_id` y
  devuelve solo las sesiones con más de 25 filas. Si ninguna sesión supera
  el umbral, el nodo no devuelve items y el `Loop sesiones` no tiene nada
  que procesar en esa corrida.

- **Salidas**:
  - Un item por sesión a purgar: `{ session_id, cantidad }`.
  - Va a `Loop sesiones`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Schedule Trigger`.
  - Nodo(s) siguiente(s): `Loop sesiones`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  `n8n_chat_histories` no tiene columna de fecha (`created_at`) — solo `id`
  (serial), `session_id`, `message` (jsonb). El criterio de "más viejo" en
  todo este workflow se basa en `id`, no en fecha (ver
  `today's plan/investigacion-n8n-chat-histories.md`).

- **Historial de cambios**:
  - 2026-08-07: Creación del nodo, activo desde entonces.
  - 2026-09-24: primera documentación (L8); revisada contra n8n (updatedAt
    del workflow 2026-08-29T15:13:21.797Z), sin cambios de contenido salvo
    formato del campo "Workflow / archivo" y de la credencial.
