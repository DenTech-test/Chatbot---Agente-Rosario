# Nodo 15: Respuesta enviado sin memoria

- **ID en n8n**: `5f4bf17e-1df7-4890-94f7-f4bbf575c47a`.
- **Workflow / archivo**: Avisar al paciente (`JZEfWBgoX5MWKhxJ`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.set`, v3.4.
- **Nombre visible**: Respuesta enviado sin memoria.
- **Grupo funcional**: 4-Compartidas — envío y registro de avisos al paciente.
- **Estado**: Productivo (publicado; borrador idéntico).

- **Descripción**: Devuelve enviado=true y motivo=ok_sin_memoria.

- **Rol en el sistema**: Distingue un envío entregado con registro fallido, sin reenviar ni cobrar otra vez.

- **Credenciales**:
  - N/A.

- **Entradas**: Resultado o error de Avisar falla de memoria por Telegram.

- **Parámetros técnicos** (versión publicada = borrador; datos de clínica sustituidos por marcadores):

```json
{
  "mode": "manual",
  "includeOtherFields": false,
  "assignments": {
    "assignments": [
      {
        "id": "a13-enviado",
        "name": "enviado",
        "type": "boolean",
        "value": true
      },
      {
        "id": "a13-motivo",
        "name": "motivo",
        "type": "string",
        "value": "ok_sin_memoria"
      },
      {
        "id": "a13-conv",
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

- **Comportamiento**: Devuelve enviado=true y motivo=ok_sin_memoria. Marcar resultado lo registra como enviado porque enviado===true (decisión 5).

- **Salidas**: `{ enviado: true, motivo: 'ok_sin_memoria', conversation_id: string }`.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Avisar falla de memoria por Telegram` | `main` / 0 | `Respuesta enviado sin memoria` / 0 |

  - Nodo(s) siguiente(s): None.

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto, un fallo detiene el workflow.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - Marcar resultado lo registra como enviado porque enviado===true (decisión 5).

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:08:35.769Z`, versión `01c3fa92-7c58-48ef-8624-fe44f02d4e6d`. Publicado idéntico al borrador.

