# Nodo 01: When Executed by Another Workflow

- **ID en n8n**: `7b4ee6f5-c1e0-4076-98b1-3cf8622c1aef`
- **Workflow / archivo**: "Derivar a dentista" (`z976901fyjbuhaBy`).
- **Tipo**: `n8n-nodes-base.executeWorkflowTrigger`, v1.2.
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: 4-Compartidas — Derivar a dentista.
- **Estado**: Productivo.

- **Descripción**: Recibe account_id, conversation_id, motivo y el nuevo cliente_id para marcar la conversación y seleccionar al dentista.

- **Rol en el sistema**: Decisión 3: el aviso corre aparte para que el paciente reciba una respuesta sin esperar su envío. Si falla la lectura de etiquetas, se evita sobrescribir las existentes; el aviso se solicita igualmente.

- **Credenciales**:
  - N/A.

- **Entradas**: Declarado por el trigger: `account_id: number`, `conversation_id: number`, `motivo: string`, `cliente_id: number`. Los valores son datos de ejecución, no ids fijos de pacientes.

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
        "name": "motivo"
      },
      {
        "name": "cliente_id",
        "type": "number"
      }
    ]
  }
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
  - N/A.

- **Comportamiento**: Recibe account_id, conversation_id, motivo y el nuevo cliente_id para marcar la conversación y seleccionar al dentista.

- **Salidas**: Los campos declarados en `workflowInputs.values`; el tipo omitido corresponde a string. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):
  - None.

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `When Executed by Another Workflow` | `main` / 0 | `Traer etiquetas actuales` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - La respuesta fija se conserva aunque falle leer/guardar etiquetas o iniciar el aviso; `derivado: true` no demuestra que esos efectos se completaron.

- **Historial de cambios**:
  - 2026-08-10: workflow creado y activado.
  - 2026-09-24: nota movida a `nodos/4-Compartidas/Derivar a dentista/`
    (estructura nueva del L4), renumerada de `32` a `01`. Revisada contra
    n8n (updatedAt 2026-09-06T20:01:03.695Z); sin cambios de comportamiento.
  - 2026-10-12: tanda-renegociacion; Recibe account_id, conversation_id, motivo y el nuevo cliente_id para marcar la conversación y seleccionar al dentista. Decisión 3: el aviso corre aparte para que el paciente reciba una respuesta sin esperar su envío. Si falla la lectura de etiquetas, se evita sobrescribir las existentes; el aviso se solicita igualmente. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:39.120Z`.
