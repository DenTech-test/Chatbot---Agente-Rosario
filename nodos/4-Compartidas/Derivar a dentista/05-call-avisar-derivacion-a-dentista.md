# Nodo 05: Call 'Avisar derivación a dentista'

- **ID en n8n**: `fd2e7315-fb0a-4e23-9bc9-c4346a7436f0`
- **Workflow / archivo**: "Derivar a dentista" (`z976901fyjbuhaBy`).
- **Tipo**: `n8n-nodes-base.executeWorkflow`, v1.3.
- **Nombre visible**: Call 'Avisar derivación a dentista'
- **Grupo funcional**: 4-Compartidas — Derivar a dentista.
- **Estado**: Productivo.

- **Descripción**: Inicia el workflow de aviso sin esperar su resultado y continúa a la respuesta fija, también ante un error al iniciar la llamada.

- **Rol en el sistema**: Decisión 3: el aviso corre aparte para que el paciente reciba una respuesta sin esperar su envío. Si falla la lectura de etiquetas, se evita sobrescribir las existentes; el aviso se solicita igualmente.

- **Credenciales**:
  - N/A.

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "source": "database",
  "mode": "once",
  "workflowId": {
    "__rl": true,
    "value": "pU7IB0AHZpsh0brO",
    "mode": "list",
    "cachedResultName": "Avisar derivación a dentista",
    "cachedResultUrl": "/workflow/pU7IB0AHZpsh0brO"
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "account_id": "={{ $('When Executed by Another Workflow').item.json.account_id }}",
      "conversation_id": "={{ $('When Executed by Another Workflow').item.json.conversation_id }}",
      "cliente_id": "={{ $('When Executed by Another Workflow').item.json.cliente_id }}",
      "motivo": "={{ $('When Executed by Another Workflow').item.json.motivo }}"
    },
    "matchingColumns": [],
    "schema": [
      {
        "id": "account_id",
        "displayName": "account_id",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "number",
        "removed": false
      },
      {
        "id": "conversation_id",
        "displayName": "conversation_id",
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
        "id": "motivo",
        "displayName": "motivo",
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

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ $('When Executed by Another Workflow').item.json.account_id }}
```
```text
={{ $('When Executed by Another Workflow').item.json.conversation_id }}
```
```text
={{ $('When Executed by Another Workflow').item.json.cliente_id }}
```
```text
={{ $('When Executed by Another Workflow').item.json.motivo }}
```

- **Comportamiento**: Inicia el workflow de aviso sin esperar su resultado y continúa a la respuesta fija, también ante un error al iniciar la llamada.

- **Salidas**: Continúa sin esperar la salida del sub-workflow; no confirma la entrega del aviso. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Traer etiquetas actuales` | `main` / 1 | `Call 'Avisar derivación a dentista'` / 0 |
  | `Guardar etiquetas` | `main` / 0 | `Call 'Avisar derivación a dentista'` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Call 'Avisar derivación a dentista'` | `main` / 0 | `Responder` / 0 |

- **Manejo de errores (configuración)**:
  - {"onError": "continueRegularOutput"}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - La respuesta fija se conserva aunque falle leer/guardar etiquetas o iniciar el aviso; `derivado: true` no demuestra que esos efectos se completaron.

- **Historial de cambios**:

  - 2026-10-12: tanda-renegociacion; Inicia el workflow de aviso sin esperar su resultado y continúa a la respuesta fija, también ante un error al iniciar la llamada. Decisión 3: el aviso corre aparte para que el paciente reciba una respuesta sin esperar su envío. Si falla la lectura de etiquetas, se evita sobrescribir las existentes; el aviso se solicita igualmente. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:39.120Z`.

## Sub-workflow invocado

- **Workflow invocado**: `Avisar derivación a dentista` (`pU7IB0AHZpsh0brO`).
- **Tools que expone**: N/A: esta nota describe la llamada, no un nuevo agente.
- **Input que espera**: el esquema y el mapeo completos de `workflowInputs` figuran arriba, incluidos los `$fromAI` con todos sus argumentos.
- **Output que devuelve**: Continúa sin esperar la salida del sub-workflow; no confirma la entrega del aviso.
