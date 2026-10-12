# Nodo 01: When Executed by Another Workflow

- **ID en n8n**: `28e942f0-87b4-42ac-83b6-824ab406010b`
- **Workflow / archivo**: "Avisar derivación a dentista" (`pU7IB0AHZpsh0brO`).
- **Tipo**: `n8n-nodes-base.executeWorkflowTrigger`, v1.2.
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: 4-Compartidas — Avisar derivación a dentista.
- **Estado**: Productivo.

- **Descripción**: Recibe el pedido asíncrono de Derivar a dentista: account_id, conversation_id, cliente_id y motivo.

- **Rol en el sistema**: Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram.

- **Credenciales**:
  - N/A.

- **Entradas**: Declarado por el trigger: `account_id: number`, `conversation_id: number`, `cliente_id: number`, `motivo: string`. Los valores son datos de ejecución, no ids fijos de pacientes.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "workflowInputs": {
    "values": [
      {
        "name": "account_id",
        "type": "number"
      },
      {
        "name": "conversation_id",
        "type": "number"
      },
      {
        "name": "cliente_id",
        "type": "number"
      },
      {
        "name": "motivo"
      }
    ]
  }
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
  - N/A.

- **Comportamiento**: Recibe el pedido asíncrono de Derivar a dentista: account_id, conversation_id, cliente_id y motivo.

- **Salidas**: Los campos declarados en `workflowInputs.values`; el tipo omitido corresponde a string. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):
  - None.

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `When Executed by Another Workflow` | `main` / 0 | `Nota privada en la conversación` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - Workflow asíncrono con `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error); el llamador no espera su resultado. Sin turnos del paciente, el aviso puede llegar a todos los dentistas.

- **Historial de cambios**:

  - 2026-10-12: tanda-renegociacion; Recibe el pedido asíncrono de Derivar a dentista: account_id, conversation_id, cliente_id y motivo. Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:29:04.325Z`.
