# Nodo 08: Mandar mensaje

- **ID en n8n**: `b581f976-7886-4e28-87f3-aa0b190f3ad0`.
- **Workflow / archivo**: Avisar al paciente (`JZEfWBgoX5MWKhxJ`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.httpRequest`, v4.5.
- **Nombre visible**: Mandar mensaje.
- **Grupo funcional**: 4-Compartidas — envío y registro de avisos al paciente.
- **Estado**: Productivo (publicado; borrador idéntico).

- **Descripción**: Envía por POST el contenido recibido al hilo elegido de Chatwoot.

- **Rol en el sistema**: Un solo nodo de envío permite adaptar luego el integrador a plantilla de Meta.

- **Credenciales**:
  - `Header Auth - Agent Bot (Recepción Anterior)` (ID `FYcxpI51skYx27JV`, tipo `httpHeaderAuth`).

- **Entradas**: `conversation_id` de ¿Tiene conversación?; mensaje del trigger.

- **Parámetros técnicos** (versión publicada = borrador; datos de clínica sustituidos por marcadores):

```json
{
  "method": "POST",
  "url": "=<CHATWOOT_HOST>/api/v1/accounts/1/conversations/{{ $json.conversation_id }}/messages",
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
  "specifyBody": "keypair",
  "bodyParameters": {
    "parameters": [
      {
        "name": "content",
        "value": "={{ $('When Executed by Another Workflow').first().json.mensaje }}"
      }
    ]
  },
  "options": {}
}
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
```text
=<CHATWOOT_HOST>/api/v1/accounts/1/conversations/{{ $json.conversation_id }}/messages
={{ $('When Executed by Another Workflow').first().json.mensaje }}
```

- **Comportamiento**: Envía por POST el contenido recibido al hilo elegido de Chatwoot. Sin reintento: evita duplicar un envío que pudo haberse entregado y cobrado (decisión 5). El body configurado solo lleva content.

- **Salidas**: Respuesta HTTP en output 0; error en output 1.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Tiene conversación?` | `main` / 0 | `Mandar mensaje` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Mandar mensaje` | `main` / 0 | `Guardar aviso en historial y memoria` / 0 |
  | `Mandar mensaje` | `main` / 1 | `Avisar falla de envío por Telegram` / 0 |

- **Manejo de errores (configuración)**:
  - `onError: continueErrorOutput`.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - Sin reintento: evita duplicar un envío que pudo haberse entregado y cobrado (decisión 5). El body configurado solo lleva content.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:08:35.769Z`, versión `01c3fa92-7c58-48ef-8624-fe44f02d4e6d`. Publicado idéntico al borrador.

