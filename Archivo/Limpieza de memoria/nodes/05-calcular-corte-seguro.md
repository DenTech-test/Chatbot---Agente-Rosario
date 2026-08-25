# Nodo 05: Calcular corte seguro

- **ID en n8n**: `3cb513d1-9626-455e-86de-1a9d1f2aa18e`
- **Workflow / archivo**: `Limpieza - Purgar memoria n8n_chat_histories.json`
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Calcular corte seguro
- **Grupo funcional**: forma parte de la limpieza periódica de memoria del AI Agent
- **Estado**: Productivo

- **Descripción**:
  Calcula hasta qué `id` se puede borrar de una sesión sin dejar un mensaje
  `tool` huérfano (sin su `assistant` con `tool_calls` inmediatamente
  antes).

- **Rol en el sistema**:
  Es el nodo que resuelve la causa raíz del bug original: el error 400 de
  OpenAI (`messages with role 'tool' must be a response to a preceeding
  message with 'tool_calls'`) en el `AI Agent` de "Cerebro del agente"
  aparecía porque la ventana de 25 mensajes de `Postgres Chat Memory` podía
  arrancar justo en un mensaje `tool`. Sin este cálculo, cualquier purga por
  conteo fijo podría reproducir el mismo problema en la memoria persistida.

- **Credenciales**:
  N/A

- **Entradas**:
  - Todos los mensajes de la sesión (ordenados por `id` ASC), desde `Traer
    mensajes de la sesión`: `{ id, message }`.

- **Parámetros técnicos**:
  - Lenguaje: JavaScript
  - Resumen del script: calcula un punto de corte "naive" (`rows.length -
    KEEP_TARGET`, con `KEEP_TARGET = 15`) y, si ese punto cae en un mensaje
    `role: tool`, avanza índice por índice hasta encontrar uno que no sea
    `tool`. Si la sesión tiene 15 mensajes o menos, no hace nada (`return
    []`). Si no encuentra un corte seguro dentro del margen (ciclo de tools
    demasiado largo), tampoco purga esa vuelta.

- **Expresiones clave**:
  N/A (nodo Code, no expresiones n8n)

- **Comportamiento**:
  - `KEEP_TARGET = 15`: cuántos mensajes recientes se conservan como
    mínimo.
  - Si `rows.length <= 15` → no purga (`return []`).
  - Si no, calcula `cutIndex = rows.length - 15` y avanza mientras
    `rows[cutIndex].message.type === 'tool'`.
  - Si el avance llega al final del array sin encontrar un corte seguro →
    no purga esa vuelta (caso raro, ciclo de tools muy largo).
  - Si encuentra un corte válido → devuelve `{ session_id, id_corte }`,
    donde `id_corte` es el `id` del primer mensaje que sobrevive.

- **Salidas**:
  - `{ session_id, id_corte }` si hay corte seguro, o ningún item si no hay
    nada que purgar esa vuelta.
  - Va a `Purgar mensajes viejos`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Traer mensajes de la sesión`
  - Nodo(s) siguiente(s): `Purgar mensajes viejos`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  Nunca se borra un `assistant` con `tool_calls` dejando vivo su `tool` de
  respuesta, ni al revés — esa es la regla central de este nodo. Si esta
  lógica se toca a futuro, cualquier cambio debe preservar esa invariante.

- **Historial de cambios**:
  - 2026-08-07: Creación del nodo, activo desde entonces.
