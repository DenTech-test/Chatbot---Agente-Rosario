# Nodo 08: Purgar mensajes crudos

- **ID en n8n**: `e93f3e9b-5fb2-4648-9bcf-6d1b1422a0e3`
- **Workflow / archivo**: "Limpieza - Resumir y purgar mensajes_historial" (`JdPyPr0gZHzYdD3z`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, Execute Query)
- **Nombre visible**: Purgar mensajes crudos
- **Grupo funcional**: forma parte de la limpieza periódica de `mensajes_historial`
- **Estado**: Productivo

- **Descripción**:
  Borra de `mensajes_historial` todos los mensajes de la conversación ya
  resumida.

- **Rol en el sistema**:
  Es el paso que efectivamente libera espacio — solo corre después de que
  `Guardar resumen` confirmó que el resumen quedó guardado, así que nunca
  se pierde información sin haber sido archivada antes.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `conversation_id` desde `Armar transcript` (vía referencia directa al
    nodo, no del item inmediato anterior).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: Execute Query
  - Query:
    ```sql
    DELETE FROM mensajes_historial WHERE conversation_id = $1;
    ```
  - Query Parameters (`queryReplacement`): `={{ [ $('Armar transcript').item.json.conversation_id ] }}`

- **Expresiones clave**:
  - `$('Armar transcript').item.json.conversation_id` → identifica qué
    conversación borrar, la misma que se acaba de resumir.

- **Comportamiento**:
  Borra todas las filas de `mensajes_historial` con ese `conversation_id`.
  Solo se ejecuta si `Guardar resumen` tuvo éxito (comportamiento default
  de n8n al detenerse ante error).

- **Salidas**:
  - Sin datos relevantes de salida (DELETE).
  - Vuelve a `Loop conversaciones`, para procesar la siguiente conversación.

- **Conexiones**:
  - Nodo(s) anterior(es): `Guardar resumen`
  - Nodo(s) siguiente(s): `Loop conversaciones` (cierra el loop, mismo
    patrón que `Purgar mensajes viejos` en `Limpieza - Purgar memoria
    n8n_chat_histories`)

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  Bug de conexión encontrado y corregido durante la construcción
  (2026-08-05): el loop se cerraba en `Traer mensajes de la conversación`
  en vez de acá — ya recableado correctamente
  (`n8n_validate_workflow`: 0 errores).

- **Historial de cambios**:
  - 2026-08-05: Creación del nodo, activo desde entonces.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-08-07T15:53:11.167Z); sin cambios de contenido (solo formato del campo "Workflow / archivo").
