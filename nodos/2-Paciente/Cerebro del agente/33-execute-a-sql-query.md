# Nodo 33: Execute a SQL query ("Guardar respuesta del agente")

- **ID en n8n**: `f1ae0ff6-e7ea-4648-b37a-6261bdbba8e0`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, `executeQuery`)
- **Nombre visible**: Execute a SQL query
- **Grupo funcional**: Persistencia del historial de conversación
- **Estado**: Productivo

- **Descripción**:
  Guarda la respuesta final del agente (paciente o dentista) en
  `mensajes_historial`, con `rol = 'assistant'`.

- **Rol en el sistema**:
  Simétrico de `Guardar mensaje del usuario` (nodo 07) — cierra el
  historial de la conversación con lo que el bot efectivamente contestó,
  ya sanitizado para WhatsApp o no según el orden de conexión (ver "Notas /
  gotchas").

- **Credenciales**: `Postgres account` (`BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ output: string }` de `Filtrar cierre1` (rama dentista) o
  `Filtrar cierre` (rama paciente). Viene de: `Filtrar cierre1`, `Filtrar
  cierre`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: `executeQuery`.
  - Query:
    ```sql
    INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido)
    VALUES ($1, $2, 'assistant', $3)
    ```
  - Query Replacement: `={{[ $('Llamada de recepción').item.json.conversation_id, $('Llamada de recepción').item.json.telefono , $json.output ] }}`

- **Expresiones clave**:
  - `$json.output` → el texto de salida que llegó a este nodo, tal cual lo
    dejó `Filtrar cierre`/`Filtrar cierre1` (sin pasar por `Sanitizar
    formato`, que corre en paralelo hacia el envío por WhatsApp).

- **Comportamiento**: Inserta una fila con `rol = 'assistant'` fijo.

- **Salidas**: ítem sin transformar. Nodo hoja, sin conexión de salida.

- **Conexiones**:
  - Nodo(s) anterior(es): `Filtrar cierre1`, `Filtrar cierre`.
  - Nodo(s) siguiente(s): ninguno — nodo terminal.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Guarda el texto sin sanitizar**: este nodo recibe el `output` directo
    de `Filtrar cierre`/`Filtrar cierre1`, en paralelo (fan-out) a
    `Sanitizar formato` — así que lo que queda en `mensajes_historial` no
    tiene la conversión markdown → WhatsApp que sí recibe el texto
    efectivamente enviado al paciente (negrita `**`→`*`, viñetas, etc.). No
    es un bug: solo hay que tenerlo en cuenta si se lee el historial
    esperando el formato exacto que vio el paciente.

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
