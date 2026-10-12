# Nodo 23: Call 'Derivar a dentista'

- **ID en n8n**: `efb36803-4e46-4437-8a50-b0b95e78613f`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: `@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2.
- **Nombre visible**: Call 'Derivar a dentista'
- **Grupo funcional**: 2-Paciente — Cerebro del agente.
- **Estado**: Productivo.

- **Descripción**: Deriva pedidos que ninguna herramienta puede resolver y pasa cliente_id fijo desde Preparar entrada; el modelo escribe solo el motivo.

- **Rol en el sistema**: Decisión 3: pasar cliente_id permite elegir al dentista del paciente. El motivo debe resumir su pedido sin diagnosticar; la respuesta no promete resolución ni plazo porque el aviso se ejecuta aparte.

- **Credenciales**:
  - N/A.

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "description": "Marca la conversación y le avisa por WhatsApp a un dentista (el del paciente, o a todos si no tiene) cuando el pedido no lo puede resolver ninguna herramienta: pregunta clínica, pedido de excepción, reclamo, etc. Parámetro: motivo (una oración con lo que pidió el paciente).",
  "workflowId": {
    "__rl": true,
    "value": "z976901fyjbuhaBy",
    "mode": "list",
    "cachedResultUrl": "/workflow/z976901fyjbuhaBy",
    "cachedResultName": "Derivar a dentista"
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "account_id": "={{ $json.accountId }}",
      "motivo": "={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('motivo', ``, 'string') }}",
      "conversation_id": "={{ $json.conversationId }}",
      "cliente_id": "={{ $('Preparar entrada').item.json.clienteId }}"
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
        "id": "cliente_id",
        "displayName": "cliente_id",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "number",
        "removed": false
      }
    ],
    "attemptToConvertTypes": false,
    "convertFieldsToString": false
  }
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ $json.accountId }}
```
```text
={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('motivo', ``, 'string') }}
```
```text
={{ $json.conversationId }}
```
```text
={{ $('Preparar entrada').item.json.clienteId }}
```

- **Comportamiento**: Deriva pedidos que ninguna herramienta puede resolver y pasa cliente_id fijo desde Preparar entrada; el modelo escribe solo el motivo.

- **Salidas**: Resultado del sub-workflow invocado. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):
  - None.

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Call 'Derivar a dentista'` | `ai_tool` / 0 | `AI Agent` / 0 |
  | `Call 'Derivar a dentista'` | `ai_tool` / 0 | `AI Agent(reintento)` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - N/A.

- **Historial de cambios**:
  - 2026-08-10: nodo creado (paso 8ter), probado y verificado en producción.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-10T02:21:58.090Z);
    sin cambios de parámetros, se corrigió la conexión de salida (también
    va a `AI Agent(reintento)`, agregado después de esta nota) y se agregó
    el bloque "Sub-workflow invocado". Renumerada de 39 a 23 según el orden
    real del flujo.
  - 2026-10-12: tanda-renegociacion; Deriva pedidos que ninguna herramienta puede resolver y pasa cliente_id fijo desde Preparar entrada; el modelo escribe solo el motivo. Decisión 3: pasar cliente_id permite elegir al dentista del paciente. El motivo debe resumir su pedido sin diagnosticar; la respuesta no promete resolución ni plazo porque el aviso se ejecuta aparte. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:40.213Z`.

## Sub-workflow invocado

- **Workflow invocado**: `Derivar a dentista` (`z976901fyjbuhaBy`).
- **Tools que expone**: N/A: esta nota describe la llamada, no un nuevo agente.
- **Input que espera**: el esquema y el mapeo completos de `workflowInputs` figuran arriba, incluidos los `$fromAI` con todos sus argumentos.
- **Output que devuelve**: Resultado del sub-workflow invocado.
