# Nodo 07: Guardar mensaje del usuario

- **ID en n8n**: `2f280f45-ff8f-4dd6-acd8-109167d042ea`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, `executeQuery`)
- **Nombre visible**: Guardar mensaje del usuario
- **Grupo funcional**: Persistencia del historial de conversación
- **Estado**: Productivo

- **Descripción**:
  Guarda el mensaje que acaba de escribir el cliente/dentista en
  `mensajes_historial`, con `rol = 'user'`, antes de decidir a qué agente
  va (paciente o dentista).

- **Rol en el sistema**:
  Garantiza que el mensaje entrante quede persistido **siempre**, incluso
  si más adelante el `AI Agent` decide no responder (`NO_RESPONDER`, ver
  nodo 32) — el historial no depende de si hubo respuesta.

- **Credenciales**: `Postgres account` (`BxgCJtUlvqAcshZQ`).

- **Entradas**: ítem de `Preparar entrada` (10 campos). Viene de: `Preparar
  entrada`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: `executeQuery`.
  - `alwaysOutputData: true`.
  - Query:
    ```sql
    INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido)
    VALUES ($1, $2, 'user', $3)
    ```
  - Query Replacement: `={{ [ $('Llamada de recepción').item.json.conversation_id, $('Llamada de recepción').item.json.telefono , $('Llamada de recepción').item.json.content ]}}`

- **Expresiones clave**:
  - Referencia `$('Llamada de recepción')` directo (no `Preparar entrada`)
    para `conversation_id`/`telefono`/`content` — mismos valores, pero
    tomados del trigger original en vez del ítem ya transformado.

- **Comportamiento**: Inserta una fila con `rol = 'user'` fijo.

- **Salidas**: ítem sin cambios (por `alwaysOutputData`). Va a: `If: ¿es
  dentista?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Preparar entrada`.
  - Nodo(s) siguiente(s): `If: ¿es dentista?`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Simétrico con `Execute a SQL query` (nodo 33), que guarda la respuesta
    del agente con `rol = 'assistant'` al final del flujo.

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
