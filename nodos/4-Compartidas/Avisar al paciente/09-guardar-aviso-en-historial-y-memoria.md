# Nodo 09: Guardar aviso en historial y memoria

- **ID en n8n**: `d0bf7cba-0153-4bfa-9dc9-b30cd1bb6dd3`.
- **Workflow / archivo**: Avisar al paciente (`JZEfWBgoX5MWKhxJ`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.postgres`, v2.7.
- **Nombre visible**: Guardar aviso en historial y memoria.
- **Grupo funcional**: 4-Compartidas — envío y registro de avisos al paciente.
- **Estado**: Productivo (publicado; borrador idéntico).

- **Descripción**: Guarda el aviso enviado en mensajes_historial y en n8n_chat_histories dentro de una sentencia.

- **Rol en el sistema**: El Cerebro lee la memoria del chat: guardar allí como ai le permite entender la respuesta del paciente (decisión 4).

- **Credenciales**:
  - `Postgres account` (ID `BxgCJtUlvqAcshZQ`, tipo `postgres`).

- **Entradas**: Éxito de Mandar mensaje; conversation_id de Elegir conversación, teléfono y mensaje del trigger.

- **Parámetros técnicos** (versión publicada = borrador; datos de clínica sustituidos por marcadores):
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Elegir conversación').first().json.conversation_id, $('When Executed by Another Workflow').first().json.telefono, $('When Executed by Another Workflow').first().json.mensaje] }}"
  }
}
```

`query` completo:

```sql
with h as (
  insert into mensajes_historial (conversation_id, telefono, rol, contenido)
  values ($1, $2, 'assistant', $3)
  returning 1
)
insert into n8n_chat_histories (session_id, message)
select $1, jsonb_build_object(
  'type', 'ai', 'content', $3::text, 'tool_calls', '[]'::jsonb,
  'additional_kwargs', '{}'::jsonb, 'response_metadata', '{}'::jsonb,
  'invalid_tool_calls', '[]'::jsonb)
from h;
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
```text
={{ [$('Elegir conversación').first().json.conversation_id, $('When Executed by Another Workflow').first().json.telefono, $('When Executed by Another Workflow').first().json.mensaje] }}
```

- **Comportamiento**: Guarda el aviso enviado en mensajes_historial y en n8n_chat_histories dentro de una sentencia. La CTE enlaza ambas escrituras en una sentencia. Sin RETURNING final; alwaysOutputData mantiene la respuesta. En pruebas el fallo por timeout tardó 50,7 s; no se reenvía el aviso.

- **Salidas**: Resultado de escritura; salida normal hacia Respuesta enviado y error hacia Avisar falla de memoria por Telegram.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Mandar mensaje` | `main` / 0 | `Guardar aviso en historial y memoria` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Guardar aviso en historial y memoria` | `main` / 0 | `Respuesta enviado` / 0 |
  | `Guardar aviso en historial y memoria` | `main` / 1 | `Avisar falla de memoria por Telegram` / 0 |

- **Manejo de errores (configuración)**:
  - `onError: continueErrorOutput`.
  - `alwaysOutputData`: true.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - La CTE enlaza ambas escrituras en una sentencia. Sin RETURNING final; alwaysOutputData mantiene la respuesta. En pruebas el fallo por timeout tardó 50,7 s; no se reenvía el aviso.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:08:35.769Z`, versión `01c3fa92-7c58-48ef-8624-fe44f02d4e6d`. Publicado idéntico al borrador.

