# Workflow: Generar lista de compras

- **ID del workflow**: `01UuCF3kex78L22W`
- **Grupo**: `7-Stock`
- **Estado**: Productivo (`active: true`, sub-workflow sin trigger propio)
- **`updatedAt` documentado**: 2026-10-02T20:59:44.271Z

## Propósito
Calcula qué hay que comprar para un consultorio y deja las listas de compra
armadas en la base, una por proveedor (más una sin proveedor). Antes vence las
listas pendientes anteriores. Solo genera: el envío por WhatsApp y la
confirmación son el paso 42 de `today's plan/control-de-stock.md`, todavía sin
diseñar. Sin él, el cron `Generar lista de compra` no tendría qué llamar.

## Quién lo llama
| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|
| Generar lista de compra (`Ih33GYNAknuIGfEu`) | `Call 'Generar lista de compras'` (nota 3 de su `workflow.md`) | Execute Workflow |

También se corre a mano (Dueño lo ejecutó suelto con `consultorio_id = 1`).

## Entrada (trigger)
- Trigger `When Executed by Another Workflow` (ID
  `4eab4c1e-c976-46c2-836b-60dc3f046293`, v1.2), input `consultorio_id`
  (number).
- `pinData`: `{ "consultorio_id": 1 }`.

## Nodos, en orden

### 1. When Executed by Another Workflow — `n8n-nodes-base.executeWorkflowTrigger` (v1.2) — ID `4eab4c1e-c976-46c2-836b-60dc3f046293`
- **Qué hace**: recibe el `consultorio_id`.
- **Parámetros / query / expresiones**: `workflowInputs.values`:
  `consultorio_id` (number).
- **Credencial**: N/A.
- **Manejo de errores**: N/A.

### 2. Execute a SQL query — `n8n-nodes-base.postgres` (v2.7) — ID `1bc1f309-0876-45bc-9568-bd6109801ce4`
- **Qué hace**: en una sola sentencia vence las listas pendientes, calcula la
  cantidad sugerida de cada insumo activo, crea una lista por proveedor y sus
  ítems, y devuelve un JSON con lo generado.
- **Parámetros / query / expresiones**:

```sql
WITH co AS (
  SELECT id, proxima_compra, dias_entre_compras, dias_colchon_compra,
         (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date AS hoy
  FROM consultorios
  WHERE id = $1 AND proxima_compra IS NOT NULL AND dias_entre_compras IS NOT NULL
),
vencidas AS (
  UPDATE listas_compra l SET estado = 'vencida'
  FROM co
  WHERE l.consultorio_id = co.id AND l.estado = 'pendiente'
  RETURNING l.id
),
calculo AS (
  SELECT i.id AS insumo_id, i.nombre, i.unidad_compra, i.proveedor_id,
    GREATEST(
      CASE
        WHEN c.consumo_diario IS NULL OR c.consumo_diario = 0 THEN
          CASE WHEN i.stock_actual <= 0 THEN 1 ELSE 0 END
        ELSE GREATEST(0, ceil(
          (c.consumo_diario * (co.dias_entre_compras + co.dias_colchon_compra)
           - GREATEST(0, i.stock_actual - c.consumo_diario * GREATEST(0, co.proxima_compra - co.hoy)))
          / i.consumo_por_compra))
      END,
      CASE WHEN i.stock_minimo IS NOT NULL
           THEN ceil(GREATEST(0, i.stock_minimo - i.stock_actual + 1) / i.consumo_por_compra)
           ELSE 0 END
    ) AS cantidad_sugerida
  FROM insumos i
  CROSS JOIN co
  LEFT JOIN consumo_diario_insumos c ON c.insumo_id = i.id
  WHERE i.consultorio_id = co.id AND i.activo
),
a_comprar AS (
  SELECT * FROM calculo WHERE cantidad_sugerida > 0
),
listas AS (
  INSERT INTO listas_compra (consultorio_id, proveedor_id, motivo)
  SELECT DISTINCT co.id, a.proveedor_id, 'programada'
  FROM a_comprar a CROSS JOIN co
  WHERE (SELECT count(*) FROM vencidas) >= 0
  RETURNING id, proveedor_id
),
items AS (
  INSERT INTO listas_compra_items (lista_id, insumo_id, cantidad_sugerida)
  SELECT l.id, a.insumo_id, a.cantidad_sugerida
  FROM a_comprar a
  JOIN listas l ON l.proveedor_id IS NOT DISTINCT FROM a.proveedor_id
  RETURNING lista_id, insumo_id, cantidad_sugerida
)
SELECT json_build_object(
  'listas_vencidas', (SELECT count(*) FROM vencidas)::int,
  'listas', COALESCE((
    SELECT json_agg(json_build_object(
      'lista_id', l.id::int,
      'proveedor', COALESCE(p.nombre, 'Sin proveedor'),
      'items', (SELECT json_agg(json_build_object(
                  'insumo', a.nombre,
                  'cantidad', it.cantidad_sugerida::float8,
                  'unidad', a.unidad_compra) ORDER BY a.nombre)
                FROM items it JOIN a_comprar a ON a.insumo_id = it.insumo_id
                WHERE it.lista_id = l.id)
    ) ORDER BY p.nombre NULLS LAST)
    FROM listas l LEFT JOIN proveedores p ON p.id = l.proveedor_id
  ), '[]'::json)
) AS resultado
```

  `queryReplacement`: `={{ [$json.consultorio_id] }}`
