# Nodo 13: Respuesta falló envío

- **ID en n8n**: `0075162a-e259-4694-ba55-25621b182fe5`.
- **Workflow / archivo**: Avisar al paciente (`JZEfWBgoX5MWKhxJ`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.set`, v3.4.
- **Nombre visible**: Respuesta falló envío.
- **Grupo funcional**: 4-Compartidas — envío y registro de avisos al paciente.
- **Estado**: Productivo (publicado; borrador idéntico).

- **Descripción**: Devuelve enviado=false, motivo=fallo_envio y el hilo elegido.

- **Rol en el sistema**: Permite que el llamador marque fallido el intento reservado.

- **Credenciales**:
  - N/A.

- **Entradas**: Resultado o error de Avisar falla de envío por Telegram.

- **Parámetros técnicos** (versión publicada = borrador; datos de clínica sustituidos por marcadores):

```json
{
  "mode": "manual",
  "includeOtherFields": false,
  "assignments": {
    "assignments": [
      {
        "id": "a11-enviado",
        "name": "enviado",
        "type": "boolean",
        "value": false
      },
      {
        "id": "a11-motivo",
        "name": "motivo",
        "type": "string",
        "value": "fallo_envio"
      },
      {
        "id": "a11-conv",
        "name": "conversation_id",
        "type": "string",
        "value": "={{ $('Elegir conversación').first().json.conversation_id }}"
      }
    ]
  },
  "options": {}
}
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
```text
={{ $('Elegir conversación').first().json.conversation_id }}
```

- **Comportamiento**: Devuelve enviado=false, motivo=fallo_envio y el hilo elegido. includeOtherFields=false.

- **Salidas**: `{ enviado: false, motivo: 'fallo_envio', conversation_id: string }`.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Avisar falla de envío por Telegram` | `main` / 0 | `Respuesta falló envío` / 0 |

  - Nodo(s) siguiente(s): None.

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto, un fallo detiene el workflow.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - includeOtherFields=false.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:08:35.769Z`, versión `01c3fa92-7c58-48ef-8624-fe44f02d4e6d`. Publicado idéntico al borrador.

