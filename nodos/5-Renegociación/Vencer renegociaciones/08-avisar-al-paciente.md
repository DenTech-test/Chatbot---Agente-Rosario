# Nodo 08: Avisar al paciente

- **ID en n8n**: `b8f89c52-70f9-4b4c-88e5-883d4fd6e8d0`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: `n8n-nodes-base.httpRequest`, v4.5.
- **Nombre visible**: Avisar al paciente
- **Grupo funcional**: 5-Renegociación — Vencer renegociaciones.
- **Estado**: Productivo.

- **Descripción**: Envía el cierre por Chatwoot. Si falla va a Telegram; solo el envío exitoso se registra en el historial.

- **Rol en el sistema**: Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40).

- **Credenciales**:
  - `Header Auth - Agent Bot (Recepción Anterior)` (id `FYcxpI51skYx27JV`, tipo `httpHeaderAuth`).

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "method": "POST",
  "url": "=https://<CHATWOOT_HOST>/api/v1/accounts/1/conversations/{{ $('Renegociaciones a vencer').item.json.conversation_id }}/messages",
  "authentication": "genericCredentialType",
  "genericAuthType": "httpHeaderAuth",
  "sendHeaders": true,
  "headerParameters": {
    "parameters": [
      {
        "name": "Content-Type",
        "value": "application/json"
      }
    ]
  },
  "sendBody": true,
  "bodyParameters": {
    "parameters": [
      {
        "name": "content",
        "value": "={{ $('Preparar mensaje de cierre').item.json.mensajeCierre }}"
      }
    ]
  },
  "options": {}
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
=https://<CHATWOOT_HOST>/api/v1/accounts/1/conversations/{{ $('Renegociaciones a vencer').item.json.conversation_id }}/messages
```
```text
={{ $('Preparar mensaje de cierre').item.json.mensajeCierre }}
```

- **Comportamiento**: Envía el cierre por Chatwoot. Si falla va a Telegram; solo el envío exitoso se registra en el historial.

- **Salidas**: Respuesta de Chatwoot. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Preparar mensaje de cierre` | `main` / 0 | `Avisar al paciente` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Avisar al paciente` | `main` / 0 | `Guardar aviso en el historial` / 0 |
  | `Avisar al paciente` | `main` / 1 | `Avisar falla de aviso por telegram` / 0 |

- **Manejo de errores (configuración)**:
  - {"onError": "continueErrorOutput"}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - La guarda no elimina la carrera con un reagendo ya en curso; el plan acepta ese riesgo (un candado en la base queda fuera de alcance).

- **Historial de cambios**:
  - 2026-09-08 (`renegociacion-vencida.md`, Parte A): nodo creado.
  - 2026-09-24: primera documentación (L7).
  - 2026-10-12: tanda-renegociacion; Envía el cierre por Chatwoot. Si falla va a Telegram; solo el envío exitoso se registra en el historial. Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40). Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:38.564Z`.
