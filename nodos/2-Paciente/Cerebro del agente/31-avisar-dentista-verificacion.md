# Nodo 31: Avisar dentista (verificación)

- **ID en n8n**: `c41f34b2-ca57-4803-a1bb-72373db7016c`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: `n8n-nodes-base.executeWorkflow`, v1.3.
- **Nombre visible**: Avisar dentista (verificación)
- **Grupo funcional**: 2-Paciente — Cerebro del agente.
- **Estado**: Pendiente de implementar (grounding desconectado).

- **Descripción**: Pasa también cliente_id a Derivar a dentista en la cadena de grounding. Esa cadena permanece desconectada; no corre en el recorrido actual.

- **Rol en el sistema**: Decisión 3: pasar cliente_id permite elegir al dentista del paciente. El motivo debe resumir su pedido sin diagnosticar; la respuesta no promete resolución ni plazo porque el aviso se ejecuta aparte.

- **Credenciales**:
  - N/A.

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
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
      "account_id": "={{ $('Edit Fields').item.json.accountId }}",
      "conversation_id": "={{ $('Edit Fields').item.json.conversationId }}",
      "motivo": "={{ 'Respuesta del agente sin respaldo de herramienta (verificado por código, tras reintento): ' + ($json.motivoInterno || 'motivo noespecificado') }}",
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
    "convertFieldsToString": true
  },
  "options": {}
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ $('Edit Fields').item.json.accountId }}
```
```text
={{ $('Edit Fields').item.json.conversationId }}
```
```text
={{ 'Respuesta del agente sin respaldo de herramienta (verificado por código, tras reintento): ' + ($json.motivoInterno || 'motivo noespecificado') }}
```
```text
={{ $('Preparar entrada').item.json.clienteId }}
```

- **Comportamiento**: Pasa también cliente_id a Derivar a dentista en la cadena de grounding. Esa cadena permanece desconectada; no corre en el recorrido actual.

- **Salidas**: Resultado del sub-workflow invocado. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Armar mensaje de fallback` | `main` / 0 | `Avisar dentista (verificación)` / 0 |

  - Nodo(s) siguiente(s):
  - None.

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - Estado: Pendiente de implementar en el recorrido activo; grounding desconectado. La configuración actualiza el contrato para no divergir de la tool productiva.

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
  - 2026-09-24 (L5b, corrección post-auditoría): corregido el Estado
    ("Pendiente de implementar", no "Productivo") — la cadena de grounding
    sigue desconectada, ver `25-verificar-grounding.md`.
  - 2026-10-12: tanda-renegociacion; Pasa también cliente_id a Derivar a dentista en la cadena de grounding. Esa cadena permanece desconectada; no corre en el recorrido actual. Decisión 3: pasar cliente_id permite elegir al dentista del paciente. El motivo debe resumir su pedido sin diagnosticar; la respuesta no promete resolución ni plazo porque el aviso se ejecuta aparte. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:40.213Z`.

## Sub-workflow invocado

- **Workflow invocado**: `Derivar a dentista` (`z976901fyjbuhaBy`).
- **Tools que expone**: N/A: esta nota describe la llamada, no un nuevo agente.
- **Input que espera**: el esquema y el mapeo completos de `workflowInputs` figuran arriba, incluidos los `$fromAI` con todos sus argumentos.
- **Output que devuelve**: Resultado del sub-workflow invocado.
