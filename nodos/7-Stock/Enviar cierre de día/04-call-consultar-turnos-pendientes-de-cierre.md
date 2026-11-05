# Nodo 04: Call 'Consultar turnos pendientes de cierre'

- **ID en n8n**: `330d2fe2-7723-43ff-9eb6-7cd6ec01c7b3`
- **Workflow / archivo**: "Enviar cierre de día" (`1nqFcnLYryrgBMPw`).
- **Tipo**: `n8n-nodes-base.executeWorkflow` (v1.3).
- **Nombre visible**: Call 'Consultar turnos pendientes de cierre'
- **Grupo funcional**: Enviar cierre de día, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-10-22T03:21:42.295Z`.

- **Descripción**: Consulta los pendientes del dentista. La salida regular evalúa pendientes; la salida 1 de error avisa por Telegram y vuelve al loop.
- **Rol en el sistema**: Reutiliza la misma consulta que usa el agente Stock, así el cron y la conversación ven exactamente los mismos turnos pendientes.
- **Credenciales**: N/A.
- **Entradas**: `Loop Over Items` (main, salida 1 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "workflowId": {
    "__rl": true,
    "value": "JJPA73cGR1wTesUs",
    "mode": "list",
    "cachedResultUrl": "/workflow/JJPA73cGR1wTesUs",
    "cachedResultName": "Consultar turnos pendientes de cierre"
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "dentista_id": "={{Number($json.dentista_id) }}"
    },
    "matchingColumns": [
      "dentista_id"
    ],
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
      }
    ],
    "attemptToConvertTypes": false,
    "convertFieldsToString": true
  },
  "options": {}
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Consulta los pendientes del dentista. La salida regular evalúa pendientes; la salida 1 de error avisa por Telegram y vuelve al loop.
- **Salidas**: Resultado del sub-workflow; los inputs literales y el comportamiento con cero ítems se documentan en Sub-workflow invocado y Notas / gotchas.

- **Conexiones**:
  - Nodo(s) anterior(es): `Loop Over Items` (main, salida 1 → entrada 0)
  - Nodo(s) siguiente(s):
  - `¿Tiene pendientes?` (main, salida 0 → entrada 0).
  - `Avisar falla de consulta por telegram` (main, salida 1 → entrada 0).

- **Manejo de errores (configuración)**: `onError: "continueErrorOutput"`
- **Notas / gotchas**: No manda `conversationId` (el segundo input del sub-workflow queda vacío). El sub-workflow devuelve siempre un ítem, también con 0 filas: acá no hay riesgo de "sub-workflow sin respuesta". Sub-workflow: "Consultar turnos pendientes de cierre" (`JJPA73cGR1wTesUs`), ver `nodos/7-Stock/Consultar turnos pendientes de cierre/workflow.md`. Un error sí sale por la salida 1.

## Sub-workflow invocado

- **Workflow invocado**: Consultar turnos pendientes de cierre (`JJPA73cGR1wTesUs`).
- **Tools que expone**: N/A.
- **Input que espera**: el mapeo `workflowInputs.value` literal de arriba.
- **Output que devuelve**: el resultado del workflow invocado; la salida regular y la rama de error se detallan en Conexiones.

## Historial de cambios

- 2026-09-20 (`today's plan/control-de-stock.md`, paso 34): workflow creado.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T14:06:17.569Z).
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
