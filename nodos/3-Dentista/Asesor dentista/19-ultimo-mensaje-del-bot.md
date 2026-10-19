# Nodo 19: Último mensaje del bot

- **ID en n8n**: `7dd105f0-c9cb-40a9-b8e7-e76c8972ca3f`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)
- **Nombre visible**: Último mensaje del bot
- **Grupo funcional**: Clasificación stock/agenda (escalón 4 de `today's plan/reduccion-tokens-openai.md`)
- **Estado**: Productivo desde el 2026-09-29; probado el 2026-10-01 (ejec. 9901-10006).

- **Descripción**:
  Trae el último mensaje real que el bot le mandó al dentista en esta
  conversación, para que el `Clasificador` pueda decidir qué significa un
  mensaje corto como "sí", "dale" o un número.

- **Rol en el sistema**:
  Sin este dato, un "sí" suelto no se puede clasificar: depende de si el bot
  acababa de preguntar algo de stock o de agenda. El banco del clasificador
  (`today's plan/banco-clasificador-casos.md`) se armó con este mismo dato y
  con el mismo filtro.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: el ítem de `Edit Fields` (10 campos). El `conversationId` se
  lee por nombre de nodo.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: `executeQuery`.
  - Query:
    ```sql
    SELECT message->>'content' AS ultimo_bot
    FROM n8n_chat_histories
    WHERE session_id = $1 AND message->>'type' = 'ai'
      AND message->>'content' NOT IN ('', '[]', 'DERIVAR_STOCK', 'DERIVAR_ASESOR', 'NO_RESPONDER')
    ORDER BY id DESC LIMIT 1
    ```
  - `options.queryReplacement`: `={{ [$('Edit Fields').item.json.conversationId] }}`
  - `alwaysOutputData`: `true`.

- **Expresiones clave**:
  - `$('Edit Fields').item.json.conversationId` → la sesión de memoria que
    comparten el Asesor y Stock (misma `sessionKey` en los dos
    `Postgres Chat Memory`).

- **Comportamiento**:
  Busca en `n8n_chat_histories` el último mensaje `ai` de la sesión,
  salteando los vacíos, los `[]` y los 3 sentinels (`DERIVAR_STOCK`,
  `DERIVAR_ASESOR`, `NO_RESPONDER`), que el dentista nunca ve.

- **Salidas**:
  - `{ ultimo_bot: string }` si hay un mensaje.
  - Con 0 filas (conversación nueva), por `alwaysOutputData` sale un ítem
    vacío `{}`; el `Clasificador` lo muestra como `(ninguno)`. El flujo no
    se corta.
  - Va a: `Clasificador`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Edit Fields`.
  - Nodo(s) siguiente(s): `Clasificador` (main, índice 0).

- **Manejo de errores (configuración)**: N/A (sin `onError`, sin reintentos).

- **Notas / gotchas**:
  - El ítem que sale ya no trae los 10 campos de `Edit Fields`: por eso el
    `Clasificador` y `Preparar Asesor` los leen por nombre de nodo.
  - Los sentinels se excluyen porque Stock y el Asesor escriben en la misma
    memoria: si no, después de una derivación el "último mensaje del bot"
    sería `DERIVAR_STOCK` en vez de lo que el dentista leyó.

- **Historial de cambios**:
  - 2026-09-29 (`today's plan/reduccion-tokens-openai.md`, escalón 4): nodo
    creado por Dueño.
  - 2026-10-01: nota nueva, escrita contra n8n (updatedAt
    2026-10-01T17:45:56.401Z).
