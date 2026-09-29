# Workflow: Agregar insumo

- **ID del workflow**: `8vA87uY3ucUcZoJ7`
- **Grupo**: `7-Stock`
- **Estado**: Productivo (activo)
- **`updatedAt` documentado**: 2026-09-28T19:31:31.750Z

## Propósito
Da de alta un insumo nuevo en el consultorio del dentista (con stock inicial
y mínimo opcional), evita duplicados por nombre y refresca la planilla. Sin
él, el dentista no podría cargar por WhatsApp un insumo que no está en la
base (decisión 36, paso 47 de `today's plan/control-de-stock.md`).

## Quién lo llama
| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|
| Stock (`p3z8kXAtFMURi26C`) | `Call 'Agregar insumo'` (nota 10) | toolWorkflow |

## Entrada (trigger)
- Trigger `When Executed by Another Workflow` (ID
  `25f49d66-281e-4027-bb77-b6fc1fdc4303`, v1.2), inputs: `dentista_id`
  (number), `nombre`, `unidad`, `stock_inicial` (number), `stock_minimo`
  (sin tipo).
- Sin `pinData`. Ejemplo: `{ "dentista_id": 9, "nombre": "Implantes", "unidad": "unidad", "stock_inicial": 3, "stock_minimo": "2" }`.
- Lo llama un AI Agent: los `$fromAI` literales están en la nota 10 de
  `nodos/7-Stock/Stock/`.

## Nodos, en orden

### 1. When Executed by Another Workflow — `n8n-nodes-base.executeWorkflowTrigger` — ID `25f49d66-281e-4027-bb77-b6fc1fdc4303`
- **Qué hace**: recibe los 5 inputs.
- **Parámetros / query / expresiones**: `workflowInputs.values`:
  `dentista_id` (number), `nombre`, `unidad`, `stock_inicial` (number),
  `stock_minimo`.
- **Credencial**: N/A.
- **Manejo de errores**: N/A.

### 2. Agregar insumo a la base — `n8n-nodes-base.postgres` (v2.7) — ID `1946ea89-e08e-4825-8aa8-4364232696b5`
- **Qué hace**: en una sola sentencia busca el consultorio del dentista,
  comprueba si ya existe un insumo activo con ese nombre (sin tildes ni
  mayúsculas), lo inserta si no existe y el stock inicial es mayor o igual a
  0, registra un movimiento de alta si el stock inicial es mayor a 0, y
  devuelve un JSON con el resultado.
- **Parámetros / query / expresiones**:

```sql
WITH d AS (
  SELECT consultorio_id FROM clientes
  WHERE id = $1 AND rol = 'dentista' AND consultorio_id IS NOT NULL
),
existe AS (
  SELECT i.id, i.nombre FROM insumos i
  JOIN d ON d.consultorio_id = i.consultorio_id
  WHERE i.activo
    AND lower(unaccent(trim(i.nombre))) = lower(unaccent(trim($2)))
  LIMIT 1
),
ins AS (
  INSERT INTO insumos (consultorio_id, nombre, unidad_consumo, unidad_compra,
                       consumo_por_compra, stock_actual, stock_minimo)
  SELECT d.consultorio_id, trim($2), trim($3), trim($3), 1, $4::numeric,
         NULLIF(trim($5), '')::numeric
  FROM d
  WHERE NOT EXISTS (SELECT 1 FROM existe) AND $4::numeric >= 0
  RETURNING id, nombre, unidad_consumo, stock_actual, stock_minimo
),
mov AS (
  INSERT INTO movimientos_stock (insumo_id, tipo, cantidad, dentista_id, confirmado, nota)
  SELECT id, 'ajuste', stock_actual, $1, true, 'alta de insumo nuevo'
  FROM ins WHERE stock_actual > 0
  RETURNING id
)
SELECT json_build_object(
  'resultado', CASE WHEN NOT EXISTS (SELECT 1 FROM d) THEN 'sin_consultorio'
                    WHEN EXISTS (SELECT 1 FROM existe) THEN 'ya_existe'
                    WHEN EXISTS (SELECT 1 FROM ins) THEN 'ok'
                    ELSE 'error' END,
  'mensaje', COALESCE(
    (SELECT 'Insumo agregado: ' || nombre || ', ' || stock_actual::float8 || ' ' || unidad_consumo
            || COALESCE(', mínimo ' || stock_minimo::float8, '') || '.' FROM ins),
    (SELECT 'Ya existe un insumo cargado como ' || nombre || '.' FROM existe),
    CASE WHEN NOT EXISTS (SELECT 1 FROM d) THEN 'Tu usuario no tiene un consultorio asociado.' END,
    'No se pudo agregar el insumo.'),
  'consultorio_id', (SELECT consultorio_id FROM d),
  'insumo', (SELECT json_build_object('id', id::int, 'nombre', nombre,
             'stock_actual', stock_actual::float8, 'unidad', unidad_consumo,
             'stock_minimo', stock_minimo::float8) FROM ins),
  'movimientos', (SELECT count(*) FROM mov)::int
) AS resultado
```

  `queryReplacement`: `={{ [$json.dentista_id, $json.nombre, $json.unidad, $json.stock_inicial, $json.stock_minimo ?? ''] }}`
