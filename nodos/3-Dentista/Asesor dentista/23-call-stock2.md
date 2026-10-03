# Nodo 23: Call 'Stock'2

- **ID en n8n**: `608da88b-8a68-4847-99a1-f162281bf19d`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3) — ejecución directa, no una tool del `AI Agent`
- **Nombre visible**: Call 'Stock'2
- **Grupo funcional**: Camino directo a Stock (escalón 4)
- **Estado**: Productivo desde el 2026-09-29; probado el 2026-10-01 (stock 5/5 directo, sin pasar por el Asesor).

- **Descripción**:
  Ejecuta el sub-workflow "Stock" con el mensaje original del dentista
  cuando el `Clasificador` dijo "stock".

- **Rol en el sistema**:
  Es el camino barato: Stock contesta sin que el `AI Agent` del Asesor
  (Terra) haya corrido. Hay dos nodos que llaman a Stock (este y `Call
  'Stock'`, nota 17), uno por camino, para que no haya ida y vuelta
  infinita entre los dos agentes.

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**: el ítem `{ text }` de la rama `true` de `If: ¿Es stock?`. Los
  inputs que manda no salen de ahí, sino del trigger (ver "Parámetros
  técnicos").

- **Parámetros técnicos**:
  - Source: Database → workflow "Stock" (`p3z8kXAtFMURi26C`).
  - Workflow Inputs (`mappingMode: defineBelow`):
    - `dentista_id`: `={{ $('When Executed by Another Workflow').item.json.dentista_id }}`
    - `nombre`: `={{ $('When Executed by Another Workflow').item.json.nombre }}`
    - `chatInput`: `={{ $('When Executed by Another Workflow').item.json.chatInput }}`
    - `conversationId`: `={{ $('When Executed by Another Workflow').item.json.conversationId }}`
  - `convertFieldsToString: true`.
  - `options`: `{}`.

- **Expresiones clave**:
  - `$('When Executed by Another Workflow').item.json.<campo>` → los 4
    campos del trigger, igual que `Call 'Stock'` (nota 17).

- **Comportamiento**: ejecuta "Stock" y espera su respuesta.

- **Salidas**:
  - `{ output: <texto de Stock> }`, que puede ser una respuesta normal,
    `NO_RESPONDER` o `DERIVAR_ASESOR`.
  - Va a: `If: ¿Stock lo devuelve?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿Es stock?` (rama `true`).
  - Nodo(s) siguiente(s): `If: ¿Stock lo devuelve?` (main, índice 0).

- **Manejo de errores (configuración)**: N/A (sin `onError`, sin
  `alwaysOutputData`). Stock siempre devuelve un ítem (su último nodo es el
  `AI Agent`), así que el `If` siguiente siempre corre; si Stock falla, falla
  todo el Asesor.

- **Notas / gotchas**:
  - El sufijo `2` lo puso n8n al copiar el nodo; no hay un `Call 'Stock'1`.

- **Historial de cambios**:
  - 2026-09-29 (escalón 4): nodo creado por Dueño.
  - 2026-10-01: nota nueva, escrita contra n8n (updatedAt
    2026-10-01T17:45:56.401Z).

## Sub-workflow invocado

- **Workflow invocado**: `Stock` (`p3z8kXAtFMURi26C`) — documentado en
  `nodos/7-Stock/Stock/` e `index/7-Stock/Stock.md`.
- **Input que espera**: `{ dentista_id: number, nombre: string, chatInput: string, conversationId: string }`.
- **Output que devuelve**: `{ output: string }`.
