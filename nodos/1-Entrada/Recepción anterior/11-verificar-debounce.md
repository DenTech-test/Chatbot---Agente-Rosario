# Nodo 11: Verificar debounce

- **ID en n8n**: `98e04c96-641a-4e4e-825b-0e28204d547b`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Switch (`n8n-nodes-base.switch`, v3.4)
- **Nombre visible**: Verificar debounce
- **Grupo funcional**: Buffer de Redis (debounce de mensajes)
- **Estado**: Productivo

- **Descripción**:
  Compara el `body.id` del último mensaje guardado en el buffer contra el `body.id` del mensaje que disparó esta ejecución puntual, para decidir si esta es la ejecución "ganadora" que debe procesar el lote completo.

- **Rol en el sistema**:
  Como cada mensaje dentro de la ventana de debounce dispara su propia ejecución completa del workflow (cada una con su propio `Wait` de 6 o 10 s según el rol), este nodo evita que el lote se procese N veces (una por cada mensaje). Solo la ejecución cuyo mensaje coincide con el último elemento del buffer (el más reciente) sigue adelante.

- **Credenciales**: N/A.

- **Entradas**:
  - `message` (array de strings JSON del buffer) + datos de `Edit Fields` de esta ejecución.
  - Viene de: `Leef buffer`.

- **Parámetros técnicos**:
  - Regla única, combinador `and`, salida renombrada `Seguir`; `caseSensitive: true`, `typeValidation: strict`, versión de condiciones `3`.
    - Condición: `={{ $json.message ? String(JSON.parse($json.message.first()).body?.id ?? '') : '' }}` (string, `equals`) `={{ String($('Edit Fields').first().json.body.id) }}`.
  - Fallback: `extra`, renombrado a `No hacer nada`.

- **Expresiones clave**:
  - `={{ $json.message ? String(JSON.parse($json.message.first()).body?.id ?? '') : '' }}` → `body.id` del primer elemento de `message` (el más reciente empujado, por el `LPUSH` de `Guardar en buffer`), o string vacío si `message` no existe.
  - `={{ String($('Edit Fields').first().json.body.id) }}` → `body.id` del mensaje que disparó esta ejecución puntual.

- **Comportamiento**:
  - Si coinciden → esta ejecución es la del mensaje más reciente → sigue por `Seguir` hacia `Borrar buffer`.
  - Si no coinciden (llegó un mensaje más nuevo mientras esta ejecución esperaba, o `message` viene vacío) → cae en el fallback `No hacer nada`, sin conexión → esta ejecución muere silenciosamente.

- **Salidas**:
  - Rama `Seguir`: mismo dato de entrada, sin modificar.
  - A qué nodo(s) va: `Borrar buffer` (solo rama `Seguir` conectada).

- **Conexiones**:
  - Nodo(s) anterior(es): `Leef buffer` (salida 0 → entrada 0, `main`).
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 — Seguir | `body.id` del buffer coincide con el de esta ejecución | `Borrar buffer` (entrada 0, `main`) |
    | Output 1 — No hacer nada (fallback) | no coincide, o `message` vacío | (sin conectar — fin del flujo) |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Se compara el id del mensaje de Chatwoot (`body.id`), convertido a texto en ambos lados para la validación estricta. `source_id` puede faltar en la bandeja de pruebas (tema 26). La guarda devuelve `''` si no hay `message` o falta `body.id` en el mensaje del buffer.
  - Este es el corazón del mecanismo anti-duplicados del debounce: asume que `message.first()` es el mensaje más reciente empujado a la lista Redis — depende de que `Guardar en buffer` siga usando `LPUSH` (ver gotcha del nodo 08). Si en algún momento cambia la operación de push a otra que altere el orden, este nodo dejaría de funcionar como se espera.

- **Historial de cambios**:
  - 2026-10-05: Tema 26: compara `body.id` como texto y usa `Edit Fields.first()` (respuesta-rapida-dentista). Verificado en la versión publicada con `get_workflow_details` de `n8n-nativo` (igual al borrador); `updatedAt` de `n8n_list_workflows`: `2026-10-05T04:34:22.488Z`.
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n. **Cambio real detectado**: la condición ahora incluye una guarda ternaria (`$json.message ? ... : ''`) que la nota anterior no tenía; se documentó en "Discrepancias" de `project status/node-list-sistema.md`. Movida a `nodos/1-Entrada/Recepción anterior/`.