- **Credencial**: "Postgres account" (id `BxgCJtUlvqAcshZQ`).
- **Manejo de errores**: sin `alwaysOutputData`, sin `onError`. El `SELECT
  json_build_object(...)` siempre devuelve exactamente 1 fila: no hay caso
  de 0 filas.

### 3. Call 'Sincronizar pantalla de stock' — `n8n-nodes-base.executeWorkflow` (v1.3) — ID `58df249c-8709-4ddb-852d-b2f52f21a298`
- **Qué hace**: llama al workflow "Sincronizar pantalla de stock"
  (`Cycu3ROINJr965W0`) para refrescar la planilla de Google Sheets.
- **Parámetros / query / expresiones**: `workflowId` `Cycu3ROINJr965W0`
  (`mode: list`), `mappingMode: defineBelow`, `convertFieldsToString: true`,
  `matchingColumns: ["consultorio_id"]`. Input:
  `consultorio_id`: `={{ $json.resultado.consultorio_id ?? 1 }}`
- **Credencial**: N/A (las tiene el sub-workflow).
- **Manejo de errores**: `onError: continueRegularOutput` (si la planilla
  falla, el alta ya hecha igual se informa).
- **Sub-workflow invocado**: "Sincronizar pantalla de stock"
  (`Cycu3ROINJr965W0`); se documenta en el L10b.

### 4. Respuesta — `n8n-nodes-base.code` (v2, JS) — ID `cd233e26-2f3a-4112-a7b0-62106a9270b7`
- **Qué hace**: devuelve al agente el `resultado` del nodo 2 (no lo que
  devolvió la sincronización).
- **Parámetros / query / expresiones** (código completo):

```js
return [{ json: $('Agregar insumo a la base').first().json.resultado }];
```
- **Credencial**: N/A.
- **Manejo de errores**: N/A.

## Conexiones
`When Executed by Another Workflow` (Output 0) → `Agregar insumo a la base` (Output 0) → `Call 'Sincronizar pantalla de stock'` (Output 0) → `Respuesta`.

Total: 3 conexiones. Sin ramas.

## Salida
`{ resultado: 'ok' | 'ya_existe' | 'sin_consultorio' | 'error', mensaje: string, consultorio_id: number|null, insumo: { id, nombre, stock_actual, unidad, stock_minimo } | null, movimientos: number }`.
Siempre hay 1 ítem de salida.

## Notas / gotchas
- **`consultorio_id ?? 1`**: si la consulta no devuelve consultorio
  (`sin_consultorio`), la sincronización igual corre contra el consultorio 1.
  El consultorio 1 fijo es la decisión 24 de `today's plan/control-de-stock.md`
  (esta etapa es solo para el consultorio 1); relevante para el alcance
  multi-clínica (⚠️ a confirmar en "A confirmar con Dueño").
- **`unidad_compra` = `unidad_consumo` y `consumo_por_compra` = 1**: el alta
  no pide unidad de compra; el recuento con estados (`lleno`, `mitad`...) usa
  `consumo_por_compra`, así que para un insumo nuevo `lleno` vale 1.
- **Sin filtro `activo` al insertar**: no reactiva insumos inactivos con el
  mismo nombre; los ignora al buscar duplicados.
- **Zona horaria**: no compara fechas: no aplica.
- No escribe en `turnos`.

## Historial de cambios
- 2026-09-26 (`today's plan/control-de-stock.md`, paso 47): workflow creado
  (n8n `createdAt` 2026-09-26).
- 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
  2026-09-28T19:31:31.750Z).
