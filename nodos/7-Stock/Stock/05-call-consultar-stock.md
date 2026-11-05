# Nodo 05: Call 'Consultar stock'

- **ID en n8n**: `c3c17fd5-26c6-459a-b344-5fd05f837e75`
- **Workflow / archivo**: "Stock" (`p3z8kXAtFMURi26C`).
- **Tipo**: `@n8n/n8n-nodes-langchain.toolWorkflow` (v2.2).
- **Nombre visible**: Call 'Consultar stock'
- **Grupo funcional**: Stock, grupo `7-Stock`.
- **Estado**: Productivo; publicado = borrador.
- **`updatedAt` documentado**: `2026-11-03T23:16:12.001Z`.

- **Descripción**: Tool que el `AI Agent` usa para leer el stock de insumos del consultorio
  del dentista: uno puntual (por nombre) o el listado completo.
- **Rol en el sistema**: Es la única fuente de `insumo_id`, `stock_actual` y del listado de insumos: la regla dura del prompt prohíbe inventar esos datos. Los pipelines que leen o tocan insumos la llaman primero.
- **Credenciales**: N/A.
- **Entradas**: None (trigger o subnodo de IA).

## Parámetros técnicos

`description` literal:

```text
=Consulta el stock de insumos del consultorio del dentista
  que está escribiendo. Si se pasa insumo_nombre, filtra por ese nombre
  (ignora tildes/mayúsculas, puede devolver varios). Si ese nombre no
  coincide con ningún insumo, devuelve el listado completo con
  coincide_nombre: false, para que elijas vos el insumo que corresponde. Si
  insumo_nombre va vacío, devuelve el listado completo. No pedir
  dentista_id, se completa solo. Devuelve {cantidad, coincide_nombre,
  insumos: [...]}, cada insumo con id, nombre, unidad_consumo, stock_actual,
  consumo_diario_estimado, dias_alerta, es_critico,
  dias_estimados_restantes y estado ('Comprar ya', 'Sumar a la próxima
  compra', 'Sin datos' o '—', el mismo que muestra la planilla). cantidad: 0 significa que el consultorio no
  tiene insumos cargados, no es un error.
```

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "workflowId": {
    "__rl": true,
    "value": "BcSkTYcF7NFZAuyK",
    "mode": "list",
    "cachedResultUrl": "/workflow/BcSkTYcF7NFZAuyK",
    "cachedResultName": "Consultar stock"
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "dentista_id": "={{ $json.dentista_id }}",
      "insumo_nombre": "={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('insumo_nombre', ``, 'string') }}"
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
      },
      {
        "id": "insumo_nombre",
        "displayName": "insumo_nombre",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "string",
        "removed": false
      }
    ],
    "attemptToConvertTypes": false,
    "convertFieldsToString": false
  }
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Ejecuta el sub-workflow con los dos inputs y devuelve su resultado al agente como respuesta de la tool.
- **Salidas**: Resultado del sub-workflow, con el contrato completo en Sub-workflow invocado.

- **Conexiones**:
  - Nodo(s) anterior(es): None (trigger o subnodo de IA).
  - Nodo(s) siguiente(s):
  - `AI Agent` (ai_tool, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: El `$fromAI('insumo_nombre', ``, 'string')` va con la descripción vacía (dos backticks sin texto): el modelo sabe qué poner solo por la `description` de la tool. La descripción no lista `stock_minimo` entre los campos devueltos, pero el sub-workflow sí lo trae (ver `workflow.md` de "Consultar stock").

## Sub-workflow invocado

- **Workflow invocado**: Consultar stock (`BcSkTYcF7NFZAuyK`).
- **Tools que expone**: N/A.
- **Input que espera**: el mapeo `workflowInputs.value` literal de arriba.
- **Output que devuelve**: `{cantidad, coincide_nombre, insumos: [{id, nombre, unidad_consumo, stock_actual, consumo_diario_estimado, dias_alerta, es_critico, stock_minimo, consumo_por_compra, dias_estimados_restantes, estado}]}`; cero insumos es una lista vacía.

## Historial de cambios

- 2026-09-15/16 (`today's plan/control-de-stock.md`): tool creada con el
    escalón 1.
  - 2026-09-23 (paso 34d, decisión 35): la descripción pasa a devolver el
    listado completo con `coincide_nombre: false` si el nombre no coincide.
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:57:36.800Z).
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
