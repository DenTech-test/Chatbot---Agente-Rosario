# Workflow: Registrar cierre de día

- **ID del workflow**: `fsXcGxrDrZO6IbQS`
- **Grupo**: `7-Stock`
- **Estado**: Productivo (activo)
- **`updatedAt` documentado**: 2026-10-08T01:51:09.907Z

## Propósito
Cierra los turnos terminados y sin marcar de un dentista: los pasa a
`atendido` o `ausente`, descuenta de `insumos` lo consumido según la receta
(con ajustes por turno que reemplazan la cantidad de la receta), registra los
movimientos y refresca la planilla. Sin él, el stock no bajaría
automáticamente con los turnos ni el dentista podría corregir por WhatsApp.

## Quién lo llama
| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|
| Stock (`p3z8kXAtFMURi26C`) | `Call 'Registrar cierre de día'` (nota 08) | toolWorkflow |
| Barrido de turnos sin confirmar (`E4G8z2LvH7jl2XnI`) | `Call 'Registrar cierre de día'` (nota 4 de su `workflow.md`) | Execute Workflow |

El barrido (cron de las 06:00) lo llama con `confirmado = false` y sin
ausentes, ajustes ni `turno_ids` (verificado en el L10c).

## Entrada (trigger)
- Trigger `When Executed by Another Workflow` (ID
  `0a597fb7-6c3c-4504-89b3-671edb2b92e1`, v1.2), inputs: `dentista_id`
  (number), `ausentes` (array), `ajustes` (array), `confirmado` (boolean),
  `turno_ids` (array).
- Ejemplo real (`pinData`):
  `{ "dentista_id": 9, "ausentes": [999], "ajustes": [{ "turno_id": 99, "insumo_id": 9999, "cantidad": 2 }], "confirmado": false }`
  (sin `turno_ids`).
- Lo llama un AI Agent: `description` y `$fromAI` literales en la nota 08 de
  `nodos/7-Stock/Stock/`.

## Nodos, en orden

### 1. When Executed by Another Workflow — `n8n-nodes-base.executeWorkflowTrigger` — ID `0a597fb7-6c3c-4504-89b3-671edb2b92e1`
- **Qué hace**: recibe los 5 inputs.
- **Parámetros / query / expresiones**: `workflowInputs.values`: los 5 de
  arriba con sus tipos.
- **Credencial**: N/A.
- **Manejo de errores**: N/A.

### 2. Registrar cierre — `n8n-nodes-base.postgres` (v2.7) — ID `eec000b5-c86f-430d-8209-e8ad8a1a2342`
- **Qué hace**: en una sola sentencia actualiza `turnos` (pendientes del
  dentista, `confirmado`, últimos 3 días, ya terminados; ausentes o
  atendidos según `$2`; acotado por `turno_ids`/`ausentes` si vienen),
  calcula el consumo (receta más ajustes), inserta `movimientos_stock` de
  tipo `consumo`, actualiza `insumos.stock_actual` y devuelve un JSON con
  conteos. Completa `modificado_por` según la confirmación recibida.
- **Parámetros / query / expresiones**:

