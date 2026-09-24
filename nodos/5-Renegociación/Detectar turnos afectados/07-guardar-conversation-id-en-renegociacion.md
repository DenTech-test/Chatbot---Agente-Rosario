# Nodo 07: Guardar conversation_id en renegociación

- **ID en n8n**: `27ef6bc4-d11e-4d3f-837c-a0cfdda4de38`
- **Workflow / archivo**: "Detectar turnos afectados" (`QQNHlE4sFH5Lt74l`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7, `executeQuery`)
- **Nombre visible**: Guardar conversation_id en renegociación
- **Grupo funcional**: Mensaje saliente iniciado por el bot (Fase 3) / soporte del barrido de vencimiento
- **Estado**: Productivo, aplicado el 2026-09-08.

- **Descripción**:
  Guarda en la fila recién creada de `renegociaciones_activas` el `conversation_id` de Chatwoot que ya calculó el nodo anterior, para que el workflow "Vencer renegociaciones" pueda usarlo más adelante y avisarle al paciente por WhatsApp si la renegociación vence sin resolverse.

- **Rol en el sistema**:
  Sin este dato, el barrido de vencimiento (`today's plan/plan maestro de mejora/renegociacion-vencida.md`) no tendría forma de saber a qué conversación de Chatwoot avisarle al paciente que su turno quedó cancelado — tendría que volver a buscarlo él mismo, con el mismo riesgo de reventar contra la API de Chatwoot que ya resolvieron los dos nodos anteriores.

- **Credenciales**: `Postgres account` (`BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ payload: [{ id, last_activity_at, ... }] }` de `Buscar conversación vigente`; también lee `Insertar renegociaciones` para el `id` de la fila.

- **Parámetros técnicos**:
  - Operation: `executeQuery`.
  - Query:
    ```sql
    UPDATE renegociaciones_activas
    SET conversation_id = $1
    WHERE id = $2
    RETURNING id
    ```
  - Query Replacement:
    ```
    ={{ [$('Buscar conversación vigente').item.json.payload.sort((a,b) => b.last_activity_at - a.last_activity_at)[0].id, $('Insertar renegociaciones').item.json.id] }}
    ```
  - `onError`: `continueRegularOutput`.

- **Expresiones clave**:
  - `$1` es la misma expresión, byte a byte, que usa después `Call 'Renegociación de turno'` para su propio campo `conversation_id` — la conversación vigente se calcula una sola vez conceptualmente, aunque se evalúe dos veces (una acá, otra en el nodo siguiente).
  - `$2` = `$('Insertar renegociaciones').item.json.id` → el `id` de la fila de `renegociaciones_activas` recién creada.

- **Comportamiento**: Si el `UPDATE` no matchea ninguna fila (no debería pasar: la fila la acaba de crear `Insertar renegociaciones` un par de nodos antes), el `RETURNING id` vuelve vacío pero el `onError: continueRegularOutput` igual deja pasar el ítem hacia adelante.

- **Salidas**: `{ id }` si el UPDATE afectó una fila; el ítem de entrada sin ese campo si falló (por `continueRegularOutput`) → `Call 'Renegociación de turno'`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar conversación vigente`.
  - Nodo(s) siguiente(s): `Call 'Renegociación de turno'`.

- **Manejo de errores (configuración)**: `onError: continueRegularOutput` — si el `UPDATE` falla (blip de DB, o la expresión de `$1` no resuelve porque el contacto no tiene conversación en Chatwoot, riesgo preexistente que `Call 'Renegociación de turno'` ya tiene igual), el ítem sigue igual hacia `Call 'Renegociación de turno'`: el paciente se contacta en tiempo real lo mismo, solo se pierde el `conversation_id` guardado en la fila.

- **Notas / gotchas**:
  - **No-bloqueante a propósito** (decisión 9 de `renegociacion-vencida.md`): contactar al paciente vale más que persistir el `conversation_id`. Si este UPDATE falla, la fila queda con `conversation_id` NULL, y si esa renegociación después vence sin resolverse, el barrido "Vencer renegociaciones" la cierra por la vía de aviso a Telegram (`Avisar gap por telegram`) en vez de WhatsApp — ver `nodos/5-Renegociación/Vencer renegociaciones/06-tiene-conversacion.md`.
  - `RETURNING id` garantiza que el camino feliz emita una fila real (con `pairedItem`), para que `Call 'Renegociación de turno'` no se quede sin ítem de entrada.

- **Historial de cambios**:
  - 2026-09-08 (`today's plan/plan maestro de mejora/renegociacion-vencida.md`, Parte A): nodo creado entre `Buscar conversación vigente` y `Call 'Renegociación de turno'` (antes conectados directo), con `RETURNING id` + `onError: continueRegularOutput`. `n8n_validate_workflow` confirmado limpio salvo el falso positivo de `typeVersion 2.7` (n8n 2.65.1 crea el nodo Postgres en v2.7, el catálogo del MCP solo llega a 2.6).
  - 2026-09-24: nota nueva — el nodo existía en n8n desde el 2026-09-08 pero nunca había tenido nota propia (no estaba entre las 26 notas originales de la Fase 3, movidas por el L0).
