# Nodo 05: Armar transcript

- **ID en n8n**: `2383bd71-dd1d-4e9c-b90c-78aa9aac1d9b`
- **Workflow / archivo**: "Limpieza - Resumir y purgar mensajes_historial" (`JdPyPr0gZHzYdD3z`)
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Armar transcript
- **Grupo funcional**: forma parte de la limpieza periódica de `mensajes_historial`
- **Estado**: Productivo

- **Descripción**:
  Consolida las filas de mensajes de la conversación actual en un solo
  texto plano, listo para mandarle al modelo de resumen.

- **Rol en el sistema**:
  Puente entre el formato tabular de Postgres y el texto libre que necesita
  el prompt de `Generar resumen` — mismo patrón que usaba `Preparar
  entrada` antes de la limpieza del 2026-08-05.

- **Credenciales**:
  N/A

- **Entradas**:
  - Todas las filas `{ rol, contenido, created_at }` de `Traer mensajes de
    la conversación`.

- **Parámetros técnicos**:
  - Modo: Run Once for All Items
  - Lenguaje: JavaScript
  - Código completo (11 líneas, corto y crítico — arma la materia prima del
    resumen que después habilita el borrado, se copia entero por la
    baranda 11):
    ```javascript
    const rows = $input.all().map(item => item.json);
    const transcript = rows.map(r => `${r.rol}: ${r.contenido}`).join('\n');

    return [{
      json: {
        conversation_id: $('Conversaciones a archivar').item.json.conversation_id,
        telefono: $('Conversaciones a archivar').item.json.telefono,
        cantidad_mensajes: rows.length,
        transcript
      }
    }];
    ```

- **Expresiones clave**:
  - `$('Conversaciones a archivar').item.json.conversation_id` /
    `.telefono` → recupera los datos de la conversación actual del loop,
    ya que las filas de entrada de este nodo son mensajes individuales, no
    la conversación en sí.

- **Comportamiento**:
  Recorre todas las filas recibidas (`$input.all()`), las convierte en
  líneas `rol: contenido` unidas por salto de línea, y devuelve un único
  item con el transcript completo más los metadatos de la conversación.

- **Salidas**:
  - `{ conversation_id, telefono, cantidad_mensajes, transcript }` (un solo
    item, sin importar cuántos mensajes tenía la conversación).
  - Va a `Generar resumen`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Traer mensajes de la conversación`
  - Nodo(s) siguiente(s): `Generar resumen`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  Los nodos siguientes (`Guardar resumen`, `Purgar mensajes crudos`) leen
  `conversation_id`/`telefono`/`cantidad_mensajes` de este nodo (no de
  `Conversaciones a archivar` directamente) porque es el último punto del
  flujo donde esos datos quedan disponibles junto al resultado del resumen.

- **Historial de cambios**:
  - 2026-08-05: Creación del nodo, activo desde entonces.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-08-07T15:53:11.167Z); corregido en el cierre del lote: se agrega el código completo del nodo (antes solo resumido en prosa), por ser corto y crítico (baranda 11).
