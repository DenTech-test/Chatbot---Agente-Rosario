# Workflow: Registrar recuento

- **ID del workflow**: `dMjF0o2XoLA8Ykgn`
- **Grupo**: `7-Stock`
- **Estado**: Productivo (activo)
- **`updatedAt` documentado**: 2026-09-22T16:45:11.374Z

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

### 1. When Executed by Another Workflow — `n8n-nodes-base.executeWorkflowTrigger` — ID `e4036fbd-a239-477d-a3b5-b2835f5fd679`
- **Qué hace**: recibe `dentista_id` y `conteos`.
- **Parámetros / query / expresiones**: `workflowInputs.values`:
  `dentista_id` (number), `conteos` (array).
- **Credencial**: N/A.
- **Manejo de errores**: N/A.

### 2. Query — `n8n-nodes-base.postgres` (v2.7) — ID `8bd49923-fa73-4af4-950f-f8dc1fdfe8a5`
- **Qué hace**: por cada conteo calcula el nuevo valor (número literal, o
  `lleno` = `consumo_por_compra`, `mitad` = 0,5x, `casi_vacio` = 0,2x,
  `vacio` = 0), inserta un movimiento `recuento` con la diferencia, fija
  `stock_actual` y devuelve los actualizados y los ids inexistentes.
- **Parámetros / query / expresiones**:

```sql
WITH entrada AS (
  SELECT (c->>'insumo_id')::bigint AS insumo_id,
         c->>'valor' AS valor
  FROM jsonb_array_elements($2::jsonb) c
),
calculado AS (
  SELECT e.insumo_id,
         i.stock_actual::float8 AS stock_anterior,
         (CASE
            WHEN e.valor ~ '^[0-9]+(\.[0-9]+)?$' THEN e.valor::numeric
            WHEN e.valor = 'lleno'      THEN i.consumo_por_compra
            WHEN e.valor = 'mitad'      THEN i.consumo_por_compra * 0.5
            WHEN e.valor = 'casi_vacio' THEN i.consumo_por_compra * 0.2
            WHEN e.valor = 'vacio'      THEN 0
          END)::float8 AS nuevo_valor
  FROM entrada e
  JOIN insumos i ON i.id = e.insumo_id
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
  'insumos_no_encontrados', COALESCE((SELECT jsonb_agg(e.insumo_id) FROM entrada e WHERE NOT EXISTS (SELECT 1 FROM insumos i WHERE i.id = e.insumo_id)), '[]'::jsonb)
) AS resultado;
```

  `queryReplacement`: `={{ [$json.dentista_id, JSON.stringify($json.conteos ?? [])] }}`
- **Credencial**: "Postgres account" (id `BxgCJtUlvqAcshZQ`).
- **Manejo de errores**: sin `alwaysOutputData` (el `SELECT
  jsonb_build_object(...)` siempre devuelve 1 fila; no hay 0 filas).

### 3. Call 'Sincronizar pantalla de stock' — `n8n-nodes-base.executeWorkflow` (v1.3) — ID `61839427-27a3-4170-8f87-90eded6905e0`
- **Qué hace**: refresca la planilla.
- **Parámetros / query / expresiones**: `workflowId` `Cycu3ROINJr965W0`
  (`mode: list`), `mappingMode: defineBelow`, `convertFieldsToString: true`,
  `matchingColumns: ["consultorio_id"]`. Input: `consultorio_id`: `1`
  (valor fijo).
- **Credencial**: N/A.
- **Manejo de errores**: `onError: continueRegularOutput`.
- **Sub-workflow invocado**: "Sincronizar pantalla de stock"
  (`Cycu3ROINJr965W0`), documentado en el L10b.

### 4. Armar respuesta — `n8n-nodes-base.code` (v2, JS) — ID `a495afd7-f6ac-4651-8733-1f39bea8b570`
- **Qué hace**: devuelve al agente el resultado del nodo `Query`.
- **Parámetros / query / expresiones** (código completo):

```js
const r = $('Query').first().json.resultado;
return [{ json: { resultado: 'ok', insumos_actualizados: r.insumos_actualizados, insumos_no_encontrados: r.insumos_no_encontrados } }];
```
- **Credencial**: N/A.
- **Manejo de errores**: N/A.

## Conexiones
`When Executed by Another Workflow` (Output 0) → `Query` (Output 0) → `Call 'Sincronizar pantalla de stock'` (Output 0) → `Armar respuesta`.

Total: 3 conexiones. Sin ramas.

## Salida
`{ resultado: 'ok', insumos_actualizados: [{ insumo_id, nombre, unidad, stock_actual }], insumos_no_encontrados: [insumo_id...] }`.
Siempre 1 ítem. Un valor que no sea número ni uno de los 4 estados se ignora
en silencio (queda fuera de `insumos_actualizados` y de
`insumos_no_encontrados`).

## Notas / gotchas
- **No filtra por consultorio**: el `JOIN insumos i ON i.id = e.insumo_id` no
  cruza contra el consultorio del dentista, y `$1` (`dentista_id`) solo se
  guarda en el movimiento. Un `insumo_id` de otro consultorio se actualizaría.
  En "Ajustar stock" y "Registrar cierre de día" sí hay cruce. Es un
  problema del sistema, no de la documentación: se anota en "A confirmar con
  Dueño".
- **`consultorio_id` fijo en 1** en `Call 'Sincronizar pantalla de stock'`
  (decisión 24 de `today's plan/control-de-stock.md`).
- **Zona horaria**: no compara fechas; `now()` solo en `updated_at`.
- Usa `consumo_por_compra` como "cantidad de un envase lleno" para los
  estados; insumos creados con "Agregar insumo" tienen `consumo_por_compra = 1`.
- No escribe en `turnos`.

## Historial de cambios
- 2026-09-22 (`today's plan/control-de-stock.md`, paso 36): workflow creado
  (n8n `createdAt` 2026-09-22).
- 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
  2026-09-22T16:45:11.374Z).
