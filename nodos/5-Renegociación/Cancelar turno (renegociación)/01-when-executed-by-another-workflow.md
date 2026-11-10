# Nodo 01: When Executed by Another Workflow

- **ID en n8n**: `829df17f-8a93-43b1-86a5-bef54b3ce3ef`
- **Workflow / archivo**: "Cancelar turno (renegociación)" (`D13joDImr3hO0bnL`).
- **Tipo**: `n8n-nodes-base.executeWorkflowTrigger` (v1.2).
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: Cancelación desde una renegociación
- **Estado**: Productivo.

Fuente: n8n-nativo.get_workflow_details; versión publicada `c1759c01-4465-4d65-83a1-73146f9ea6bc`; publicado = borrador; `updatedAt: 2026-10-31T23:49:36.387Z`; leído el 2026-11-10.

- **Descripción**:
  Recibe los identificadores del turno que el paciente pide cancelar en la renegociación.

- **Rol en el sistema**:
  Es la interfaz del wrapper con el AI Agent de Renegociación de turno; nació del bug del 2026-09-08: el agente afirmaba “queda cancelado” sin ejecutar nada.

- **Credenciales**: N/A.

- **Entradas**:
  `turno_id` (Number), `cliente_id` (Number), desde la tool `Call 'Cancelar turno (renegociación)'` de Renegociación de turno (`qaIjHARdOqVI2nIt`, nota 08).

- **Parámetros técnicos**:

```json
{
  "workflowInputs": {
    "values": [
      {
        "name": "turno_id",
        "type": "number"
      },
      {
        "name": "cliente_id",
        "type": "number"
      }
    ]
  }
}
```

- **Expresiones clave**:
  Las expresiones literales figuran completas en los parámetros anteriores; N/A si no hay expresiones.

- **Comportamiento**:
  Ambos inputs son fijos desde el trigger del llamador, nunca en modo IA: el modelo no los decide ni los ve.

- **Salidas**:
  `{ turno_id: number, cliente_id: number }` hacia `Call 'Cancelar turno'`.

- **Conexiones**:
  - Anterior: None (inicio).
  - Output 0 → `Call 'Cancelar turno'`, input 0.

- **Manejo de errores (configuración)**:
  N/A (por defecto, falla y detiene).

- **Notas / gotchas**:
  - No recibe `origen`; la atribución al paciente la resuelve Cancelar turno.

- **Historial de cambios**:
  - 2026-09-09: entrada creada con dos inputs numéricos.
  - 2026-11-10: nota separada del antiguo workflow.md; parámetros contrastados con n8n.

## Tool que lo invoca

Description literal leída en Renegociación de turno, nodo `Call 'Cancelar turno (renegociación)'`:

```text
Cancela definitivamente el turno que estás renegociando. Usala SOLO cuando el
paciente dice claramente que quiere cancelarlo y NO reprogramarlo, después de
confirmar con él una vez. Devuelve { cancelado: true } si salió bien. No la uses
para reagendar.
```

Inputs literales del llamador:

```json
{
  "turno_id": "={{ $('When Executed by Another Workflow').item.json.turno_id }}",
  "cliente_id": "={{ $('When Executed by Another Workflow').item.json.cliente_id }}"
}
```
