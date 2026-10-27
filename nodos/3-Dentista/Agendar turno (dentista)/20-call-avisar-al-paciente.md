# Nodo 20: Call 'Avisar al paciente'

- **ID en n8n**: `658dabed-7795-4570-9bb6-51eeed5c8c82`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: `n8n-nodes-base.executeWorkflow`, v1.3.
- **Nombre visible**: Call 'Avisar al paciente'
- **Grupo funcional**: 3-Dentista — Agendar turno (dentista).
- **Estado**: Productivo; versión publicada idéntica al borrador.

- **Descripción**: Espera al sub-workflow compartido que busca la conversación, envía por Chatwoot y guarda el aviso enviado en historial y memoria.

- **Rol en el sistema**: Espera al sub-workflow compartido que busca la conversación, envía por Chatwoot y guarda el aviso enviado en historial y memoria.

- **Credenciales**: N/A.

- **Entradas**: `Preparar mensaje de agendado` (`main`, salida 0 → entrada 0). Los campos usados se detallan en los parámetros literales.

- **Parámetros técnicos**:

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
      "origen": "={{ $json.origen }}"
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
        "type": "string",
        "removed": false
      },
      {
        "id": "mensaje",
        "displayName": "mensaje",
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
    "waitForSubWorkflow": true
  }
}
```



- **Expresiones clave**: completas en los parámetros anteriores; se conservan las referencias por nombre de nodo.

- **Comportamiento**: Espera al sub-workflow compartido que busca la conversación, envía por Chatwoot y guarda el aviso enviado en historial y memoria.

- **Salidas**: `{ enviado, motivo }` con `conversation_id` cuando corresponde, o ítem con `error` si falla el Call; continúa al Responder final.

- **Conexiones**:

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Preparar mensaje de agendado` | `main` / 0 | `Call 'Avisar al paciente'` / 0 |
| `Call 'Avisar al paciente'` | `main` / 0 | `Responder éxito` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: `"continueRegularOutput"`.
  - `retryOnFail`: no configurado.
  - `maxTries`: no configurado.
  - `waitBetweenTries`: no configurado.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.

- **Notas / gotchas**: Motivos del sub-workflow: `ok`, `sin_conversacion`, `fallo_envio`, `ok_sin_memoria`. Sin `alwaysOutputData`: si el sub-workflow devolviera 0 ítems, la cadena se corta y no responde. El sub-workflow publicado tiene respuestas explícitas para sus ramas.

- **Historial de cambios**:


  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-26T23:27:52.226Z`.

- **Workflow invocado**: `JZEfWBgoX5MWKhxJ` ('Avisar al paciente').
- **Tools que expone**: N/A; ejecución directa, no tool de IA.
- **Input que espera**: `workflowInputs.value` y tipos de `workflowInputs.schema`, completos arriba.
- **Output que devuelve**: `{ enviado, motivo }` con `conversation_id` cuando corresponde, o ítem con `error` si falla el Call; continúa al Responder final.
