# Nodo 04: Call 'Registrar cierre de día'

- **ID en n8n**: `76214d72-249b-4057-b5ad-9c4f832439d9`
- **Workflow / archivo**: "Barrido de turnos sin confirmar" (`E4G8z2LvH7jl2XnI`).
- **Tipo**: `n8n-nodes-base.executeWorkflow` (v1.3).
- **Nombre visible**: Call 'Registrar cierre de día'
- **Grupo funcional**: Barrido de turnos sin confirmar, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:38:43.175Z`.

- **Descripción**: Aplica el cierre automático con confirmado false y listas vacías. Captura los errores por la salida regular para marcarlos y seguir con el siguiente dentista.
- **Rol en el sistema**: Reutiliza el mismo cierre que usa el agente Stock, marcado como sin confirmar, para que el stock se descuente aunque el dentista no conteste.
- **Credenciales**: N/A.
- **Entradas**: `Loop Over Items` (main, salida 1 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "workflowId": {
    "__rl": true,
    "value": "fsXcGxrDrZO6IbQS",
    "mode": "list",
    "cachedResultUrl": "/workflow/fsXcGxrDrZO6IbQS",
    "cachedResultName": "Registrar cierre de día"
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "confirmado": false,
      "dentista_id": "={{ $json.dentista_id }}",
      "ausentes": "={{ [] }}",
      "ajustes": "={{ [] }}",
      "turno_ids": "={{ [] }}"
    },
    "matchingColumns": [],
    "schema": [
      {
        "id": "dentista_id",
        "displayName": "dentista_id",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "number",
        "removed": false
      },
      {
        "id": "ausentes",
        "displayName": "ausentes",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "array",
        "removed": false
      },
      {
        "id": "ajustes",
        "displayName": "ajustes",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "array",
        "removed": false
      },
      {
        "id": "confirmado",
        "displayName": "confirmado",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "boolean",
        "removed": false
      },
      {
        "id": "turno_ids",
        "displayName": "turno_ids",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "array",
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
- **Comportamiento**: Aplica el cierre automático con confirmado false y listas vacías. Captura los errores por la salida regular para marcarlos y seguir con el siguiente dentista.
- **Salidas**: Resultado del sub-workflow; los inputs literales y el comportamiento con cero ítems se documentan en Sub-workflow invocado y Notas / gotchas.

- **Conexiones**:
  - Nodo(s) anterior(es): `Loop Over Items` (main, salida 1 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Marcar resultado del dentista` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: `onError: "continueRegularOutput"`
- **Notas / gotchas**: Sin `alwaysOutputData`: si el sub-workflow devuelve cero ítems, no corre el siguiente nodo (incluido cualquier If); si esta rama debe responder al llamador, queda sin respuesta. `onError` cubre errores, no una salida vacía.

## Sub-workflow invocado

- **Workflow invocado**: Registrar cierre de día (`fsXcGxrDrZO6IbQS`).
- **Tools que expone**: N/A.
- **Input que espera**: el mapeo `workflowInputs.value` literal de arriba.
- **Output que devuelve**: el resultado del workflow invocado; la salida regular y la rama de error se detallan en Conexiones.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