```sql
WITH d AS (
  SELECT consultorio_id FROM clientes WHERE id = $1::bigint
),
cerrados AS (
  UPDATE turnos t
  SET estado = CASE
        WHEN t.id IN (SELECT x::bigint FROM jsonb_array_elements_text($2::jsonb) x)
        THEN 'ausente' ELSE 'atendido' END,
      modificado_por = CASE WHEN $4::boolean THEN 'dentista' ELSE 'sistema' END,
      updated_at = now()
  WHERE t.dentista_id = $1::bigint
    AND t.estado = 'confirmado'
    AND t.fecha >= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date - 3
    AND (t.fecha + t.hora_fin) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')
    AND (
               jsonb_array_length($5::jsonb) = 0
               OR t.id IN (SELECT x::bigint FROM jsonb_array_elements_text($5::jsonb) x)
               OR t.id IN (SELECT x::bigint FROM jsonb_array_elements_text($2::jsonb) x)
    )
  RETURNING t.id, t.tratamiento_id, t.estado
),
aj AS (
  SELECT (a->>'turno_id')::bigint AS turno_id,
         (a->>'insumo_id')::bigint AS insumo_id,
         (a->>'cantidad')::numeric AS cantidad
  FROM jsonb_array_elements($3::jsonb) a
),
receta AS (
  SELECT c.id AS turno_id, rc.insumo_id, sum(rc.cantidad) AS cantidad
  FROM cerrados c
  JOIN d ON true
  JOIN recetas_consumo rc ON rc.consultorio_id = d.consultorio_id
       AND (rc.tratamiento_id IS NULL OR rc.tratamiento_id = c.tratamiento_id)
  WHERE c.estado = 'atendido'
  GROUP BY c.id, rc.insumo_id
),
aj_ok AS (
  SELECT aj.* FROM aj
  JOIN cerrados c ON c.id = aj.turno_id AND c.estado = 'atendido'
),
consumo AS (
  SELECT COALESCE(r.turno_id, a.turno_id) AS turno_id,
         COALESCE(r.insumo_id, a.insumo_id) AS insumo_id,
         COALESCE(a.cantidad, r.cantidad) AS cantidad
  FROM receta r
  FULL JOIN aj_ok a ON a.turno_id = r.turno_id AND a.insumo_id = r.insumo_id
),
validos AS (
  SELECT c.turno_id, c.insumo_id, c.cantidad
  FROM consumo c
  JOIN insumos i ON i.id = c.insumo_id
  JOIN d ON d.consultorio_id = i.consultorio_id
  WHERE i.activo AND c.cantidad > 0
),
mov AS (
  INSERT INTO movimientos_stock (insumo_id, tipo, cantidad, turno_id, dentista_id, confirmado, nota)
  SELECT insumo_id, 'consumo', -cantidad, turno_id, $1::bigint, $4::boolean,
         CASE WHEN $4::boolean THEN NULL ELSE 'Descuento sin confirmar (barrido)' END
  FROM validos
  RETURNING insumo_id, cantidad
),
stock AS (
  UPDATE insumos i
  SET stock_actual = i.stock_actual + s.delta, updated_at = now()
  FROM (SELECT insumo_id, sum(cantidad) AS delta FROM mov GROUP BY insumo_id) s
  WHERE i.id = s.insumo_id
  RETURNING i.id, i.nombre, i.stock_actual, i.unidad_consumo
)
SELECT jsonb_build_object(
  'atendidos', (SELECT count(*) FROM cerrados WHERE estado = 'atendido')::int,
  'ausentes', (SELECT count(*) FROM cerrados WHERE estado = 'ausente')::int,
  'movimientos', (SELECT count(*) FROM mov)::int,
  'insumos_afectados', COALESCE((SELECT jsonb_agg(jsonb_build_object('insumo_id', id, 'nombre', nombre, 'stock_actual', stock_actual::float8, 'unidad', unidad_consumo) ORDER BY id) FROM stock), '[]'::jsonb),
  'ausentes_no_encontrados', COALESCE((SELECT jsonb_agg(x::bigint) FROM jsonb_array_elements_text($2::jsonb) x WHERE x::bigint NOT IN (SELECT id FROM cerrados)), '[]'::jsonb),
  'turno_ids_no_encontrados', COALESCE((SELECT jsonb_agg(x::bigint) FROM jsonb_array_elements_text($5::jsonb) x WHERE x::bigint NOT IN (SELECT id FROM cerrados)), '[]'::jsonb),
  'ajustes_ignorados', (SELECT count(*) FROM aj WHERE NOT EXISTS (SELECT 1 FROM validos v WHERE v.turno_id = aj.turno_id AND v.insumo_id = aj.insumo_id))::int
) AS resultado
```

  `queryReplacement`: `={{ [$json.dentista_id, JSON.stringify($json.ausentes ?? []), JSON.stringify($json.ajustes ?? []), $json.confirmado ?? true, JSON.stringify($json.turno_ids ?? [])] }}`
- **Credencial**: "Postgres account" (id `BxgCJtUlvqAcshZQ`).
- **Manejo de errores**: `alwaysOutputData: true`. El `SELECT
  jsonb_build_object(...)` siempre devuelve 1 fila (con ceros si no había
  nada).

