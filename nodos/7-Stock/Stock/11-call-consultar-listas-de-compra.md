# Nodo 11: Call 'Consultar listas de compra'

- **ID en n8n**: `f0ace58b-1825-48a2-8d75-bfe73f457e28`
- **Workflow / archivo**: Stock (`p3z8kXAtFMURi26C`).
- **Tipo**: `@n8n/n8n-nodes-langchain.toolWorkflow` (v2.2).
- **Nombre visible**: Call 'Consultar listas de compra'
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `fae7237f-4f72-407a-934e-6bff14a755cd`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T16:00:01.479Z`. Productivo; versión publicada `fae7237f-4f72-407a-934e-6bff14a755cd`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Tool del pipeline 10: consulta listas pendientes y compras recientes del consultorio del dentista sin pedirle su ID.
- **Rol en el sistema**: Tool del pipeline 10: consulta listas pendientes y compras recientes del consultorio del dentista sin pedirle su ID.
- **Credenciales**: N/A.
- **Entradas**: None (entrada del workflow).

## Parámetros técnicos


```json
{
  "workflowId": {
    "__rl": true,
    "value": "27GBsHNEeRAzJe98",
    "mode": "id"
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "dentista_id": "={{ $json.dentista_id }}"
    },
    "matchingColumns": [],
    "schema": [
      {
        "id": "dentista_id",
        "displayName": "dentista_id",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "number",
        "removed": false
      }
    ],
    "attemptToConvertTypes": false,
    "convertFieldsToString": false
  }
}
```

**`description` literal:**

```text
=Devuelve las listas de compra pendientes del consultorio del dentista, una por lugar de compra, con sus ítems ({item_id, insumo, cantidad, unidad}; la cantidad está en la unidad de compra: cajas, frascos). También devuelve compradas_recientes (las que alguien ya confirmó en los últimos 7 días, con quién y cuándo). No pedir dentista_id, se completa solo. cantidad: 0 significa que no hay ninguna lista pendiente, no es un error. error: true sí es un fallo.
```

## Expresiones clave

**`workflowInputs.value.dentista_id`**:

```text
={{ $json.dentista_id }}
```

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Tool del pipeline 10: consulta listas pendientes y compras recientes del consultorio del dentista sin pedirle su ID.

## Salidas

`{error, cantidad, sin_consultorio, pendientes, compradas_recientes}`; cantidad 0 no es error.

`AI Agent` (ai_tool, output 0 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: None (entrada del workflow).
- **Nodo(s) siguiente(s)**: `AI Agent` (ai_tool, output 0 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

## Sub-workflow invocado

- **Workflow invocado**: Consultar listas de compra (`27GBsHNEeRAzJe98`).
- **Tools que expone**: N/A; invoca la operación del workflow indicado.
- **Input que espera**: `workflowInputs.value` y `schema`, copiados completos arriba; N/A si no se envían campos.
- **Output que devuelve**: `{error, cantidad, sin_consultorio, pendientes, compradas_recientes}`; cada pendiente tiene lista_id, proveedor, creada e items con item_id, insumo, cantidad y unidad.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T16:00:01.479Z`.
