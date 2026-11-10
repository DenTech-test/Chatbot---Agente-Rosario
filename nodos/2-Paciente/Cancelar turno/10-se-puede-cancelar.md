# Nodo 10: ¿Se puede cancelar?

- **ID en n8n**: `975580cd-5f8f-4612-8899-623ae9ae8bf2`
- **Workflow / archivo**: "Cancelar turno" (`PG4C3sSwatVgIMjx`).
- **Tipo**: `n8n-nodes-base.if` (v2.3).
- **Nombre visible**: ¿Se puede cancelar?
- **Grupo funcional**: Elegibilidad temporal de cancelación
- **Estado**: Productivo.

Fuente: n8n-nativo.get_workflow_details; versión publicada `833959b6-5dbd-4195-a283-1fbc960082c7`; publicado = borrador; `updatedAt: 2026-10-31T23:49:47.689Z`; leído el 2026-11-10.

- **Descripción**:
  Comprueba puede_cancelar antes de escribir en turnos.

- **Rol en el sistema**:
  Impide cancelar por cuenta propia un turno pasado, conservando las excepciones del sistema y de renegociación pendiente.

- **Credenciales**: N/A.

- **Entradas**:
  Fila de Traer turno, vía la rama true de If.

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
        "id": "puede-cancelar",
        "leftValue": "={{ $json.puede_cancelar === true }}",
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
  Compara estrictamente $json.puede_cancelar === true. La decisión se calcula en Traer turno; no recalcula el horario.

- **Salidas**:
  Mismo ítem por la rama elegida.

- **Conexiones**:
  - Anterior: `If`, output 0.

| Rama / output | Condición | Destino (input 0) |
|---|---|---|
| Output 0 (true) | puede_cancelar === true | Update rows in a table |
| Output 1 (false) | Caso contrario | Responder turno ya pasado |

- **Manejo de errores (configuración)**:
  N/A (por defecto, falla y detiene).

- **Notas / gotchas**:
  - Las excepciones y su porqué están en 02-traer-turno.md. Una cadena true no equivale al booleano true.

- **Historial de cambios**:
  - 2026-10-31: nodo creado por turnos-antes-de-salida; publicado 01/11.
  - 2026-11-10: primera documentación contra n8n.
