# Nodo 08: Guardar en buffer

- **ID en n8n**: `d4ca1e54-d24d-4e2c-94a8-43dbdc25616c`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Redis (`n8n-nodes-base.redis`, v1)
- **Nombre visible**: Guardar en buffer
- **Grupo funcional**: Buffer de Redis (debounce de mensajes)
- **Estado**: Productivo

- **Descripción**:
  Empuja el mensaje normalizado (serializado como JSON) a una lista de Redis específica de la conversación, acumulando todos los mensajes que lleguen mientras dura el debounce.

- **Rol en el sistema**:
  Es el primer paso del mecanismo de debounce: si el cliente manda varios mensajes seguidos en pocos segundos, cada uno dispara su propia ejecución del webhook, y cada una empuja su mensaje a la misma lista. Después de consultar `Buscar rol`, el nodo `Wait` le da tiempo a que todos los mensajes "cercanos" se acumulen antes de procesarlos juntos.

- **Credenciales**:
  - `Redis account` (id `aXg4118Ge2gpTbDW`).

- **Entradas**:
  - Objeto plano con los datos del mensaje (salida de `Edit Fields`).
  - Viene de: `Edit Fields`.

- **Parámetros técnicos**:
  - Operación: `push` (list push).
  - List: `{{ $json.conversation_id }}_buffer`.
  - Message data: `{{ JSON.stringify($json) }}`.

- **Expresiones clave**:
  - `{{ $json.conversation_id }}_buffer` → key de la lista Redis específica de esta conversación.
  - `{{ JSON.stringify($json) }}` → serializa todo el objeto de `Edit Fields` a texto para guardarlo como un elemento de la lista.

- **Comportamiento**:
  Cada ejecución agrega un elemento más a la lista (con `LPUSH`, al inicio — ver "Notas / gotchas"), sin borrar lo anterior. No hay lógica condicional acá.

- **Salidas**:
  - Confirmación de la operación push de Redis.
  - Va a: `Buscar rol` (salida 0 → entrada 0, `main`).

- **Conexiones**:
  - Nodo(s) anterior(es): `Edit Fields` (salida 0 → entrada 0, `main`).
  - Nodo(s) siguiente(s): `Buscar rol` (salida 0 → entrada 0, `main`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Esta lista (`<conversation_id>_buffer`) es leída después por `Leef buffer` y borrada por `Borrar buffer` — las tres operaciones deben usar la misma key (`conversation_id + "_buffer"`) o el mecanismo se rompe.
  - No tiene TTL configurado en este nodo; la limpieza depende de que `Borrar buffer` se ejecute correctamente después del debounce.
  - **Gotcha del proyecto**: la operación `push` de este nodo Redis hace `LPUSH` (inserta al inicio de la lista) **a propósito** — es lo que hace funcionar el debounce, porque `Verificar debounce` (nodo 11) depende de que `.first()` del array sea siempre el mensaje más reciente. No cambiar a `RPUSH`; si hace falta reordenar, se hace en `Unir mensajes` (nodo 21) por `timestamp`.

- **Historial de cambios**:
  - 2026-10-05: La salida ahora conecta a `Buscar rol`, antes de `Wait` (respuesta-rapida-dentista). Verificado en la versión publicada con `get_workflow_details` de `n8n-nativo` (igual al borrador); `updatedAt` de `n8n_list_workflows`: `2026-10-05T04:34:22.488Z`.
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n y el ID de la credencial; movida a `nodos/1-Entrada/Recepción anterior/`.

## Estado y buffer

- **Key pattern**: `{{ $json.conversation_id }}_buffer` (ej. `7_buffer`).
- **Operación**: `push` (LPUSH — inserta al inicio de la lista).
- **TTL**: N/A (no configurado en este nodo; la key se borra explícitamente en `Borrar buffer`, nodo 12).
- **Propósito del buffer/debounce**: acumular todos los mensajes que el cliente mande en la ventana de 6 s para dentista o 10 s para el resto del nodo `Wait` (09) antes de procesarlos como uno solo.
