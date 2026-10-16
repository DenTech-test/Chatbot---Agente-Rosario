# Nodo 06: ¿Tiene conversación?

- **ID en n8n**: `fc2c3afb-a8a4-4f5f-9f6d-f98b09dc788c`.
- **Workflow / archivo**: Avisar al paciente (`JZEfWBgoX5MWKhxJ`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.if`, v2.2.
- **Nombre visible**: ¿Tiene conversación?.
- **Grupo funcional**: 4-Compartidas — envío y registro de avisos al paciente.
- **Estado**: Productivo (publicado; borrador idéntico).

- **Descripción**: Comprueba que exista conversation_id.

- **Rol en el sistema**: Separa el envío del aviso manual por falta de hilo.

- **Credenciales**:
  - N/A.

- **Entradas**: `conversation_id` de Elegir conversación.

- **Parámetros técnicos** (versión publicada = borrador; datos de clínica sustituidos por marcadores):

```json
{
  "conditions": {
    "options": {
      "caseSensitive": true,
      "leftValue": "",
      "typeValidation": "strict",
      "version": 2
    },
    "conditions": [
      {
        "leftValue": "={{ !!$json.conversation_id }}",
        "rightValue": true,
        "operator": {
          "type": "boolean",
          "operation": "true",
          "singleValue": true
        }
      }
    ],
    "combinator": "and"
  },
  "options": {}
}
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
```text
={{ !!$json.conversation_id }}
```

- **Comportamiento**: Comprueba que exista conversation_id. No abre una conversación nueva.

- **Salidas**: Ítem original; true (0) manda el mensaje y false (1) avisa por Telegram.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Elegir conversación` | `main` / 0 | `¿Tiene conversación?` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Tiene conversación?` | `main` / 0 | `Mandar mensaje` / 0 |
  | `¿Tiene conversación?` | `main` / 1 | `Avisar sin conversación por Telegram` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto, un fallo detiene el workflow.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - No abre una conversación nueva.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:08:35.769Z`, versión `01c3fa92-7c58-48ef-8624-fe44f02d4e6d`. Publicado idéntico al borrador.

