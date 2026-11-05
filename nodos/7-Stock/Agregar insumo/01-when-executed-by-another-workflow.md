# Nodo 01: When Executed by Another Workflow

- **ID en n8n**: `25f49d66-281e-4027-bb77-b6fc1fdc4303`
- **Workflow / archivo**: "Agregar insumo" (`8vA87uY3ucUcZoJ7`).
- **Tipo**: `n8n-nodes-base.executeWorkflowTrigger` (v1.2).
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: Agregar insumo, grupo `7-Stock`.
- **Estado**: Productivo; publicado = borrador.
- **`updatedAt` documentado**: `2026-11-01T01:39:15.830Z`.

- **Descripción**: Recibe los inputs declarados y los entrega al siguiente nodo, sin transformar.
- **Rol en el sistema**: Es la entrada de la tool `Agregar insumo` del agente Stock.
- **Credenciales**: N/A.
- **Entradas**: None (trigger o subnodo de IA).

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "workflowInputs": {
    "values": [
      {
        "name": "dentista_id",
        "type": "number"
      },
      {
        "name": "nombre"
      },
      {
        "name": "unidad"
      },
      {
        "name": "stock_inicial",
        "type": "number"
      },
      {
        "name": "stock_minimo"
      }
    ]
  }
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Recibe los inputs declarados y los entrega al siguiente nodo, sin transformar.
- **Salidas**: Resultado del sub-workflow; los inputs literales y el comportamiento con cero ítems se documentan en Sub-workflow invocado y Notas / gotchas.

- **Conexiones**:
  - Nodo(s) anterior(es): None (trigger o subnodo de IA).
  - Nodo(s) siguiente(s):
  - `Agregar insumo a la base` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: N/A.

## Sub-workflow invocado

- **Workflow invocado**: When Executed by Another Workflow (`N/A`).
- **Tools que expone**: N/A.
- **Input que espera**: el mapeo `workflowInputs.value` literal de arriba.
- **Output que devuelve**: el resultado del workflow invocado; la salida regular y la rama de error se detallan en Conexiones.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
