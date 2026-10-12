# Nodo 05: Call 'Cancelar turno'

- **ID en n8n**: `68d34db4-9a9c-4058-a445-0a650954941a`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: `n8n-nodes-base.executeWorkflow`, v1.3.
- **Nombre visible**: Call 'Cancelar turno'
- **Grupo funcional**: 5-Renegociación — Vencer renegociaciones.
- **Estado**: Productivo.

- **Descripción**: Cancela el turno con origen sistema. La salida regular comprueba cancelado; la salida de error intenta restaurar pendiente.

- **Rol en el sistema**: Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40).

- **Credenciales**:
  - N/A.

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "workflowId": {
    "__rl": true,
    "value": "PG4C3sSwatVgIMjx",
    "mode": "list",
    "cachedResultUrl": "/workflow/PG4C3sSwatVgIMjx",
    "cachedResultName": "Cancelar turno"
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "turno_id": "={{ Number($('Renegociaciones a vencer').item.json.turno_id) }}",
      "cliente_id": "={{ Number($('Renegociaciones a vencer').item.json.cliente_id) }}",
      "origen": "sistema"
    },
    "matchingColumns": [],
    "schema": [
      {
        "id": "turno_id",
        "displayName": "turno_id",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "number",
        "removed": false
      },
      {
        "id": "cliente_id",
        "displayName": "cliente_id",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "number",
        "removed": false
      },
      {
        "id": "origen",
        "displayName": "origen",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
        "removed": false
      }
    ],
    "attemptToConvertTypes": false,
    "convertFieldsToString": true
  },
  "options": {}
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ Number($('Renegociaciones a vencer').item.json.turno_id) }}
```
```text
={{ Number($('Renegociaciones a vencer').item.json.cliente_id) }}
```

- **Comportamiento**: Cancela el turno con origen sistema. La salida regular comprueba cancelado; la salida de error intenta restaurar pendiente.

- **Salidas**: Resultado del sub-workflow invocado. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Se marcó?` | `main` / 0 | `Call 'Cancelar turno'` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Call 'Cancelar turno'` | `main` / 0 | `¿Se canceló?` / 0 |
  | `Call 'Cancelar turno'` | `main` / 1 | `Volver a pendiente` / 0 |

- **Manejo de errores (configuración)**:
  - {"onError": "continueErrorOutput"}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - Sin `alwaysOutputData`: si el sub-workflow devuelve 0 ítems, ¿Se canceló? no corre y no hay retorno al loop desde esta llamada. La contención de esta tanda no transforma 0 ítems de la llamada en un error.
  - La guarda no elimina la carrera con un reagendo ya en curso; el plan acepta ese riesgo (un candado en la base queda fuera de alcance).
  - T5c no pudo reproducir una falla dentro de Cancelar turno. Una entrada no numérica puede salir por la salida regular antes de invocar el sub-workflow; no se afirma que la recuperación haya quedado probada.

- **Historial de cambios**:
  - 2026-09-08 (`renegociacion-vencida.md`, Parte A): nodo creado, inputs sin castear (bug 1 latente).
  - 2026-09-08/09 (Dueño, `retest-renegociacion-pendientes.md` bug 1): inputs casteados con `Number(...)`, confirmado en n8n.
  - 2026-09-24: primera documentación (L7).
  - 2026-10-08: publicada la entrada `origen: sistema` en el valor y el esquema de la llamada.
  - 2026-10-12: tanda-renegociacion; Cancela el turno con origen sistema. La salida regular comprueba cancelado; la salida de error intenta restaurar pendiente. Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40). Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:38.564Z`.

## Sub-workflow invocado

- **Workflow invocado**: `Cancelar turno` (`PG4C3sSwatVgIMjx`).
- **Tools que expone**: N/A: esta nota describe la llamada, no un nuevo agente.
- **Input que espera**: el esquema y el mapeo completos de `workflowInputs` figuran arriba, incluidos los `$fromAI` con todos sus argumentos.
- **Output que devuelve**: Resultado del sub-workflow invocado.
