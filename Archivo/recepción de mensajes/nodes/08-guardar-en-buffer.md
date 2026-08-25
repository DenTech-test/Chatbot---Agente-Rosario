# Nodo 08: Guardar en buffer

- **ID en n8n**: `4d317869-ad4c-44c2-a6ca-4074ccbd11e9`
- **Workflow / archivo**: `flows/flow.json` (Agente rosario)
- **Tipo**: Redis (`n8n-nodes-base.redis`, v1)
- **Nombre visible**: Guardar en buffer
- **Grupo funcional**: Buffer de Redis (debounce de mensajes)
- **Estado**: Productivo

- **Descripción**:
  Empuja el mensaje normalizado (serializado como JSON) a una lista de Redis específica de la conversación, acumulando todos los mensajes que lleguen mientras dura el debounce.

- **Rol en el sistema**:
  Es el primer paso del mecanismo de debounce: si el cliente manda varios mensajes seguidos en pocos segundos, cada uno dispara su propia ejecución del webhook, y cada una empuja su mensaje a la misma lista. El nodo `Wait` que sigue le da tiempo a que todos los mensajes "cercanos" se acumulen antes de procesarlos juntos.

- **Credenciales**:
  - `Redis account` (Redis).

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
  Cada ejecución agrega un elemento más a la lista, sin borrar lo anterior. No hay lógica condicional acá.

- **Salidas**:
  - Confirmación de la operación push de Redis.
  - Va a: `Wait`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Edit Fields`.
  - Nodo(s) siguiente(s): `Wait`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Esta lista (`<conversation_id>_buffer`) es leída después por `Leef buffer` y borrada por `Borrar buffer` — las tres operaciones deben usar la misma key (`conversation_id + "_buffer"`) o el mecanismo se rompe.
  - No tiene TTL configurado en este nodo; la limpieza depende de que `Borrar buffer` se ejecute correctamente después del debounce.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado.
