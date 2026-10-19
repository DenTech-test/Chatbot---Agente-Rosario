# Nodo 11: Insertar mensaje assistant

- **ID en n8n**: `b581f031-cf0d-41bd-a6a3-9e3f7201b252`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, `executeQuery`)
- **Nombre visible**: Insertar mensaje assistant
- **Grupo funcional**: Cola de salida propia (Fase 3, decisión 5 del plan)
- **Estado**: Productivo, probado en producción el 2026-08-11.

- **Descripción**:
  Guarda la respuesta completa del agente (sin dividir en mensajes cortos) en `mensajes_historial`, con `rol = 'assistant'` — mismo patrón que "Execute a SQL query" en "Cerebro del agente".

- **Rol en el sistema**:
  Mantiene `mensajes_historial` como historial de texto completo del sistema (distinto de la memoria nativa de LangChain que usa `Postgres Chat Memory`), consistente con el resto del proyecto.

- **Credenciales**: `Postgres account` (Postgres).

- **Entradas**: `{ output: string }`, de `Filtrar cierre` (nota 09) — en paralelo a `Sanitizar formato`, **no** después de dividir/enviar. Solo recibe el ítem si `output` no fue `NO_RESPONDER` (si el `AI Agent` cerró la charla, `Filtrar cierre` lo descarta antes de llegar acá).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: `executeQuery`.
  - Query:
    ```sql
    INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido)
    VALUES ($1, $2, 'assistant', $3)
    ```
  - Query Replacement: `={{ [$('When Executed by Another Workflow').item.json.conversation_id, $('When Executed by Another Workflow').item.json.telefono, $json.output] }}`

- **Expresiones clave**:
  - `$json.output` → el texto completo generado por `AI Agent`, no el texto ya sanitizado ni dividido.

- **Comportamiento**: Se ejecuta una sola vez por turno de conversación (no una vez por mensaje dividido).

- **Salidas**: `{ success: true }` (no se consume, nodo final de esta rama).

- **Conexiones**:
  - Nodo(s) anterior(es): `Filtrar cierre` (nota 09; antes `AI Agent` directo).
  - Nodo(s) siguiente(s): ninguno.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Bug 3 encontrado y corregido durante la construcción (2026-08-11)**: este nodo había quedado conectado en serie después de `HTTP Request` en vez de en paralelo desde `AI Agent` — hubiera insertado el mensaje una vez por cada mensaje dividido dentro del loop (duplicados en `mensajes_historial`), usando además el campo equivocado (`$json.output` no existe después de `HTTP Request`). Reconectado en paralelo desde `AI Agent`, confirmado con `n8n_validate_workflow`: 0 errores.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 4 del plan), bug de conexión en serie corregido en la misma sesión.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 22 a 11, predecesor corregido a `Filtrar cierre` (nota 09, nodo agregado el 2026-08-11 pero nunca reflejado acá).
