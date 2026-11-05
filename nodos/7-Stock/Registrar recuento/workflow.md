# Workflow: Registrar recuento

- **ID del workflow**: `dMjF0o2XoLA8Ykgn`
- **Grupo**: `7-Stock`
- **Estado**: Productivo (activo)
- **`updatedAt` documentado**: 2026-11-01T01:38:59.378Z

## Propósito
Aplica un recuento físico: para cada `{ insumo_id, valor }` fija el
`stock_actual` (número o estado aproximado traducido a cantidad), registra un
movimiento tipo `recuento` con la diferencia y refresca la planilla. Sin él,
los dentistas solo podrían corregir el stock con ajustes con motivo.

## Quién lo llama
| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|
| Stock (`p3z8kXAtFMURi26C`) | `Call 'Registrar recuento'` (nota 09) | toolWorkflow |

## Entrada (trigger)
- Trigger `When Executed by Another Workflow` (ID
  `e4036fbd-a239-477d-a3b5-b2835f5fd679`, v1.2), inputs: `dentista_id`
  (number) y `conteos` (array).
- Sin `pinData`. Ejemplo: `{ "dentista_id": 9, "conteos": [{ "insumo_id": 1, "valor": "300" }, { "insumo_id": 9, "valor": "mitad" }] }`.
- Lo llama un AI Agent: `description` y `$fromAI` literales en la nota 09 de
  `nodos/7-Stock/Stock/`.

## Nodos, en orden

### 1. When Executed by Another Workflow — `n8n-nodes-base.executeWorkflowTrigger` (v1.2) — ID `e4036fbd-a239-477d-a3b5-b2835f5fd679`

- **Qué hace**: Recibe los inputs declarados para la consulta o el recuento.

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
        "name": "conteos",
        "type": "array"
      }
    ]
  }
}
```

- **Credencial**: N/A.
- **Manejo de errores**: N/A: comportamiento por defecto; un error detiene el workflow.

### 2. Query — `n8n-nodes-base.postgres` (v2.7) — ID `8bd49923-fa73-4af4-950f-f8dc1fdfe8a5`

- **Qué hace**: Normaliza y deduplica conteos, aísla por consultorio y aplica saldo y movimiento; separa valores inválidos e IDs no encontrados.

`query` literal:

```sql
WITH entrada AS (
  SELECT DISTINCT ON (insumo_id) insumo_id, valor, valor_original
  FROM (
    SELECT (c->>'insumo_id')::bigint AS insumo_id,
           replace(lower(btrim(c->>'valor')), ',', '.') AS valor,
           c->>'valor' AS valor_original,
           n
    FROM jsonb_array_elements($2::jsonb) WITH ORDINALITY AS t(c, n)
  ) x
  ORDER BY insumo_id, n DESC
),
calculado AS (
  SELECT e.insumo_id,
         e.valor_original,
         i.stock_actual::float8 AS stock_anterior,
         (CASE
            WHEN e.valor ~ '^[0-9]+(\.[0-9]+)?$' THEN e.valor::numeric
            WHEN e.valor = 'lleno'      THEN i.consumo_por_compra
            WHEN e.valor = 'mitad'      THEN i.consumo_por_compra * 0.5
            WHEN e.valor = 'casi_vacio' THEN i.consumo_por_compra * 0.2
            WHEN e.valor = 'vacio'      THEN 0
          END)::float8 AS nuevo_valor
  FROM entrada e
  JOIN insumos i ON i.id = e.insumo_id AND i.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1)
),
insertado AS (
  INSERT INTO movimientos_stock (insumo_id, tipo, cantidad, dentista_id, confirmado, nota)
  SELECT insumo_id, 'recuento', nuevo_valor - stock_anterior, $1, true, 'Recuento periódico'
  FROM calculado
  WHERE nuevo_valor IS NOT NULL
  RETURNING insumo_id
),
actualizado AS (
  UPDATE insumos i
  SET stock_actual = c.nuevo_valor, updated_at = now()
  FROM calculado c
  WHERE i.id = c.insumo_id AND c.nuevo_valor IS NOT NULL
  RETURNING i.id::int AS insumo_id, i.nombre, i.unidad_consumo AS unidad, i.stock_actual::float8 AS stock_actual
)
SELECT jsonb_build_object(
  'insumos_actualizados', COALESCE((SELECT jsonb_agg(jsonb_build_object('insumo_id', insumo_id, 'nombre', nombre, 'unidad', unidad, 'stock_actual', stock_actual)) FROM actualizado), '[]'::jsonb),
  'insumos_no_encontrados', COALESCE((SELECT jsonb_agg(e.insumo_id) FROM entrada e WHERE NOT EXISTS (SELECT 1 FROM calculado c WHERE c.insumo_id = e.insumo_id)), '[]'::jsonb),
  'insumos_valor_invalido', COALESCE((SELECT jsonb_agg(jsonb_build_object('insumo_id', insumo_id::int, 'valor', valor_original)) FROM calculado WHERE nuevo_valor IS NULL), '[]'::jsonb)
) AS resultado;
```

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$json.dentista_id, JSON.stringify($json.conteos ?? [])] }}"
  }
}
```

