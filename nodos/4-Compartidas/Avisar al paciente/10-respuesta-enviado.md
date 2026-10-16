# Nodo 10: Respuesta enviado

- **ID en n8n**: `8154cb8a-b17e-4a16-8335-4eae268dea6d`.
- **Workflow / archivo**: Avisar al paciente (`JZEfWBgoX5MWKhxJ`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.set`, v3.4.
- **Nombre visible**: Respuesta enviado.
- **Grupo funcional**: 4-Compartidas — envío y registro de avisos al paciente.
- **Estado**: Productivo (publicado; borrador idéntico).

- **Descripción**: Devuelve enviado=true, motivo=ok y el hilo elegido.

- **Rol en el sistema**: Entrega al llamador un resultado explícito tras enviar y guardar.

- **Credenciales**:
  - N/A.

- **Entradas**: Salida normal de Guardar aviso en historial y memoria.

- **Parámetros técnicos** (versión publicada = borrador; datos de clínica sustituidos por marcadores):

```json
{
  "mode": "manual",
  "includeOtherFields": false,
  "assignments": {
    "assignments": [
      {
        "id": "a8-enviado",
        "name": "enviado",
        "type": "boolean",
        "value": true
      },
      {
        "id": "a8-motivo",
        "name": "motivo",
        "type": "string",
        "value": "ok"
      },
      {
        "id": "a8-conv",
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

- **Comportamiento**: Devuelve enviado=true, motivo=ok y el hilo elegido. includeOtherFields=false: descarta el resto del ítem.

- **Salidas**: `{ enviado: true, motivo: 'ok', conversation_id: string }`.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Guardar aviso en historial y memoria` | `main` / 0 | `Respuesta enviado` / 0 |

  - Nodo(s) siguiente(s): None.

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto, un fallo detiene el workflow.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - includeOtherFields=false: descarta el resto del ítem.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:08:35.769Z`, versión `01c3fa92-7c58-48ef-8624-fe44f02d4e6d`. Publicado idéntico al borrador.

