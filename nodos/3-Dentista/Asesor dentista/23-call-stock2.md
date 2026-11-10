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
    - `contextoTemporal`: `={{ $('When Executed by Another Workflow').item.json.contextoTemporal }}`
    - `idioma`: `={{ $('When Executed by Another Workflow').item.json.idioma }}` (schema string, `required: false`).
  - `matchingColumns: []`; `attemptToConvertTypes: false`.
  - Schema: `dentista_id: number`; `nombre`, `chatInput`,
    `conversationId` `contextoTemporal` e `idioma: string`. Los seis tienen
    `required: false`, `defaultMatch: false`, `display: true`,
    `canBeUsedToMatch: true` y `removed: false`.
  - `convertFieldsToString: true`.
  - `options`: `{}`.

- **Expresiones clave**:
  Los seis inputs se leen del trigger original, no del ítem actual:

```json
{
  "dentista_id": "={{ $('When Executed by Another Workflow').item.json.dentista_id }}",
  "nombre": "={{ $('When Executed by Another Workflow').item.json.nombre }}",
  "chatInput": "={{ $('When Executed by Another Workflow').item.json.chatInput }}",
  "conversationId": "={{ $('When Executed by Another Workflow').item.json.conversationId }}",
  "contextoTemporal": "={{ $('When Executed by Another Workflow').item.json.contextoTemporal }}",
  "idioma": "={{ $('When Executed by Another Workflow').item.json.idioma }}"
}
```

  `chatInput` es el mensaje original del dentista. `contextoTemporal`
  conserva la fecha y hora recibida por el Asesor: no la calcula este nodo.

- **Comportamiento**: `idioma` sale del trigger original, sin default en esta llamada; Stock usa `es-AR` si no recibe valor.  ejecuta "Stock" y espera su respuesta.

- **Salidas**:
  - `{ output: <texto de Stock> }`, que puede ser una respuesta normal,
    `NO_RESPONDER` o `DERIVAR_ASESOR`.
  - Va a: `If: ¿Stock lo devuelve?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿Es stock?` (rama `true`).
  - Nodo(s) siguiente(s): `If: ¿Stock lo devuelve?` (main, índice 0).

- **Manejo de errores (configuración)**: N/A (sin `onError`, sin
  `alwaysOutputData`, sin reintentos). El último nodo de Stock es el
  `AI Agent`; si devuelve 0 ítems, el `If` siguiente no corre y este camino
  no devuelve respuesta. Si Stock falla, falla todo el Asesor.

- **Notas / gotchas**:
  - El sufijo `2` lo puso n8n al copiar el nodo; no hay un `Call 'Stock'1`.

- **Historial de cambios**:
  - 2026-11-10 (escalón 4b del portugués): Suma input `idioma` y su schema string sin cambiar el destino ni el resto del mapeo. Publicado `bdb52fa4-763f-44f4-8369-1ea7d5b4ee86` = borrador; `updatedAt: 2026-11-10T11:24:11.450Z`. Leído con n8n-nativo; conexiones sin cambios.
  - 2026-10-03 (Ronda 1 de `Archivo/Stock/planes/2026-10-03-stock-uso-suelto.md`): pasa
    `contextoTemporal` desde el trigger del Asesor al input nuevo de Stock.
    Leído en la versión publicada `0adcbe59-e4bf-477f-a27d-13dad190e40e`,
    igual al borrador; `updatedAt: 2026-10-03T21:17:05.584Z`.
    Conexiones sin cambios.
  - 2026-09-29 (escalón 4): nodo creado por Dueño.
  - 2026-10-01: nota nueva, escrita contra n8n (updatedAt
    2026-10-01T17:45:56.401Z).

## Sub-workflow invocado

- **Workflow invocado**: `Stock` (`p3z8kXAtFMURi26C`) — documentado en
  `nodos/7-Stock/Stock/` e `index/7-Stock/Stock.md`.
- **Tools que expone**: N/A: ejecuta el agente Stock; sus seis tools están
  documentadas en `index/7-Stock/Stock.md`.
- **Input que espera**: `{ dentista_id: number, nombre: string, chatInput: string, conversationId: string, contextoTemporal: string, idioma: string }`.
- **Output que devuelve**: `{ output: string }`.
