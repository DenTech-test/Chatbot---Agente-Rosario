# Nodo 14: Avisar falla de memoria por Telegram

- **ID en n8n**: `c51b9d54-94fd-4fb0-a77e-7d3d1014d0f6`.
- **Workflow / archivo**: Avisar al paciente (`JZEfWBgoX5MWKhxJ`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.telegram`, v1.2.
- **Nombre visible**: Avisar falla de memoria por Telegram.
- **Grupo funcional**: 4-Compartidas — envío y registro de avisos al paciente.
- **Estado**: Productivo (publicado; borrador idéntico).

- **Descripción**: Avisa que el mensaje salió, pero falló guardarlo en historial y memoria.

- **Rol en el sistema**: Dueño debe saber que el Cerebro puede no reconocer la respuesta del paciente.

- **Credenciales**:
  - `Aviso de errores` (ID `MPve2V985WcfShFv`, tipo `telegramApi`).

- **Entradas**: Error (output 1) de Guardar aviso en historial y memoria.

- **Parámetros técnicos** (versión publicada = borrador; datos de clínica sustituidos por marcadores):

```json
{
  "resource": "message",
  "operation": "sendMessage",
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "=El aviso ({{ $('When Executed by Another Workflow').first().json.origen }}) al {{ $('When Executed by Another Workflow').first().json.telefono }} salió, pero no se guardó en el historial ni en la memoria del chat: si el paciente contesta, el bot no lo va a ver.",
  "additionalFields": {}
}
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
```text
=El aviso ({{ $('When Executed by Another Workflow').first().json.origen }}) al {{ $('When Executed by Another Workflow').first().json.telefono }} salió, pero no se guardó en el historial ni en la memoria del chat: si el paciente contesta, el bot no lo va a ver.
```

- **Comportamiento**: Avisa que el mensaje salió, pero falló guardarlo en historial y memoria. El aviso ya fue enviado: no repetirlo. Pie automático de n8n por defecto.

- **Salidas**: Resultado o error de Telegram hacia Respuesta enviado sin memoria.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Guardar aviso en historial y memoria` | `main` / 1 | `Avisar falla de memoria por Telegram` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Avisar falla de memoria por Telegram` | `main` / 0 | `Respuesta enviado sin memoria` / 0 |

- **Manejo de errores (configuración)**:
  - `onError: continueRegularOutput`.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - El aviso ya fue enviado: no repetirlo. Pie automático de n8n por defecto.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:08:35.769Z`, versión `01c3fa92-7c58-48ef-8624-fe44f02d4e6d`. Publicado idéntico al borrador.

