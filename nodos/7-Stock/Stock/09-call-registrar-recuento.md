# Nodo 09: Call 'Registrar recuento'

- **ID en n8n**: `16c6f748-2fe4-48c5-948c-951627a2c93a`
- **Workflow / archivo**: "Stock" (`p3z8kXAtFMURi26C`).
- **Tipo**: `@n8n/n8n-nodes-langchain.toolWorkflow` (v2.2).
- **Nombre visible**: Call 'Registrar recuento'
- **Grupo funcional**: Stock, grupo `7-Stock`.
- **Estado**: Productivo; publicado = borrador.
- **`updatedAt` documentado**: `2026-11-03T23:16:12.001Z`.

- **Descripción**: Tool que registra un recuento físico: fija el `stock_actual` de uno o
  varios insumos en el valor que dio el dentista (número o estado
  aproximado).
- **Rol en el sistema**: Es el paso 3 del pipeline 4 (recuento periódico). A diferencia del ajuste (pipeline 2), no calcula deltas: lo que dijo el dentista es el dato final. Por lo general no pide confirmación; desde el prompt v18, si el valor es menos de la mitad o más del doble del stock, pregunta con el número antes de llamarla.
- **Credenciales**: N/A.
- **Entradas**: None (trigger o subnodo de IA).

## Parámetros técnicos

`description` literal:

```text
=Registra un recuento físico
  de stock: para cada `{insumo_id, valor}` de `conteos`, fija `stock_actual` en
  ese valor (no lo suma) e inserta un movimiento tipo recuento. `valor` es
  texto: un número si el dentista contó, o uno de `lleno`/`mitad`/`casi_vacio`/
  `vacio` si describió un estado aproximado. No pedir dentista_id. Devuelve
  {resultado: ok, insumos_actualizados: [{insumo_id, nombre, unidad,
  stock_actual}], insumos_no_encontrados: [insumo_id...],
  insumos_valor_invalido: [{insumo_id, valor}] (valores que no se
  entendieron: ese insumo no se tocó)}.
```

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "workflowId": {
    "__rl": true,
    "value": "dMjF0o2XoLA8Ykgn",
    "mode": "list",
    "cachedResultUrl": "/workflow/dMjF0o2XoLA8Ykgn",
    "cachedResultName": "Registrar recuento"
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "dentista_id": "={{ $json.dentista_id }}",
      "conteos": "={{ JSON.parse($fromAI('conteos', 'Texto JSON con la lista de conteos [{insumo_id, valor}]. valor es un número como texto o uno de lleno/mitad/casi_vacio/vacio. Ejemplo: [{\"insumo_id\":1,\"valor\":\"300\"},{\"insumo_id\":9,\"valor\":\"mitad\"}]. Si no hay nada que registrar, el texto []', 'string') || '[]') }}"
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
        "id": "conteos",
        "displayName": "conteos",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "array",
        "removed": false
      }
    ],
    "attemptToConvertTypes": false,
    "convertFieldsToString": false
  }
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Ejecuta el sub-workflow y devuelve su resultado al agente.
- **Salidas**: Resultado del sub-workflow, con el contrato completo en Sub-workflow invocado.

- **Conexiones**:
  - Nodo(s) anterior(es): None (trigger o subnodo de IA).
  - Nodo(s) siguiente(s):
  - `AI Agent` (ai_tool, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: `$fromAI` con lista: string + `JSON.parse(... || '[]')`. Un texto no JSON hace fallar la tool. Esta tool usa comillas simples para la descripción del `$fromAI` (las otras usan backticks); no cambia nada. El sub-workflow filtra por consultorio: un `insumo_id` ajeno vuelve en `insumos_no_encontrados`.

## Sub-workflow invocado

- **Workflow invocado**: Registrar recuento (`dMjF0o2XoLA8Ykgn`).
- **Tools que expone**: N/A.
- **Input que espera**: el mapeo `workflowInputs.value` literal de arriba.
- **Output que devuelve**: `{resultado: "ok", insumos_actualizados, insumos_no_encontrados, insumos_valor_invalido: [{insumo_id, valor}]}`. El recuento filtra por consultorio.

## Historial de cambios

- 2026-09-22 (`today's plan/control-de-stock.md`, paso 36): tool creada
    con el recuento periódico.
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:57:36.800Z).
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