### 3. Call 'Sincronizar pantalla de stock' — `n8n-nodes-base.executeWorkflow` (v1.3) — ID `bb01d166-387f-40ee-87bf-ad5034fd6dc5`
- **Qué hace**: refresca la planilla de stock después del cierre.
- **Parámetros / query / expresiones**: `workflowId` `Cycu3ROINJr965W0`
  (`mode: list`), `mappingMode: defineBelow`, `convertFieldsToString: true`,
  `matchingColumns: ["consultorio_id"]`. Input: `consultorio_id`: `1`
  (valor fijo, no expresión).
- **Credencial**: N/A.
- **Manejo de errores**: `onError: continueRegularOutput`.
- **Sub-workflow invocado**: "Sincronizar pantalla de stock"
  (`Cycu3ROINJr965W0`), documentado en el L10b.

### 4. Armar respuesta — `n8n-nodes-base.code` (v2, JS) — ID `40abb494-cb95-4f91-b09c-d5c07d268030`
- **Qué hace**: valida `dentista_id`, valida que la query devolvió
  `atendidos` y arma el resultado (`sin_pendientes` si no se cerró ningún
  turno).
- **Parámetros / query / expresiones** (código completo):

```js
const t = $('When Executed by Another Workflow').first().json;
if (!t.dentista_id) {
  return [{ json: { resultado: 'error', mensaje: 'Falta dentista_id' } }];
}

const r = $('Registrar cierre').first().json.resultado;
if (!r || r.atendidos === undefined) {
  return [{ json: { resultado: 'error', mensaje: 'No se pudo registrar el cierre' } }];
}

const cerrados = r.atendidos + r.ausentes;
return [{ json: {
  resultado: cerrados === 0 ? 'sin_pendientes' : 'ok',
  ...r
} }];
```
- **Credencial**: N/A.
- **Manejo de errores**: N/A.

## Conexiones
`When Executed by Another Workflow` (Output 0) → `Registrar cierre` (Output 0) → `Call 'Sincronizar pantalla de stock'` (Output 0) → `Armar respuesta`.

Total: 3 conexiones. Sin ramas. (`Armar respuesta` tiene su salida sin destino: es el último nodo.)

## Salida
`{ resultado: 'ok' | 'sin_pendientes' | 'error', atendidos, ausentes, movimientos, insumos_afectados: [{ insumo_id, nombre, stock_actual, unidad }], ausentes_no_encontrados: [], turno_ids_no_encontrados: [], ajustes_ignorados }`
(o `{ resultado: 'error', mensaje }`). Siempre 1 ítem.

## Notas / gotchas
- `modificado_por = CASE WHEN $4::boolean THEN 'dentista' ELSE 'sistema' END`: la confirmación (`confirmado = true`) corresponde al dentista; el barrido (`false`) es una acción automática del sistema.
- **Zona horaria**: usa `AT TIME ZONE 'America/Argentina/Buenos_Aires'` en
  las dos comparaciones de fecha/hora; `now()` solo en `updated_at`. Cumple
  la regla.
- **Idempotente**: el `UPDATE` solo toca turnos en `confirmado`; una segunda
  llamada no encuentra pendientes y no descuenta dos veces.
- **`consultorio_id` fijo en 1** en `Call 'Sincronizar pantalla de stock'`
  (decisión 24: esta etapa es solo para el consultorio 1). Con otro
  consultorio la planilla que se refresca sería la del 1 (⚠️ a confirmar con
  Dueño, alcance multi-clínica).
- **`alwaysOutputData` + Code con guarda**: bien resuelto (guarda por `!r`).
- Los `insumo_id` de `ajustes` se validan contra el consultorio del dentista
  (`validos` cruza con `d.consultorio_id`); los inválidos cuentan en
  `ajustes_ignorados`.
- Mensajes en `mensajes_historial`: no los escribe este workflow.

## Historial de cambios
- 2026-09-20 (`today's plan/control-de-stock.md`, paso 34): workflow creado
  (n8n `createdAt` 2026-09-20).
- 2026-09-22: última modificación en n8n (updatedAt
  2026-09-22T16:45:26.095Z); ya incluye `turno_ids` y
  `turno_ids_no_encontrados`.
- 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
  2026-09-22T16:45:26.095Z).
- 2026-09-28 (L10c): agregado el llamador "Barrido de turnos sin confirmar" a "Quién lo llama".
- 2026-10-08: escritura de `modificado_por` y motivo documentados contra la versión publicada.