- **Credencial**: "Postgres account" (id `BxgCJtUlvqAcshZQ`, `postgres`).
- **Manejo de errores**: N/A: comportamiento por defecto; un error detiene el workflow.

### 3. Call 'Sincronizar pantalla de stock' — `n8n-nodes-base.executeWorkflow` (v1.3) — ID `61839427-27a3-4170-8f87-90eded6905e0`

- **Qué hace**: Refresca la pantalla con consultorio_id fijo en 1; continúa ante errores.

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "workflowId": {
    "__rl": true,
    "value": "Cycu3ROINJr965W0",
    "mode": "list",
    "cachedResultUrl": "/workflow/Cycu3ROINJr965W0",
    "cachedResultName": "Sincronizar pantalla de stock"
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "consultorio_id": 1
    },
    "matchingColumns": [
      "consultorio_id"
    ],
    "schema": [
      {
        "id": "consultorio_id",
        "displayName": "consultorio_id",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "number",
        "removed": false
      }
    ],
    "attemptToConvertTypes": false,
    "convertFieldsToString": true
  },
  "options": {}
}
```

- **Credencial**: N/A.
- **Manejo de errores**: `onError: "continueRegularOutput"`

### 4. Armar respuesta — `n8n-nodes-base.code` (v2) — ID `a495afd7-f6ac-4651-8733-1f39bea8b570`

- **Qué hace**: Devuelve resultado ok y las tres listas leídas de Query, conservando los valores inválidos.

`jsCode` literal:

```js
const r = $('Query').first().json.resultado;
return [{ json: { resultado: 'ok', insumos_actualizados: r.insumos_actualizados, insumos_no_encontrados: r.insumos_no_encontrados, insumos_valor_invalido: r.insumos_valor_invalido ?? [] } }];
```

- **Credencial**: N/A.
- **Manejo de errores**: N/A: comportamiento por defecto; un error detiene el workflow.

## Conexiones

`When Executed by Another Workflow` (main, salida 0) → `Query` (entrada 0).

`Query` (main, salida 0) → `Call 'Sincronizar pantalla de stock'` (entrada 0).

`Call 'Sincronizar pantalla de stock'` (main, salida 0) → `Armar respuesta` (entrada 0).

## Salida
`{ resultado: 'ok', insumos_actualizados: [{ insumo_id, nombre, unidad, stock_actual }], insumos_no_encontrados: [insumo_id], insumos_valor_invalido: [{insumo_id, valor}] }`.
La query devuelve una fila JSON, aun con conteos vacíos. La respuesta agrega `insumos_valor_invalido: [{insumo_id, valor}]`; conserva el valor original. Los inválidos no cambian saldo ni generan movimiento. Si Sincronizar devuelve cero ítems, Armar respuesta no corre; `continueRegularOutput` cubre errores, no salidas vacías.

## Notas / gotchas
- Aísla por consultorio del dentista: un insumo ajeno queda en `insumos_no_encontrados`.
- Normaliza espacios, mayúsculas y coma decimal antes de calcular. Para IDs repetidos gana el último conteo, por `WITH ORDINALITY` y `DISTINCT ON`.
- Estados: lleno = consumo_por_compra; mitad = 0,5; casi_vacio = 0,2; vacio = 0. Un estado sin conversión queda como valor inválido.
- Inserta movimiento confirmado de tipo recuento y fija stock_actual; un recuento igual al saldo registra diferencia 0.
- La sincronización conserva `consultorio_id: 1` fijo. No compara fechas; now() actualiza updated_at.

## Historial de cambios
- 2026-09-22 (`today's plan/control-de-stock.md`, paso 36): workflow creado
  (n8n `createdAt` 2026-09-22).
- 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
  2026-09-22T16:45:11.374Z).

- 2026-11-03: Partes 1 y 2 y Ronda 1 documentadas contra publicado = borrador; SQL y código completos, salida y casos vacíos actualizados.
