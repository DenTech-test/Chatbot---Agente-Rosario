# Nodo 07: Avisar sin conversación por Telegram

- **ID en n8n**: `0f5f3939-cc32-446f-bccc-25255372ae70`.
- **Workflow / archivo**: Avisar al paciente (`JZEfWBgoX5MWKhxJ`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.telegram`, v1.2.
- **Nombre visible**: Avisar sin conversación por Telegram.
- **Grupo funcional**: 4-Compartidas — envío y registro de avisos al paciente.
- **Estado**: Productivo (publicado; borrador idéntico).

- **Descripción**: Avisa por Telegram que no se pudo encontrar una conversación y se debe avisar a mano.

- **Rol en el sistema**: Hace visible que el paciente no recibió el aviso.

- **Credenciales**:
  - `Aviso de errores` (ID `MPve2V985WcfShFv`, tipo `telegramApi`).

- **Entradas**: Rama false de ¿Encontró contacto? o ¿Tiene conversación?; teléfono y origen se leen del trigger.

- **Parámetros técnicos** (versión publicada = borrador; datos de clínica sustituidos por marcadores):

```json
{
  "resource": "message",
  "operation": "sendMessage",
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "=No encontré la conversación de Chatwoot del {{ $('When Executed by Another Workflow').first().json.telefono }} para mandarle un aviso ({{ $('When Executed by Another Workflow').first().json.origen }}). No se mandó: avisarle a mano.",
  "additionalFields": {}
}
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
```text
=No encontré la conversación de Chatwoot del {{ $('When Executed by Another Workflow').first().json.telefono }} para mandarle un aviso ({{ $('When Executed by Another Workflow').first().json.origen }}). No se mandó: avisarle a mano.
```

- **Comportamiento**: Avisa por Telegram que no se pudo encontrar una conversación y se debe avisar a mano. `appendAttribution` no configurado: en las pruebas apareció el pie automático de n8n (observación b).

- **Salidas**: Resultado de Telegram o error hacia Respuesta sin conversación.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Encontró contacto?` | `main` / 1 | `Avisar sin conversación por Telegram` / 0 |
  | `¿Tiene conversación?` | `main` / 1 | `Avisar sin conversación por Telegram` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Avisar sin conversación por Telegram` | `main` / 0 | `Respuesta sin conversación` / 0 |

- **Manejo de errores (configuración)**:
  - `onError: continueRegularOutput`.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - `appendAttribution` no configurado: en las pruebas apareció el pie automático de n8n (observación b).

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:08:35.769Z`, versión `01c3fa92-7c58-48ef-8624-fe44f02d4e6d`. Publicado idéntico al borrador.

