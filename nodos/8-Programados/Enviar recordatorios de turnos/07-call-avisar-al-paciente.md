# Nodo 07: Call 'Avisar al paciente'

- **ID en n8n**: `e4e8caf9-88a8-4db7-b5f8-1bae6413a3fa`.
- **Workflow / archivo**: Enviar recordatorios de turnos (`I8WHgH3sbXWp5EE8`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.executeWorkflow`, v1.2.
- **Nombre visible**: Call 'Avisar al paciente'.
- **Grupo funcional**: 8-Programados — selección, reserva y envío de recordatorios.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO a propósito hasta la salida.

- **Descripción**: Llama a Avisar al paciente y espera su resultado.

- **Rol en el sistema**: Reutiliza la cadena de envío y memoria sin copiarla en el cron (decisión 4).

- **Credenciales**:
  - N/A.

- **Entradas**: telefono y mensaje de Armar recordatorio; origen fijo recordatorio.

- **Parámetros técnicos** (borrador; no existe versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "source": "database",
  "workflowId": {
    "__rl": true,
    "mode": "id",
    "value": "JZEfWBgoX5MWKhxJ"
  },
  "mode": "once",
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "telefono": "={{ $json.telefono }}",
      "mensaje": "={{ $json.mensaje }}",
      "origen": "recordatorio"
    },
    "matchingColumns": [],
    "schema": [
      {
        "id": "telefono",
        "displayName": "telefono",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string"
      },
      {
        "id": "mensaje",
        "displayName": "mensaje",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string"
      },
      {
        "id": "origen",
        "displayName": "origen",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string"
      }
    ],
    "attemptToConvertTypes": false,
    "convertFieldsToString": true
  },
  "options": {
    "waitForSubWorkflow": true
  }
}
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
```text
={{ $json.telefono }}
={{ $json.mensaje }}
```

- **Comportamiento**: Llama a Avisar al paciente y espera su resultado. mode=once y waitForSubWorkflow=true. Sin alwaysOutputData configurado: si una llamada devolviera 0 ítems, Marcar resultado no corre ni vuelve al loop por este camino; el sub-workflow implementa respuestas explícitas. Sin retryOnFail.

- **Salidas**: `{ enviado, motivo, conversation_id }` del sub-workflow; si falla la llamada, el error continúa por la salida normal hacia Marcar resultado.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Armar recordatorio` | `main` / 0 | `Call 'Avisar al paciente'` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Call 'Avisar al paciente'` | `main` / 0 | `Marcar resultado` / 0 |

- **Manejo de errores (configuración)**:
  - `onError: continueRegularOutput`.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - mode=once y waitForSubWorkflow=true. Sin alwaysOutputData configurado: si una llamada devolviera 0 ítems, Marcar resultado no corre ni vuelve al loop por este camino; el sub-workflow implementa respuestas explícitas. Sin retryOnFail.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:09:43.952Z`, versión `2209ba75-643b-4b1e-99f9-75d1b96c6035`. Solo borrador; no publicar hasta la salida.

## Sub-workflow invocado

- **Workflow invocado**: Avisar al paciente (`JZEfWBgoX5MWKhxJ`).
- **Tools que expone**: N/A: cadena de envío, sin agente ni tools.
- **Input que espera**: `{ telefono: string, mensaje: string, origen: string }`.
- **Output que devuelve**: `{ enviado: boolean, motivo: 'ok' | 'ok_sin_memoria' | 'sin_conversacion' | 'fallo_envio', conversation_id: string }`.

