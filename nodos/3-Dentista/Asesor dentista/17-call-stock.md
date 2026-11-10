# Nodo 17: Call 'Stock'

- **ID en n8n**: `86d0087b-6ef8-4792-a342-0debc82077a5`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3) — ejecución directa, no una tool del `AI Agent`
- **Nombre visible**: Call 'Stock'
- **Grupo funcional**: Derivación al asistente de Stock (pipeline 7)
- **Estado**: Productivo, retest end-to-end 4/4 por WhatsApp (2026-09-16, ver `today's plan/control-de-stock.md` paso 16).

- **Descripción**:
  Ejecuta el sub-workflow "Stock" con el mismo mensaje que le escribió el
  dentista, y devuelve su respuesta como respuesta final de "Asesor
  dentista" — el dentista nunca ve el sentinel `DERIVAR_STOCK`, recibe
  directo lo que contesta Stock.

- **Rol en el sistema**:
  Es el punto de enganche entre los dos agentes: mantiene la lógica de
  insumos/stock en un asistente separado (prompt propio, tools propias) en
  vez de sumarla al prompt ya extenso de "Asesor dentista" — mismo criterio
  de separación de responsabilidades que ya se usó para crear "Asesor
  dentista" como agente aparte del de pacientes.

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**: ítem que llega por la rama `false` de `If: ¿Ya pasó por stock?`
  (o sea, el `AI Agent` contestó `DERIVAR_STOCK` y el mensaje no había
  pasado por Stock)
  (la salida del `AI Agent`, con `output: 'DERIVAR_STOCK'`) — pero los
  inputs que manda no salen de ahí, sino del trigger original (ver
  "Parámetros técnicos").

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
  - `options: {}`.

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

- **Comportamiento**: `idioma` sale del trigger original, sin default en esta llamada; Stock usa `es-AR` si no recibe valor.  Ejecuta "Stock" con los 6 inputs mapeados, esperando su
  respuesta (no es fire-and-forget: el resultado se usa como respuesta
  final).

- **Salidas**: `{ output: <texto de Stock> }` — mismo shape que devuelve el
  `AI Agent` de "Asesor dentista", así "Cerebro del agente" no tiene que
  distinguir si la respuesta vino de "Asesor dentista" o de "Stock" vía
  derivación. Va a `If: ¿Stock lo devuelve?1`, que la deja salir por
  `No Operation, do nothing1` o la cambia por el mensaje fijo si es
  `DERIVAR_ASESOR`.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿Ya pasó por stock?` (rama `false`).
  - Nodo(s) siguiente(s): `If: ¿Stock lo devuelve?1` (main, índice 0).

- **Manejo de errores (configuración)**: N/A (sin `onError`, reintentos
  ni `alwaysOutputData`). Si Stock devuelve 0 ítems, el `If` siguiente no
  corre y este camino no devuelve respuesta; si falla, falla el Asesor.

- **Notas / gotchas**:
  - **El sentinel duplica un turno en la memoria compartida** (mismo
    `conversationId` que usa "Cerebro del agente" y otros agentes) — el
    dentista escribe una vez, pero quedan dos turnos en
    `n8n_chat_histories`/`mensajes_historial`: el mensaje original y la
    respuesta `DERIVAR_STOCK` del `AI Agent` de "Asesor dentista", más el
    intercambio real con "Stock". Aceptado igual que ya lo está para
    `NO_RESPONDER` (nota de diseño del changelog v19 de
    `prompt-asesor-dentista.md`).
  - No completa `modificado_por` ni ningún campo de `turnos` — no escribe en
    la base directamente, solo reenvía el mensaje.

- **Historial de cambios**:
  - 2026-11-10 (escalón 4b del portugués): Suma input `idioma` y su schema string sin cambiar el destino ni el resto del mapeo. Publicado `bdb52fa4-763f-44f4-8369-1ea7d5b4ee86` = borrador; `updatedAt: 2026-11-10T11:24:11.450Z`. Leído con n8n-nativo; conexiones sin cambios.
  - 2026-10-03 (Ronda 1 de `Archivo/Stock/planes/2026-10-03-stock-uso-suelto.md`): pasa
    `contextoTemporal` desde el trigger del Asesor al input nuevo de Stock.
    Leído en la versión publicada `0adcbe59-e4bf-477f-a27d-13dad190e40e`,
    igual al borrador; `updatedAt: 2026-10-03T21:17:05.584Z`.
    Conexiones sin cambios.
  - 2026-09-16 (`today's plan/control-de-stock.md`, paso 16): nodo creado,
    conectado a la rama `true` de `If: ¿deriva a stock?`, retest end-to-end
    4/4 el mismo día.
  - 2026-09-24 (L5): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T15:05:14.818Z).
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-28T20:27:48.537Z); mapeo de los 4 inputs sin cambios; "Sub-workflow invocado" ahora apunta a la documentación de Stock (`nodos/7-Stock/Stock/`, `index/7-Stock/Stock.md`) en vez de "diferida al L10".
  - 2026-09-28: corrección post-auditoría (L11b): la línea de revisión contra n8n estaba al final de "Sub-workflow invocado"; movida acá.
  - 2026-10-01: revisada contra n8n (updatedAt 2026-10-01T17:45:56.401Z); desde el escalón 4 ya no es el nodo final: lo precede `If: ¿Ya pasó por stock?` y lo sigue `If: ¿Stock lo devuelve?1`. Es el camino de respaldo (el clasificador dijo agenda y el Asesor derivó); el camino principal a Stock es `Call 'Stock'2` (nota 23). Mapeo de los 4 inputs sin cambios.


## Sub-workflow invocado

- **Workflow invocado**: `Stock` (`p3z8kXAtFMURi26C`) — documentado en
  `nodos/7-Stock/Stock/` (10 notas) e `index/7-Stock/Stock.md`.
- **Tools que expone**: N/A a los efectos de este nodo — "Stock" es en sí
  mismo otro agente con `AI Agent` propio (modelo `gpt-5.6-terra`,
  `reasoningEffort: low`, mismo patrón que "Asesor dentista"); sus tools están
  en `nodos/7-Stock/Stock/05-call-consultar-stock.md` a
  `10-call-agregar-insumo.md`.
- **Input que espera**: `{ dentista_id: number, nombre: string, chatInput: string, conversationId: string, contextoTemporal: string, idioma: string }` — incluye la fecha y hora, sin `rol`.
- **Output que devuelve**: `{ output: string }`.
