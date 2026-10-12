# Nodo 06: Enviar aviso al dentista

- **ID en n8n**: `c6777f1a-1d58-4109-b4a8-9b89c448e517`
- **Workflow / archivo**: "Avisar derivación a dentista" (`pU7IB0AHZpsh0brO`).
- **Tipo**: `n8n-nodes-base.httpRequest`, v4.5.
- **Nombre visible**: Enviar aviso al dentista
- **Grupo funcional**: 4-Compartidas — Avisar derivación a dentista.
- **Estado**: Productivo.

- **Descripción**: Envía el mensaje a la conversación del dentista por Chatwoot. En éxito guarda el historial; en error informa por Telegram.

- **Rol en el sistema**: Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram.

- **Credenciales**:
  - `Header Auth - Agent Bot (Recepción Anterior)` (id `FYcxpI51skYx27JV`, tipo `httpHeaderAuth`).

- **Entradas**: Ítem de Armar avisos con `tipo: "whatsapp"`, `account_id`, `conversation_id`, `mensaje`, `telefono`, `dentista_nombre` y `motivo`, por la salida true de ¿Tiene conversación?.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "method": "POST",
  "url": "=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $json.account_id }}/conversations/{{ $json.conversation_id }}/messages",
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
  "contentType": "json",
  "options": {},
  "specifyBody": "keypair",
  "bodyParameters": {
    "parameters": [
      {
        "name": "content",
        "value": "={{ $json.mensaje }}"
      }
    ]
  }
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $json.account_id }}/conversations/{{ $json.conversation_id }}/messages
```
```text
={{ $json.mensaje }}
```

- **Comportamiento**: Envía el mensaje a la conversación del dentista por Chatwoot. En éxito guarda el historial; en error informa por Telegram.

- **Salidas**: Respuesta de Chatwoot. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Tiene conversación?` | `main` / 0 | `Enviar aviso al dentista` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Enviar aviso al dentista` | `main` / 0 | `Guardar aviso en el historial` / 0 |
  | `Enviar aviso al dentista` | `main` / 1 | `Avisar por telegram` / 0 |

- **Manejo de errores (configuración)**:
  - {"onError": "continueErrorOutput"}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - Workflow asíncrono con `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error); el llamador no espera su resultado. Sin turnos del paciente, el aviso puede llegar a todos los dentistas.

- **Historial de cambios**:

  - 2026-10-12: tanda-renegociacion; Envía el mensaje a la conversación del dentista por Chatwoot. En éxito guarda el historial; en error informa por Telegram. Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:29:04.325Z`.
