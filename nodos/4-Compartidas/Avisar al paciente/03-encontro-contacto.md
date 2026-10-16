# Nodo 03: ¿Encontró contacto?

- **ID en n8n**: `bb103714-3236-4153-b5e3-4c9ab64149ce`.
- **Workflow / archivo**: Avisar al paciente (`JZEfWBgoX5MWKhxJ`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.if`, v2.2.
- **Nombre visible**: ¿Encontró contacto?.
- **Grupo funcional**: 4-Compartidas — envío y registro de avisos al paciente.
- **Estado**: Productivo (publicado; borrador idéntico).

- **Descripción**: Evalúa si payload contiene al menos un contacto.

- **Rol en el sistema**: Evita intentar consultar conversaciones sin contacto.

- **Credenciales**:
  - N/A.

- **Entradas**: `payload` de Buscar contacto en Chatwoot, o error.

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
        "leftValue": "={{ ($json.payload || []).length > 0 }}",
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
={{ ($json.payload || []).length > 0 }}
```

- **Comportamiento**: Evalúa si payload contiene al menos un contacto. Un error de búsqueda sin payload se trata como ausencia de conversación.

- **Salidas**: Ítem original; true (output 0) busca conversaciones y false (output 1) avisa por Telegram.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Buscar contacto en Chatwoot` | `main` / 0 | `¿Encontró contacto?` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Encontró contacto?` | `main` / 0 | `Buscar conversaciones` / 0 |
  | `¿Encontró contacto?` | `main` / 1 | `Avisar sin conversación por Telegram` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto, un fallo detiene el workflow.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - Un error de búsqueda sin payload se trata como ausencia de conversación.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:08:35.769Z`, versión `01c3fa92-7c58-48ef-8624-fe44f02d4e6d`. Publicado idéntico al borrador.

