# Nodo 11: Respuesta sin conversación

- **ID en n8n**: `030781f1-88ad-49cf-ab84-392ba89ba628`.
- **Workflow / archivo**: Avisar al paciente (`JZEfWBgoX5MWKhxJ`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.set`, v3.4.
- **Nombre visible**: Respuesta sin conversación.
- **Grupo funcional**: 4-Compartidas — envío y registro de avisos al paciente.
- **Estado**: Productivo (publicado; borrador idéntico).

- **Descripción**: Devuelve enviado=false y motivo=sin_conversacion.

- **Rol en el sistema**: El llamador puede registrar el intento sin enviar ni reintentar.

- **Credenciales**:
  - N/A.

- **Entradas**: Resultado o error del Telegram sin conversación.

- **Parámetros técnicos** (versión publicada = borrador; datos de clínica sustituidos por marcadores):

```json
{
  "mode": "manual",
  "includeOtherFields": false,
  "assignments": {
    "assignments": [
      {
        "id": "a9-enviado",
        "name": "enviado",
        "type": "boolean",
        "value": false
      },
      {
        "id": "a9-motivo",
        "name": "motivo",
        "type": "string",
        "value": "sin_conversacion"
      },
      {
        "id": "a9-conv",
        "name": "conversation_id",
        "type": "string",
        "value": "="
      }
    ]
  },
  "options": {}
}
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
  - N/A.

- **Comportamiento**: Devuelve enviado=false y motivo=sin_conversacion. El valor literal de conversation_id en n8n es `=` (expresión vacía); se conserva en parámetros técnicos.

- **Salidas**: `{ enviado: false, motivo: 'sin_conversacion', conversation_id: '' }`.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Avisar sin conversación por Telegram` | `main` / 0 | `Respuesta sin conversación` / 0 |

  - Nodo(s) siguiente(s): None.

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto, un fallo detiene el workflow.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - El valor literal de conversation_id en n8n es `=` (expresión vacía); se conserva en parámetros técnicos.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:08:35.769Z`, versión `01c3fa92-7c58-48ef-8624-fe44f02d4e6d`. Publicado idéntico al borrador.

