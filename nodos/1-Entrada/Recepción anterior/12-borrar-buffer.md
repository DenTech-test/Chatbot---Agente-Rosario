# Nodo 12: Borrar buffer

- **ID en n8n**: `05c5cd09-4aa1-41d2-bd45-acfaa8a6ab59`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Redis (`n8n-nodes-base.redis`, v1)
- **Nombre visible**: Borrar buffer
- **Grupo funcional**: Buffer de Redis (debounce de mensajes)
- **Estado**: Productivo

- **Descripción**:
  Borra de Redis la lista de mensajes acumulados para esta conversación, una vez que se confirmó que esta ejecución es la que va a procesar el lote completo.

- **Rol en el sistema**:
  Limpia el estado del buffer para que la próxima tanda de mensajes de esta misma conversación empiece de cero, evitando que mensajes viejos ya procesados se mezclen con los nuevos.

- **Credenciales**:
  - `Redis account` (id `aXg4118Ge2gpTbDW`).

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
  - Va a: `Incrementar tope`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Verificar debounce` (rama `Seguir`).
  - Nodo(s) siguiente(s): `Incrementar tope`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Importante: este delete ocurre ANTES de terminar de procesar los mensajes (`Split Out`, `Parsear mensaje`, etc.). Si el procesamiento posterior falla, el buffer ya se borró — no hay reintento automático del lote.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n y el ID de la credencial; movida a `nodos/1-Entrada/Recepción anterior/`.

## Estado y buffer

- **Key pattern**: `{{ $('Guardar en buffer').item.json.conversation_id }}_buffer`.
- **Operación**: `delete`.
- **TTL**: N/A.
- **Propósito del buffer/debounce**: cerrar el ciclo de debounce, dejando la key lista para el próximo lote de mensajes de esta conversación.
  - 2026-10-01: revisada contra n8n (updatedAt 2026-09-29T17:47:46.865Z); la salida ya no va a `Split Out` sino a `Incrementar tope` (tope de 40 respuestas por hora, escalón 2 de `today's plan/reduccion-tokens-openai.md`). `Recuperar mensajes` vuelve a leer el `message` de este nodo por nombre.
