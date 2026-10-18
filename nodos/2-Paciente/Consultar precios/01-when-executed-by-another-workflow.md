# Nodo 01: When Executed by Another Workflow

- **ID en n8n**: `6a38ef8d-b683-4ce3-9e2d-44d12b69bf92`
- **Workflow / archivo**: "Consultar precios" (`8zsPQItpmQqBjxc6`).
- **Tipo**: `n8n-nodes-base.executeWorkflowTrigger`, v1.2.
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: 2-Paciente — consulta de precios.
- **Estado**: Productivo (publicado).
- **Descripción**: Recibe el ID numérico del tratamiento desde la tool del Cerebro.
- **Rol en el sistema**: Define la entrada tipada del sub-workflow invocado como herramienta.
- **Credenciales**: N/A.
- **Entradas**: `{ tratamiento_id: number }`; desde `Call 'Consultar precios'` del Cerebro. `0` pide todos.
- **Parámetros técnicos**:

```json
{
  "inputSource": "workflowInputs",
  "workflowInputs": {
    "values": [
      {
        "name": "tratamiento_id",
        "type": "number"
      }
    ]
  }
}
```


- **Expresiones clave**: N/A (sin expresiones `{{…}}` en este nodo).
- **Comportamiento**: Entrega `tratamiento_id` al siguiente nodo. No decide qué tratamiento consultar.
- **Salidas**: El input tipado hacia `Precios del tratamiento`.
- **Conexiones**:
  - Nodo(s) anterior(es): None (inicio).
  - Nodo(s) siguiente(s): Precios del tratamiento.
  - `When Executed by Another Workflow` → `Precios del tratamiento`, output `main` 0 → input `main` 0.

- **Manejo de errores (configuración)**: N/A (por defecto, detiene ante error).
- **Notas / gotchas**: La tool decide el ID con `$fromAI`; el trigger declara únicamente `tratamiento_id`.
- **Historial de cambios**:
  - 2026-10-18: nota creada contra n8n-nativo; publicado = borrador, `updatedAt` `2026-10-18T17:22:32.732Z`.

