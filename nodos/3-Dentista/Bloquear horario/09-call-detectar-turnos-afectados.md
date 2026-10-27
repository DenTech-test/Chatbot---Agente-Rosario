# Nodo 09: Call 'Detectar turnos afectados'

- **ID en n8n**: `08b33556-b68d-4a36-be61-253dc49c531f`
- **Workflow / archivo**: "Bloquear horario" (`pysarHA4RAN2DVit`).
- **Tipo**: `n8n-nodes-base.executeWorkflow`, v1.3.
- **Nombre visible**: Call 'Detectar turnos afectados'
- **Grupo funcional**: 3-Dentista — Bloquear horario.
- **Estado**: Productivo; versión publicada idéntica al borrador.

- **Descripción**: Ejecuta la detección una vez por tramo y conserva los errores en la salida regular para resumirlos.

- **Rol en el sistema**: Ejecuta la detección una vez por tramo y conserva los errores en la salida regular para resumirlos.

- **Credenciales**: N/A.

- **Entradas**: `Guardar google_event_id en bloqueo` (`main`, salida 0 → entrada 0). Los campos usados se detallan en los parámetros literales.

- **Parámetros técnicos**:

```json
{
  "workflowId": {
    "__rl": true,
    "value": "QQNHlE4sFH5Lt74l",
    "mode": "list",
    "cachedResultName": "Detectar turnos afectados"
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "dentista_id": "={{ $('Insertar bloqueo').item.json.dentista_id.toNumber() }}",
      "fecha": "={{ $('Insertar bloqueo').item.json.fecha }}",
      "hora_inicio": "={{ $('Insertar bloqueo').item.json.hora_inicio }}",
      "hora_fin": "={{ $('Insertar bloqueo').item.json.hora_fin }}",
      "motivo": "={{ $('Insertar bloqueo').item.json.motivo }}",
      "account_id": 1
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
        "id": "fecha",
        "displayName": "fecha",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
        "removed": false
      },
      {
        "id": "hora_inicio",
        "displayName": "hora_inicio",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
        "removed": false
      },
      {
        "id": "hora_fin",
        "displayName": "hora_fin",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
        "removed": false
      },
      {
        "id": "motivo",
        "displayName": "motivo",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
        "removed": false
      },
      {
        "id": "account_id",
        "displayName": "account_id",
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
  "mode": "each",
  "options": {}
}
```



- **Expresiones clave**: completas en los parámetros anteriores; se conservan las referencias por nombre de nodo.

- **Comportamiento**: Ejecuta la detección una vez por tramo y conserva los errores en la salida regular para resumirlos.

- **Salidas**: Resultados del sub-workflow, ítems de error o `{}` si no hay resultados; sigue a `Resumir detección`.

- **Conexiones**:

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Guardar google_event_id en bloqueo` | `main` / 0 | `Call 'Detectar turnos afectados'` / 0 |
| `Call 'Detectar turnos afectados'` | `main` / 0 | `Resumir detección` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: `"continueRegularOutput"`.
  - `retryOnFail`: no configurado.
  - `maxTries`: no configurado.
  - `waitBetweenTries`: no configurado.
  - `alwaysOutputData`: `true`.
  - `executeOnce`: no configurado.

- **Notas / gotchas**: `alwaysOutputData: true` evita el corte con 0 ítems; no demuestra que el aviso haya salido. `mode: each` procesa cada tramo.

- **Historial de cambios**:

- 2026-08-11: nodo creado (paso 2 de `today's plan/renegociacion-turnos.md`),
    `n8n_validate_workflow`: 0 errores. Probado en producción el mismo día
    (ejecución `3409`) — nodo final del workflow en ese momento.
  - 2026-09-2x (`plan maestro de mejora/cobertura-parcial-bloqueo.md`, paso
    2e): conectado a `Responder resultado del bloqueo` (nodo nuevo), dejó de
    ser el nodo final.
  - 2026-09-24 (L5): nota revisada, renumerada de 01 (Renegociación) a 09;
    documentado explícitamente el parámetro `mode: each`, que la nota
    anterior no mencionaba (solo inferido en la descripción). Verificado
    contra n8n (updatedAt 2026-09-11T23:19:35.699Z).
  - 2026-10-06 (tanda 1): `alwaysOutputData: true` evita quedar sin respuesta cuando no hay turnos afectados; `mode: each` y conexiones sin cambios. Verificado contra la versión publicada
    `018529e4-f98d-4f68-9375-34c1a67deeeb` (updatedAt 2026-10-06T22:18:21.984Z).
  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-26T23:29:28.909Z`.

- **Workflow invocado**: `QQNHlE4sFH5Lt74l` ('Detectar turnos afectados').
- **Tools que expone**: N/A; ejecución directa, no tool de IA.
- **Input que espera**: `workflowInputs.value` y tipos de `workflowInputs.schema`, completos arriba.
- **Output que devuelve**: Resultados del sub-workflow, ítems de error o `{}` si no hay resultados; sigue a `Resumir detección`.
