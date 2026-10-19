# Nodo 05: Traer historial de conversacion

- **ID en n8n**: `6fa74db7-81c6-4a4b-ace4-2a59b6111e74`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, `executeQuery`)
- **Nombre visible**: Traer historial de conversacion
- **Grupo funcional**: Preparación del contexto para el AI Agent
- **Estado**: Productivo

- **Descripción**:
  Trae los últimos 10 mensajes de `mensajes_historial` de esta conversación,
  para que `Preparar reintento` (nodo 28) pueda reconstruir el historial
  reciente si hace falta un reintento por falta de grounding.

- **Rol en el sistema**:
  Es la fuente de historial que usa el mecanismo de reintento (nodo 28) —
  el `AI Agent` normal ya tiene su propio historial vía `Postgres Chat
  Memory` (nodo 17), pero `AI Agent(reintento)` no tiene memoria conectada
  a propósito (ver nodo 17), así que necesita este historial armado a mano.

- **Credenciales**: `Postgres account` (`BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ id, nombre, ... }` de `Cliente existe` (rama true) o
  `Crear cliente nuevo`; lee `conversation_id` de `Llamada de recepción`.
  Viene de: `Cliente existe` (rama true) y `Crear cliente nuevo`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: `executeQuery`.
  - `alwaysOutputData: true`, `executeOnce: false`.
  - Query:
    ```sql
    SELECT contenido, rol FROM mensajes_historial WHERE conversation_id = $1 ORDER BY created_at DESC LIMIT 10
    --- Falta definir cuánto vale N (cantidad de mensajes a recoger)
    ```
  - Query Replacement: `={{ $('Llamada de recepción').item.json.conversation_id }}`

- **Expresiones clave**:
  - `$('Llamada de recepción').item.json.conversation_id` → id de
    conversación del trigger.

- **Comportamiento**: Devuelve hasta 10 filas, más recientes primero
  (`ORDER BY created_at DESC`).

- **Salidas**: lista de `{ contenido, rol }` (puede ser vacía si es
  conversación nueva). Va a: `Preparar entrada`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Cliente existe` (rama true), `Crear cliente
    nuevo`.
  - Nodo(s) siguiente(s): `Preparar entrada`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - El comentario SQL `--- Falta definir cuánto vale N` quedó como texto
    muerto en la query: el `LIMIT 10` ya está fijo y confirmado desde hace
    tiempo (nota archivada `Archivo/cerebro del agente/index.md`,
    2026-07-25) — cosmético, no bloqueante.
  - `Preparar reintento` (nodo 28) consume este historial con
    `$('Traer historial de conversacion').all()` y lo invierte
    (`.reverse()`) para volver a orden cronológico ascendente antes de
    armarlo en texto.

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
