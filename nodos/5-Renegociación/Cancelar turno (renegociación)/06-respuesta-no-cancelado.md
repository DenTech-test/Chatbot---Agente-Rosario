# Nodo 06: Respuesta no cancelado

- **ID en n8n**: `dd46d84e-217d-467c-835f-4c384674fa9d`
- **Workflow / archivo**: "Cancelar turno (renegociación)" (`D13joDImr3hO0bnL`).
- **Tipo**: `n8n-nodes-base.set` (v3.5).
- **Nombre visible**: Respuesta no cancelado
- **Grupo funcional**: Cancelación desde una renegociación
- **Estado**: Productivo.

Fuente: n8n-nativo.get_workflow_details; versión publicada `c1759c01-4465-4d65-83a1-73146f9ea6bc`; publicado = borrador; `updatedAt: 2026-10-31T23:49:36.387Z`; leído el 2026-11-10.

- **Descripción**:
  Devuelve el rechazo de Cancelar turno sin cerrar la renegociación.

- **Rol en el sistema**:
  Evita afirmar éxito y alterar la base ante una cancelación que no ocurrió.

- **Credenciales**: N/A.

- **Entradas**:
  Rama false de ¿Se canceló?.

- **Parámetros técnicos**:

```json
{
  "assignments": {
    "assignments": [
      {
        "id": "turnos-salida-cancelado",
        "name": "cancelado",
        "type": "boolean",
        "value": false
      },
      {
        "id": "turnos-salida-motivo",
        "name": "motivo",
        "type": "string",
        "value": "={{ $json.motivo || 'no_cancelado' }}"
      },
      {
        "id": "turnos-salida-mensaje",
        "name": "mensaje",
        "type": "string",
        "value": "={{ $json.mensaje || 'No pude cancelar ese turno.' }}"
      }
    ]
  },
  "includeOtherFields": false,
  "options": {}
}
```

- **Expresiones clave**:
  Las expresiones literales figuran completas en los parámetros anteriores; N/A si no hay expresiones.

- **Comportamiento**:
  Conserva motivo y mensaje del sub-workflow si tienen valor; aplica no_cancelado y “No pude cancelar ese turno.” como respaldo. includeOtherFields false descarta otros campos.

- **Salidas**:
  `{ cancelado: false, motivo: string, mensaje: string }` al AI Agent por la tool.

- **Conexiones**:
  - Anterior: `¿Se canceló?`, output 1.
  - Siguiente: N/A (respuesta final).

- **Manejo de errores (configuración)**:
  N/A (por defecto, falla y detiene).

- **Notas / gotchas**:
  - La renegociación sigue pendiente; si el turno dejó de estar vigente, Vencer renegociaciones la cierra con vencida, no cancelada.

- **Historial de cambios**:
  - 2026-10-31: nodo agregado por turnos-antes-de-salida; publicado el 01/11.
  - 2026-11-10: primera nota, contrastada con n8n.
