# Nodo 20: Call 'Avisar cambio al dentista'

- **ID en n8n**: `4419f978-19fb-46dd-9ac9-950040666660`
- **Workflow / archivo**: "Agendar turno" (`mzjO31ZGj9opz0d4`).
- **Tipo**: `n8n-nodes-base.executeWorkflow`, v1.3.
- **Nombre visible**: Call 'Avisar cambio al dentista'
- **Grupo funcional**: 2-Paciente — Agendar turno.
- **Estado**: Productivo; versión publicada idéntica al borrador.

- **Descripción**: Solicita el aviso al dentista por el turno agendado por el paciente, sin esperar a que termine el sub-workflow.

- **Rol en el sistema**: Solicita el aviso al dentista por el turno agendado por el paciente, sin esperar a que termine el sub-workflow.

- **Credenciales**: N/A.

- **Entradas**: `¿Sync exitosa?` (`main`, salida 0 → entrada 0). Los campos usados se detallan en los parámetros literales.

- **Parámetros técnicos**:

```json
{
  "source": "database",
  "workflowId": {
    "__rl": true,
    "mode": "id",
    "value": "30sSU3xC2lEeiRWb"
  },
  "mode": "once",
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "turno_id": "={{ $('Preparar id para sync').item.json.id }}",
      "accion": "agendo",
      "fecha_anterior": "",
      "hora_anterior": "",
      "es_renegociacion": "false",
      "origen": "paciente"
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
        "id": "accion",
        "displayName": "accion",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
        "removed": false
      },
      {
        "id": "fecha_anterior",
        "displayName": "fecha_anterior",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
        "removed": false
      },
      {
        "id": "hora_anterior",
        "displayName": "hora_anterior",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
        "removed": false
      },
      {
        "id": "es_renegociacion",
        "displayName": "es_renegociacion",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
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
  "options": {
    "waitForSubWorkflow": false
  }
}
```



- **Expresiones clave**: completas en los parámetros anteriores; se conservan las referencias por nombre de nodo.

- **Comportamiento**: Solicita el aviso al dentista por el turno agendado por el paciente, sin esperar a que termine el sub-workflow.

- **Salidas**: Salida regular al Responder éxito, sin esperar el resultado de entrega.

- **Conexiones**:

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `¿Sync exitosa?` | `main` / 0 | `Call 'Avisar cambio al dentista'` / 0 |
| `Call 'Avisar cambio al dentista'` | `main` / 0 | `Responder éxito` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: `"continueRegularOutput"`.
  - `retryOnFail`: no configurado.
  - `maxTries`: no configurado.
  - `waitBetweenTries`: no configurado.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.

- **Notas / gotchas**: `turno_id` sale de Preparar id para sync, sirve tanto al insertar como al reactivar. `es_renegociacion` se pasa como string `false`. No tiene alwaysOutputData; con 0 ítems se cortaría antes del Responder.

- **Historial de cambios**:


  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T23:57:13.094Z`.

- **Workflow invocado**: `30sSU3xC2lEeiRWb` ('Avisar cambio al dentista').
- **Tools que expone**: N/A; ejecución directa, no tool de IA.
- **Input que espera**: `workflowInputs.value` y tipos de `workflowInputs.schema`, completos arriba.
- **Output que devuelve**: Salida regular al Responder éxito, sin esperar el resultado de entrega.
