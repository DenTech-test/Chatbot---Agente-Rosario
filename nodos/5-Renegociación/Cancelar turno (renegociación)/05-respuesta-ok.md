# Nodo 05: Respuesta OK

- **ID en n8n**: `daca2ebe-4a67-43da-8a40-e568d5841dc7`
- **Workflow / archivo**: "Cancelar turno (renegociación)" (`D13joDImr3hO0bnL`).
- **Tipo**: `n8n-nodes-base.set` (v3.5).
- **Nombre visible**: Respuesta OK
- **Grupo funcional**: Cancelación desde una renegociación
- **Estado**: Productivo.

Fuente: n8n-nativo.get_workflow_details; versión publicada `c1759c01-4465-4d65-83a1-73146f9ea6bc`; publicado = borrador; `updatedAt: 2026-10-31T23:49:36.387Z`; leído el 2026-11-10.

- **Descripción**:
  Devuelve éxito explícito con el mensaje de la cancelación real.

- **Rol en el sistema**:
  Evita que el toolWorkflow lea una salida vacía como “The workflow did not return a response” y el agente lo interprete como error del sistema (patrón de today's plan/hallazgos-documentacion.md).

- **Credenciales**: N/A.

- **Entradas**:
  Salida de Cerrar renegociación (cancelada), incluso ítem vacío.

- **Parámetros técnicos**:

```json
{
  "assignments": {
    "assignments": [
      {
        "id": "61034a56-af6f-4ae4-9088-f31f8f659b8f",
        "name": "cancelado",
        "value": true,
        "type": "boolean"
      },
      {
        "id": "turnos-salida-mensaje",
        "name": "mensaje",
        "type": "string",
        "value": "={{ $(\"Call 'Cancelar turno'\").item.json.mensaje || 'Listo, tu turno quedó cancelado.' }}"
      }
    ]
  },
  "options": {}
}
```

- **Expresiones clave**:
  Las expresiones literales figuran completas en los parámetros anteriores; N/A si no hay expresiones.

- **Comportamiento**:
  Asigna cancelado true y recupera el mensaje de Call 'Cancelar turno'; usa “Listo, tu turno quedó cancelado.” si falta.

- **Salidas**:
  `{ cancelado: true, mensaje: string }` al AI Agent de Renegociación de turno, vía su tool.

- **Conexiones**:
  - Anterior: `Cerrar renegociación (cancelada)`.
  - Siguiente: N/A (respuesta final).

- **Manejo de errores (configuración)**:
  N/A (por defecto, falla y detiene).

- **Notas / gotchas**:
  - La respuesta exitosa también sale si el UPDATE afectó 0 filas, gracias a alwaysOutputData del cierre.
  - Solo se alcanza después de cancelado true y de un cierre sin error técnico. Si falla el llamado o el cierre, se propaga el error: el agente no debe afirmar cancelación (guardrail Seguridad del prompt).

- **Historial de cambios**:
  - 2026-09-09: Set fijo de cancelado true creado.
  - 2026-10-31: agregado mensaje del sub-workflow con respaldo; publicado el 01/11.
  - 2026-11-10: nota separada y contrastada con n8n.
