# Nodo 12: Borrar buffer

- **ID en n8n**: `3ac9e304-289b-4c42-bb7a-4f4236801f1b`
- **Workflow / archivo**: `flows/flow.json` (Agente rosario)
- **Tipo**: Redis (`n8n-nodes-base.redis`, v1)
- **Nombre visible**: Borrar buffer
- **Grupo funcional**: Buffer de Redis (debounce de mensajes)
- **Estado**: Productivo

- **Descripción**:
  Borra de Redis la lista de mensajes acumulados para esta conversación, una vez que se confirmó que esta ejecución es la que va a procesar el lote completo.

- **Rol en el sistema**:
  Limpia el estado del buffer para que la próxima tanda de mensajes de esta misma conversación empiece de cero, evitando que mensajes viejos ya procesados se mezclen con los nuevos.

- **Credenciales**:
  - `Redis account` (Redis).

- **Entradas**:
  - Datos de la ejecución ganadora del debounce.
  - Viene de: `Verificar debounce` (rama `Seguir`).

- **Parámetros técnicos**:
  - Operación: `delete`.
  - Key: `{{ $('Guardar en buffer').item.json.conversation_id }}_buffer`.

- **Expresiones clave**:
  - `{{ $('Guardar en buffer').item.json.conversation_id }}_buffer` → misma key usada en `Guardar en buffer` y `Leef buffer`.

- **Comportamiento**:
  Elimina la key completa de Redis, sin condición.

- **Salidas**:
  - Confirmación de la operación delete.
  - Va a: `Split Out`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Verificar debounce` (rama `Seguir`).
  - Nodo(s) siguiente(s): `Split Out`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Importante: este delete ocurre ANTES de terminar de procesar los mensajes (`Split Out`, `Parsear mensaje`, etc.). Si el procesamiento posterior falla, el buffer ya se borró — no hay reintento automático del lote.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado.
