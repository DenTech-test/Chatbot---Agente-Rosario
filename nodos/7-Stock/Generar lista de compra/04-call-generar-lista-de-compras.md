# Nodo 04: Call 'Generar lista de compras'

- **ID en n8n**: `15b391ad-5e10-4a82-a10f-4a6b7948451e`
- **Workflow / archivo**: "Generar lista de compra" (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.executeWorkflow` (v1.3).
- **Nombre visible**: Call 'Generar lista de compras'
- **Grupo funcional**: Generar lista de compra, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-10-28T16:32:54.652Z`.

- **Descripción**: Genera las listas por consultorio. La salida 1 de error avisa por Telegram; la salida regular arma el mensaje con el resultado del generador.
- **Rol en el sistema**: Reutiliza el generador de listas, y separa la falla del generador de la falla del envío.
- **Credenciales**: N/A.
- **Entradas**: `Consultorios que compran mañana` (main, salida 0 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "workflowId": {
    "__rl": true,
    "value": "01UuCF3kex78L22W",
    "mode": "list",
    "cachedResultUrl": "/workflow/01UuCF3kex78L22W",
    "cachedResultName": "Generar lista de compras"
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "consultorio_id": "={{ $json.consultorio_id }}"
    },
    "matchingColumns": [
      "consultorio_id"
    ],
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
      }
    ],
    "attemptToConvertTypes": false,
    "convertFieldsToString": true
  },
  "options": {
    "waitForSubWorkflow": true
  },
  "mode": "each"
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Genera las listas por consultorio. La salida 1 de error avisa por Telegram; la salida regular arma el mensaje con el resultado del generador.
- **Salidas**: Resultado del sub-workflow; los inputs literales y el comportamiento con cero ítems se documentan en Sub-workflow invocado y Notas / gotchas.

- **Conexiones**:
  - Nodo(s) anterior(es): `Consultorios que compran mañana` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Armar mensaje de lista` (main, salida 0 → entrada 0).
  - `Avisar falla de lista por telegram` (main, salida 1 → entrada 0).

- **Manejo de errores (configuración)**: `onError: "continueErrorOutput"`
- **Notas / gotchas**: Sin `alwaysOutputData`: si el sub-workflow devuelve cero ítems, no corre el siguiente nodo (incluido cualquier If); si esta rama debe responder al llamador, queda sin respuesta. `onError` cubre errores, no una salida vacía.

## Sub-workflow invocado

- **Workflow invocado**: Generar lista de compras (`01UuCF3kex78L22W`).
- **Tools que expone**: N/A.
- **Input que espera**: el mapeo `workflowInputs.value` literal de arriba.
- **Output que devuelve**: el resultado del workflow invocado; la salida regular y la rama de error se detallan en Conexiones.

## Historial de cambios

- 2026-10-28: `Archivo/Stock/planes/2026-11-10-lista-marca-tarde.md` (🟠 6 / 🟡 16 de la auditoría del 26/10): Separa la falla del generador por salida 1 hacia Telegram con continueErrorOutput.

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T22:10:59.865Z`.
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
