# Nodo 12: Avisar falla de envío por Telegram

- **ID en n8n**: `b29ce131-21b8-4d7d-b187-b29e50df26df`.
- **Workflow / archivo**: Avisar al paciente (`JZEfWBgoX5MWKhxJ`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.telegram`, v1.2.
- **Nombre visible**: Avisar falla de envío por Telegram.
- **Grupo funcional**: 4-Compartidas — envío y registro de avisos al paciente.
- **Estado**: Productivo (publicado; borrador idéntico).

- **Descripción**: Avisa por Telegram que el envío falló y se debe avisar manualmente.

- **Rol en el sistema**: Hace visible la falla sin arriesgar un segundo cobro o mensaje.

- **Credenciales**:
  - `Aviso de errores` (ID `MPve2V985WcfShFv`, tipo `telegramApi`).

- **Entradas**: Error (output 1) de Mandar mensaje; teléfono y origen del trigger.

- **Parámetros técnicos** (versión publicada = borrador; datos de clínica sustituidos por marcadores):

```json
{
  "resource": "message",
  "operation": "sendMessage",
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "=Falló el envío de un aviso ({{ $('When Executed by Another Workflow').first().json.origen }}) al {{ $('When Executed by Another Workflow').first().json.telefono }}. No se reintenta: avisarle a mano.",
  "additionalFields": {}
}
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
```text
=Falló el envío de un aviso ({{ $('When Executed by Another Workflow').first().json.origen }}) al {{ $('When Executed by Another Workflow').first().json.telefono }}. No se reintenta: avisarle a mano.
```

- **Comportamiento**: Avisa por Telegram que el envío falló y se debe avisar manualmente. No reintenta el envío al paciente (decisión 5). Pie automático de n8n por defecto.

- **Salidas**: Resultado o error de Telegram hacia Respuesta falló envío.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Mandar mensaje` | `main` / 1 | `Avisar falla de envío por Telegram` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Avisar falla de envío por Telegram` | `main` / 0 | `Respuesta falló envío` / 0 |

- **Manejo de errores (configuración)**:
  - `onError: continueRegularOutput`.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - No reintenta el envío al paciente (decisión 5). Pie automático de n8n por defecto.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:08:35.769Z`, versión `01c3fa92-7c58-48ef-8624-fe44f02d4e6d`. Publicado idéntico al borrador.

