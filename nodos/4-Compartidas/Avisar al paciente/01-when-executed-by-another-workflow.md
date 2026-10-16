# Nodo 01: When Executed by Another Workflow

- **ID en n8n**: `01fe1693-f056-4975-80c1-2cad241d9558`.
- **Workflow / archivo**: Avisar al paciente (`JZEfWBgoX5MWKhxJ`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.executeWorkflowTrigger`, v1.1.
- **Nombre visible**: When Executed by Another Workflow.
- **Grupo funcional**: 4-Compartidas — envío y registro de avisos al paciente.
- **Estado**: Productivo (publicado; borrador idéntico).

- **Descripción**: Recibe teléfono, texto y origen como strings para enviar un aviso reutilizable.

- **Rol en el sistema**: Centraliza el envío y su registro para que otros workflows no dupliquen esta cadena.

- **Credenciales**:
  - N/A.

- **Entradas**: Entrada del llamador: `{ telefono: string, mensaje: string, origen: string }`.

- **Parámetros técnicos** (versión publicada = borrador; datos de clínica sustituidos por marcadores):

```json
{
  "inputSource": "workflowInputs",
  "workflowInputs": {
    "values": [
      {
        "name": "telefono",
        "type": "string"
      },
      {
        "name": "mensaje",
        "type": "string"
      },
      {
        "name": "origen",
        "type": "string"
      }
    ]
  }
}
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
  - N/A.

- **Comportamiento**: Recibe teléfono, texto y origen como strings para enviar un aviso reutilizable. N/A.

- **Salidas**: Los mismos tres campos de entrada.

- **Conexiones**:
  - Nodo(s) anterior(es): None.

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `When Executed by Another Workflow` | `main` / 0 | `Buscar contacto en Chatwoot` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto, un fallo detiene el workflow.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - N/A.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:08:35.769Z`, versión `01c3fa92-7c58-48ef-8624-fe44f02d4e6d`. Publicado idéntico al borrador.

