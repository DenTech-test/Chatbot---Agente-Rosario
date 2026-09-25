# Nodo 07: Guardar resumen

- **ID en n8n**: `ed7b636b-2ef3-4b70-a99d-d537907a9eb7`
- **Workflow / archivo**: "Limpieza - Resumir y purgar mensajes_historial" (`JdPyPr0gZHzYdD3z`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, Execute Query)
- **Nombre visible**: Guardar resumen
- **Grupo funcional**: forma parte de la limpieza periódica de `mensajes_historial`
- **Estado**: Productivo

- **Descripción**:
  Inserta el resumen generado en la tabla permanente `resumenes_conversaciones`.

- **Rol en el sistema**:
  Es el punto de no retorno controlado: hasta acá el flujo solo lee y
  genera texto, recién con este INSERT exitoso queda garantizado que la
  conversación tiene un resumen permanente antes de que el siguiente nodo
  borre los mensajes crudos.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `output` (array de OpenAI) desde `Generar resumen`, más
    `conversation_id`/`telefono`/`cantidad_mensajes` recuperados de `Armar
    transcript`.

- **Parámetros técnicos**:
  - Operation: Execute Query
  - Query:
    ```sql
    INSERT INTO resumenes_conversaciones (conversation_id, telefono, resumen, cantidad_mensajes_originales)
    VALUES ($1, $2, $3, $4);
    ```
  - Query Parameters (`queryReplacement`):
    `={{ [ $('Armar transcript').item.json.conversation_id, $('Armar transcript').item.json.telefono, $json.output[0].content[0].text, $('Armar transcript').item.json.cantidad_mensajes ] }}`

- **Expresiones clave**:
  - `$('Armar transcript').item.json.conversation_id` / `.telefono` /
    `.cantidad_mensajes` → recupera los metadatos de la conversación
    (no vienen en el output de `Generar resumen`).
  - `$json.output[0].content[0].text` → el texto plano del resumen, dentro
    del formato array de la Responses API.

- **Comportamiento**:
  Inserta una fila nueva en `resumenes_conversaciones` con el resumen y
  los metadatos de la conversación. Si el INSERT falla, el workflow se
  detiene ahí por comportamiento default de n8n — `Purgar mensajes crudos`
  nunca llega a correr, preservando el orden estricto resumen → borrado.

- **Salidas**:
  - Sin datos relevantes de salida (INSERT).
  - Va a `Purgar mensajes crudos`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Generar resumen`
  - Nodo(s) siguiente(s): `Purgar mensajes crudos`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n — detiene el workflow si falla,
  que es justo la garantía que necesita el orden resumen → borrado).

- **Notas / gotchas**:
  Si en el futuro se agrega manejo de errores custom a este flujo, hay que
  preservar esta garantía de orden: el DELETE de `Purgar mensajes crudos`
  nunca debe ejecutarse si este INSERT no confirmó éxito.

- **Historial de cambios**:
  - 2026-08-05: Creación del nodo, activo desde entonces.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-08-07T15:53:11.167Z); sin cambios de contenido (solo formato del campo "Workflow / archivo").