- **Credencial**: "Postgres account" (id `BxgCJtUlvqAcshZQ`).
- **Manejo de errores**: sin `alwaysOutputData`, sin `onError`. El `SELECT`
  final es un agregado y devuelve **siempre exactamente 1 fila**: aunque no
  haya nada que comprar (`listas: []`) o el consultorio no tenga
  `proxima_compra` / `dias_entre_compras` (CTE `co` con 0 filas), responde
  `{"listas_vencidas": 0, "listas": []}`. No hay caso de 0 filas.

## Conexiones
`When Executed by Another Workflow` (Output 0) → `Execute a SQL query` (Output 0).

Total: 1 conexión. Sin ramas.

## Salida
`{ resultado: { listas_vencidas: number, listas: [ { lista_id: number,
proveedor: string, items: [ { insumo, cantidad: number, unidad } ] } ] } }`.
Siempre hay 1 ítem. Sin nada que comprar: `{ listas_vencidas: 0, listas: [] }`.

## Notas / gotchas
- **Fórmula (decisión 22)**: se compra lo que falta para cubrir
  `dias_entre_compras + dias_colchon_compra` menos el stock que quedará al
  llegar la compra (`stock − consumo × días hasta la compra`), en unidad de
  compra y redondeado hacia arriba. Un insumo sin consumo calculable entra con
  1 unidad solo si está en 0.
- **Stock mínimo (paso 47)**: además, `GREATEST` con `ceil((stock_minimo −
  stock_actual + 1) / consumo_por_compra)`. El `+ 1` (corregido el 2026-09-26)
  es para que al comprar quede por encima del mínimo y no otra vez justo en el
  límite.
- **`WHERE (SELECT count(*) FROM vencidas) >= 0`**: obliga a Postgres a
  ejecutar el `UPDATE` antes del `INSERT`; sin eso, el orden de los CTE que
  escriben no está garantizado y el `INSERT` podría chocar con el índice único
  `listas_una_pendiente_uq` (una pendiente por proveedor).
- **Corrida repetida**: cada corrida vence las listas pendientes anteriores y
  crea nuevas con los números de hoy.
- **Datos reales**: con `proxima_compra` y `dias_entre_compras` en `NULL` (hoy,
  consultorio 1) no genera nada. El retest con un día de compra real depende
  del paso a datos reales.
- **Sin `alwaysOutputData` ni Code node**: no lo necesita (el agregado siempre
  devuelve una fila); el patrón "sub-workflow sin respuesta" no puede pasar.
- **Zona horaria**: correcta, `hoy` usa
  `AT TIME ZONE 'America/Argentina/Buenos_Aires'`.
- **Regla de tipos**: `id` y `cantidad` salen `::int` / `::float8`.
- **Escribe en `listas_compra` y `listas_compra_items`**, no en `turnos`.
- **Pendiente del paso 42**: al confirmar una compra debería correrse
  `proxima_compra = proxima_compra + dias_entre_compras`; y hay que decidir
  qué pasa si nadie confirma (si `proxima_compra` queda en el pasado, el cron
  no vuelve a generar listas).

## Historial de cambios
- 2026-09-23 (`today's plan/control-de-stock.md`, paso 41): workflow creado
  (en el diseño se llamaba `Generar lista de compra`) y probado con datos
  sintéticos.
- 2026-09-26 (paso 47): regla del stock mínimo con `+ 1`.
- 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
  2026-09-28T22:22:27.301Z).
- 2026-11-05: solo se actualiza el `updatedAt` (2026-10-02, misma hora que otros
  workflows: parece un cambio masivo). Nodos y SQL coincidían con esta nota
  (revisado el 04/11, tanda 4 de stock).
