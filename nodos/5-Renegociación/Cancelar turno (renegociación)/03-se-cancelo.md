# Nodo 03: ¿Se canceló?

- **ID en n8n**: `ab16dab8-0d89-49ce-96b2-b1eeb69bd400`
- **Workflow / archivo**: "Cancelar turno (renegociación)" (`D13joDImr3hO0bnL`).
- **Tipo**: `n8n-nodes-base.if` (v2.3).
- **Nombre visible**: ¿Se canceló?
- **Grupo funcional**: Cancelación desde una renegociación
- **Estado**: Productivo.

Fuente: n8n-nativo.get_workflow_details; versión publicada `c1759c01-4465-4d65-83a1-73146f9ea6bc`; publicado = borrador; `updatedAt: 2026-10-31T23:49:36.387Z`; leído el 2026-11-10.

- **Descripción**:
  Comprueba que Cancelar turno devolvió cancelado estrictamente true.

- **Rol en el sistema**:
  Impide cerrar una renegociación como cancelada cuando no se canceló el turno.

- **Credenciales**: N/A.

- **Entradas**:
  Resultado de Call 'Cancelar turno'.

- **Parámetros técnicos**:

```json
{
  "conditions": {
    "options": {
      "caseSensitive": true,
      "typeValidation": "strict",
      "version": 3
    },
    "conditions": [
      {
        "id": "condicion-cancelado",
        "leftValue": "={{ $json.cancelado === true }}",
        "rightValue": "",
        "operator": {
          "type": "boolean",
          "operation": "true",
          "singleValue": true
        }
      }
    ],
    "combinator": "and"
  },
  "options": {}
}
```

- **Expresiones clave**:
  Las expresiones literales figuran completas en los parámetros anteriores; N/A si no hay expresiones.

- **Comportamiento**:
  Solo `$json.cancelado === true` permite el cierre. Un rechazo conserva la fila pendiente para que Vencer renegociaciones la cierre cuando corresponda.

- **Salidas**:
  El mismo ítem hacia el cierre o la respuesta de rechazo.

- **Conexiones**:
  - Anterior: `Call 'Cancelar turno'`.

| Rama / output | Condición | Nodo destino (input 0) |
|---|---|---|
| Output 0 (true) | `cancelado === true` | Cerrar renegociación (cancelada) |
| Output 1 (false) | Caso contrario | Respuesta no cancelado |

- **Manejo de errores (configuración)**:
  N/A (por defecto, falla y detiene).

- **Notas / gotchas**:
  - El booleano debe ser true; la cadena `'true'` no cumple la comparación estricta.

- **Historial de cambios**:
  - 2026-10-31: nodo agregado por turnos-antes-de-salida; publicado el 01/11.
  - 2026-11-10: primera nota, contrastada con n8n.
