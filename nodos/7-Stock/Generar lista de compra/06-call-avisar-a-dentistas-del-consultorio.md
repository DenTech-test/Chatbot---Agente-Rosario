# Nodo 06: Call 'Avisar a dentistas del consultorio'

- **ID en n8n**: `c5b146c2-c416-4f08-874c-be19cdb90ab5`
- **Workflow / archivo**: "Generar lista de compra" (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.executeWorkflow` (v1.3).
- **Nombre visible**: Call 'Avisar a dentistas del consultorio'
- **Grupo funcional**: Generar lista de compra, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-10-28T16:32:54.652Z`.

- **Descripción**: Envía la lista y espera el resultado. La cantidad enviados se evalúa antes de marcar la lista como entregada.
- **Rol en el sistema**: Reparte la lista entre todos los dentistas del consultorio y devuelve cuántos la recibieron, que es lo que decide si se marca como enviada.
- **Credenciales**: N/A.
- **Entradas**: `Armar mensaje de lista` (main, salida 0 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "source": "database",
  "workflowId": {
    "__rl": true,
    "value": "otYrSWpO3WHdnBSQ",
    "mode": "id"
  },
  "mode": "each",
  "options": {
    "waitForSubWorkflow": true
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "consultorio_id": "={{ $json.consultorio_id }}",
      "texto": "={{ $json.texto }}",
      "excepto_dentista_id": 0
    },
    "matchingColumns": [],
    "schema": [
      {
        "id": "consultorio_id",
        "displayName": "consultorio_id",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "number",
        "removed": false
      },
      {
        "id": "texto",
        "displayName": "texto",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
        "removed": false
      },
      {
        "id": "excepto_dentista_id",
        "displayName": "excepto_dentista_id",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "number",
        "removed": false
      }
    ],
    "attemptToConvertTypes": false,
    "convertFieldsToString": false
  }
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Envía la lista y espera el resultado. La cantidad enviados se evalúa antes de marcar la lista como entregada.
- **Salidas**: Resultado del sub-workflow; los inputs literales y el comportamiento con cero ítems se documentan en Sub-workflow invocado y Notas / gotchas.

- **Conexiones**:
  - Nodo(s) anterior(es): `Armar mensaje de lista` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `¿Le llegó la lista a alguien?` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: `onError: "continueRegularOutput"`
- **Notas / gotchas**: Sin `alwaysOutputData`: si el sub-workflow devuelve cero ítems, no corre el siguiente nodo (incluido cualquier If); si esta rama debe responder al llamador, queda sin respuesta. `onError` cubre errores, no una salida vacía.

## Sub-workflow invocado

- **Workflow invocado**: Call 'Avisar a dentistas del consultorio' (`otYrSWpO3WHdnBSQ`).
- **Tools que expone**: N/A.
- **Input que espera**: el mapeo `workflowInputs.value` literal de arriba.
- **Output que devuelve**: el resultado del workflow invocado; la salida regular y la rama de error se detallan en Conexiones.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T22:10:59.865Z`.
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
