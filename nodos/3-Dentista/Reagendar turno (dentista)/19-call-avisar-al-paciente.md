# Nodo 19: Call 'Avisar al paciente'

- **ID en n8n**: `b3124e96-687f-4981-bfb9-17faca76a987`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: `n8n-nodes-base.executeWorkflow`, v1.3.
- **Nombre visible**: Call 'Avisar al paciente'
- **Grupo funcional**: 3-Dentista — Reagendar turno (dentista).
- **Estado**: Productivo.

- **Descripción**: Espera al sub-workflow compartido que busca la conversación, envía por Chatwoot y guarda el aviso enviado en historial y memoria.

- **Rol en el sistema**: Espera al sub-workflow compartido que busca la conversación, envía por Chatwoot y guarda el aviso enviado en historial y memoria.

- **Credenciales**: N/A.

- **Entradas**: `Mensaje por idioma` (main, output 0 → entrada 0)

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `593334e9-65c7-473a-abd6-5d3a9007091d`; `updatedAt: 2026-11-09T19:32:34.996Z`; leído el 2026-11-09. Publicado = borrador.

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

La entrada main ahora viene de Mensaje por idioma. El mapeo de telefono, mensaje y origen, la espera y la continuación al Responder final se conservan.

- **Salidas**: `{ enviado, motivo }` con `conversation_id` cuando corresponde, o ítem con `error` si falla el Call; continúa al Responder final.

- **Conexiones**:

- **Nodo(s) anterior(es)**: `Mensaje por idioma` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Responder éxito` (main, output 0 → entrada 0)

- **Manejo de errores (configuración)**:

  - `onError`: `"continueRegularOutput"`.
  - `retryOnFail`: no configurado.
  - `maxTries`: no configurado.
  - `waitBetweenTries`: no configurado.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.

- **Notas / gotchas**: Motivos del sub-workflow: `ok`, `sin_conversacion`, `fallo_envio`, `ok_sin_memoria`. Sin `alwaysOutputData`: si el sub-workflow devolviera 0 ítems, la cadena se corta y no responde. El sub-workflow publicado tiene respuestas explícitas para sus ramas.

- **Historial de cambios**:

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.


  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T22:53:39.593Z`.

- **Workflow invocado**: `JZEfWBgoX5MWKhxJ` ('Avisar al paciente').
- **Tools que expone**: N/A; ejecución directa, no tool de IA.
- **Input que espera**: `workflowInputs.value` y tipos de `workflowInputs.schema`, completos arriba.
- **Output que devuelve**: `{ enviado, motivo }` con `conversation_id` cuando corresponde, o ítem con `error` si falla el Call; continúa al Responder final.
