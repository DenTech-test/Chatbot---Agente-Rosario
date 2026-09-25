# Nodo 05: Calcular corte seguro

- **ID en n8n**: `3cb513d1-9626-455e-86de-1a9d1f2aa18e`
- **Workflow / archivo**: "Limpieza - Purgar memoria n8n_chat_histories" (`JEBhk4uylKdWfKNZ`)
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

- **Credenciales**: N/A.

- **Entradas**:
  - Todos los mensajes de la sesión (ordenados por `id` ASC), desde `Traer
    mensajes de la sesión`: `{ id, message }`.

- **Parámetros técnicos**:
  - Modo: Run Once for All Items (default).
  - Lenguaje: JavaScript.
  - Código completo (17 líneas, crítico — resuelve la causa raíz del bug de
    error 400 de OpenAI, se copia entero por la baranda 11):
    ```javascript
    const KEEP_TARGET = 15;

    const rows = $input.all().map(item => item.json); // ya vienen ordenados por id ASC
    const sessionId = $('Loop sesiones').item.json.session_id;

    if (rows.length <= KEEP_TARGET) {
      return []; // nada que purgar todavía
    }

    let cutIndex = rows.length - KEEP_TARGET;

    // nunca dejar un mensaje "tool" como el primero que sobrevive
    while (cutIndex < rows.length && rows[cutIndex].message.type === 'tool') {
      cutIndex++;
    }

    if (cutIndex >= rows.length) {
      return []; // caso raro: ciclo de tools tan largo que no hay corte seguro dentro del margen, no purgar esta vuelta
    }

    return [{ json: { session_id: sessionId, id_corte: rows[cutIndex].id } }];
    ```

- **Expresiones clave**: N/A (nodo Code; usa `$('Loop sesiones').item.json.session_id` como referencia de nodo dentro del script, no una expresión `{{...}}`).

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
  - Nodo(s) anterior(es): `Traer mensajes de la sesión`.
  - Nodo(s) siguiente(s): `Purgar mensajes viejos`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  Nunca se borra un `assistant` con `tool_calls` dejando vivo su `tool` de
  respuesta, ni al revés — esa es la regla central de este nodo. Si esta
  lógica se toca a futuro, cualquier cambio debe preservar esa invariante.

- **Historial de cambios**:
  - 2026-08-07: Creación del nodo, activo desde entonces.
  - 2026-09-24: primera documentación (L8); revisada contra n8n (updatedAt
    del workflow 2026-08-29T15:13:21.797Z). El código coincide exacto con lo
    ya descripto en la nota archivada; se agrega el bloque de código
    completo (antes solo resumido) por la baranda 11.
