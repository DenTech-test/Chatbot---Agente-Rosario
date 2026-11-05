# Nodo 04: Call 'Sincronizar pantalla de stock'

- **ID en n8n**: `58df249c-8709-4ddb-852d-b2f52f21a298`
- **Workflow / archivo**: "Agregar insumo" (`8vA87uY3ucUcZoJ7`).
- **Tipo**: `n8n-nodes-base.executeWorkflow` (v1.3).
- **Nombre visible**: Call 'Sincronizar pantalla de stock'
- **Grupo funcional**: Agregar insumo, grupo `7-Stock`.
- **Estado**: Productivo; publicado = borrador.
- **`updatedAt` documentado**: `2026-11-01T01:39:15.830Z`.

- **Descripción**: Refresca la planilla del consultorio configurado. En Agregar insumo toma resultado.consultorio_id sin fallback a 1 y se ejecuta solo después de un alta ok.
- **Rol en el sistema**: Hace que el insumo nuevo aparezca en la planilla que ven los dentistas.
- **Credenciales**: N/A.
- **Entradas**: `¿Se agregó?` (main, salida 0 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "workflowId": {
    "__rl": true,
    "value": "Cycu3ROINJr965W0",
    "mode": "list",
    "cachedResultUrl": "/workflow/Cycu3ROINJr965W0",
    "cachedResultName": "Sincronizar pantalla de stock"
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "consultorio_id": "={{ $json.resultado.consultorio_id }}"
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
  "options": {}
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Refresca la planilla del consultorio configurado. En Agregar insumo toma resultado.consultorio_id sin fallback a 1 y se ejecuta solo después de un alta ok.
- **Salidas**: Resultado del sub-workflow; los inputs literales y el comportamiento con cero ítems se documentan en Sub-workflow invocado y Notas / gotchas.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Se agregó?` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Respuesta` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: `onError: "continueRegularOutput"`
- **Notas / gotchas**: Sin `alwaysOutputData`: si el sub-workflow devuelve cero ítems, no corre el siguiente nodo (incluido cualquier If); si esta rama debe responder al llamador, queda sin respuesta. `onError` cubre errores, no una salida vacía.

## Sub-workflow invocado

- **Workflow invocado**: Sincronizar pantalla de stock (`Cycu3ROINJr965W0`).
- **Tools que expone**: N/A.
- **Input que espera**: el mapeo `workflowInputs.value` literal de arriba.
- **Output que devuelve**: el resultado del workflow invocado; la salida regular y la rama de error se detallan en Conexiones.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
