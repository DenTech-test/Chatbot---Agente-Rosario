# Nodo 03: Loop conversaciones

- **ID en n8n**: `2f7db602-ce91-4c16-8a3e-ad9ee033bb2b`
- **Workflow / archivo**: "Limpieza - Resumir y purgar mensajes_historial" (`JdPyPr0gZHzYdD3z`)
- **Tipo**: Split In Batches (`n8n-nodes-base.splitInBatches`, v3)
- **Nombre visible**: Loop conversaciones
- **Grupo funcional**: forma parte de la limpieza periódica de `mensajes_historial`
- **Estado**: Productivo

- **Descripción**:
  Procesa las conversaciones a archivar una por una, en vez de todas juntas.

- **Rol en el sistema**:
  Evita mezclar transcripts de conversaciones distintas en un mismo prompt
  de resumen, y limita el tamaño de cada llamado a IA a una sola
  conversación.

- **Credenciales**:
  N/A

- **Entradas**:
  - Lista de conversaciones desde `Conversaciones a archivar` (primera
    vuelta) o desde `Purgar mensajes crudos` (vueltas siguientes, cierre del
    loop).

- **Parámetros técnicos**:
  - Batch Size: 1

- **Expresiones clave**:
  N/A

- **Comportamiento**:
  Cada vuelta saca un item de la cola y lo manda por la rama de
  procesamiento. Cuando no quedan items, termina el workflow sin más
  acción.

- **Salidas**:
  - Output 0 (loop done): sin items, fin del workflow.
  - Output 1 (item actual): `{ conversation_id, telefono, ultimo_mensaje, cantidad_mensajes }`, va a `Traer mensajes de la conversación`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Conversaciones a archivar`, `Purgar mensajes crudos` (cierra el loop)
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 | no quedan conversaciones sin procesar | sin conexión (fin del workflow) |
    | Output 1 | queda al menos una conversación sin procesar | `Traer mensajes de la conversación` |

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  Mismo patrón que `Loop sesiones` del flujo `Limpieza de memoria`: el loop
  se cierra reconectando el último nodo de la rama de procesamiento
  (`Purgar mensajes crudos`) de vuelta a este nodo, no a un nodo intermedio.
  Bug de conexión evitado desde el diseño original (2026-08-05) por
  comparación directa con ese patrón ya conocido.

- **Historial de cambios**:
  - 2026-08-05: Creación del nodo, activo desde entonces.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-08-07T15:53:11.167Z); sin cambios de contenido (solo formato del campo "Workflow / archivo").
