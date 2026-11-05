# Workflow: Consultar stock

- **ID del workflow**: `BcSkTYcF7NFZAuyK`
- **Grupo**: `7-Stock`
- **Estado**: Productivo (activo)
- **`updatedAt` documentado**: 2026-11-03T23:16:09.033Z

## Propósito
Devuelve el stock de insumos del consultorio del dentista que escribe: los
que coinciden con un nombre o, si el nombre no coincide con ninguno (o viene
vacío), el listado completo. Sin él, el agente de Stock no tendría de dónde
sacar cantidades ni `insumo_id`, y la regla dura del prompt le prohíbe
inventarlos.

## Quién lo llama
| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|
| Stock (`p3z8kXAtFMURi26C`) | `Call 'Consultar stock'` (nota 05) | toolWorkflow |

## Entrada (trigger)
- Trigger `When Executed by Another Workflow` (ID
  `e42ee142-e70b-44ce-b12c-15578b7965e3`, `executeWorkflowTrigger` v1.2),
  inputs declarados: `dentista_id` (number) e `insumo_nombre` (sin tipo).
- Ejemplo de entrada: `{ "dentista_id": 9, "insumo_nombre": "" }`.
- Lo llama un AI Agent: la `description` de la tool y su
  `$fromAI('insumo_nombre', ``, 'string')` están literales en
  `nodos/7-Stock/Stock/05-call-consultar-stock.md`.

## Nodos, en orden

### 1. When Executed by Another Workflow — `n8n-nodes-base.executeWorkflowTrigger` (v1.2) — ID `e42ee142-e70b-44ce-b12c-15578b7965e3`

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
        "name": "insumo_nombre"
      }
    ]
  }
}
```

- **Credencial**: N/A.
- **Manejo de errores**: N/A: comportamiento por defecto; un error detiene el workflow.

### 2. Consultar stock del consultorio — `n8n-nodes-base.postgres` (v2.7) — ID `33de8cd3-7e5c-45f5-b1d1-52f0cb102fc9`

- **Qué hace**: Consulta insumos activos con tipos numéricos explícitos, estado de compra y consumo por envase; filtra por nombre o devuelve la lista completa.

`query` literal:

```sql
WITH base AS (
  SELECT i.id::int AS id, i.nombre, i.unidad_consumo,
         i.stock_actual::float8 AS stock_actual,
         i.consumo_diario_estimado::float8 AS consumo_diario_estimado,
         i.dias_alerta::int AS dias_alerta, i.es_critico,
         i.stock_minimo::float8 AS stock_minimo,
         i.consumo_por_compra::float8 AS consumo_por_compra,
         CASE WHEN e.consumo_diario > 0
              THEN floor(i.stock_actual / e.consumo_diario)::int
              ELSE NULL END AS dias_estimados_restantes,
         e.estado
  FROM insumos i
  LEFT JOIN estado_compra_insumos e ON e.insumo_id = i.id
  WHERE i.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1)
    AND i.activo
), filtrado AS (
  SELECT * FROM base
  WHERE $2::text IS NULL OR unaccent(nombre) ILIKE unaccent('%' || $2 || '%')
)
SELECT *, true AS coincide_nombre FROM filtrado
UNION ALL
SELECT *, false AS coincide_nombre FROM base
WHERE NOT EXISTS (SELECT 1 FROM filtrado)
ORDER BY nombre
```

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$json.dentista_id, $json.insumo_nombre ?? null] }}"
  }
}
```

- **Credencial**: "Postgres account" (id `BxgCJtUlvqAcshZQ`, `postgres`).
- **Manejo de errores**: `retryOnFail: true`, `maxTries: 3`, `waitBetweenTries: 3000`, `alwaysOutputData: true`

### 3. Code in JavaScript — `n8n-nodes-base.code` (v2) — ID `12d98e6b-21b6-45df-a594-f8a4689fb02b`

- **Qué hace**: Descarta el ítem vacío y arma cantidad, coincide_nombre e insumos.

`jsCode` literal:

```js
const rows = $input.all().map(i => i.json).filter(r => r && r.id);
const coincide_nombre = rows[0]?.coincide_nombre ?? true;
const insumos = rows.map(({ coincide_nombre, ...r }) => r);
return [{ json: { cantidad: insumos.length, coincide_nombre, insumos } }];
```

- **Credencial**: N/A.
- **Manejo de errores**: N/A: comportamiento por defecto; un error detiene el workflow.

## Conexiones

`When Executed by Another Workflow` (main, salida 0) → `Consultar stock del consultorio` (entrada 0).

`Consultar stock del consultorio` (main, salida 0) → `Code in JavaScript` (entrada 0).

## Salida
`{ cantidad: number, coincide_nombre: boolean, insumos: [ { id, nombre, unidad_consumo, stock_actual, consumo_diario_estimado, dias_alerta, es_critico, stock_minimo, consumo_por_compra, dias_estimados_restantes, estado } ] }`.

Con 0 filas: `{ cantidad: 0, coincide_nombre: true, insumos: [] }` — el Code
siempre devuelve un ítem explícito (no hay "sub-workflow sin respuesta"), y
el prompt lo interpreta como "no hay insumos cargados", no como error.

## Notas / gotchas
- **`alwaysOutputData` + Code con guarda**: el patrón está bien resuelto acá
  (el Code filtra por `r.id` y devuelve ítem explícito), ver sección 5 del
  plan de documentación.
- **Números tipados**: `id`, `dias_alerta` y días restantes usan `::int`; los saldos y consumos usan `::float8`, incluidos `stock_minimo` y `consumo_por_compra`. Los NULL se conservan.
- **Misma fuente que la planilla**: `estado_compra_insumos` aporta `consumo_diario` y `estado`; los días usan `floor(stock_actual / consumo_diario)`, no `round`.
- **Estado y consumo por compra**: el agente recibe `estado` y `consumo_por_compra`; la descripción de la tool todavía no enumera `consumo_por_compra` ni `stock_minimo`, pero ambos están en la salida.
- **Aislamiento por consultorio**: filtra por
  `consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1)`,
  no acepta un `consultorio_id` desde afuera.
- **Zona horaria**: no compara fechas ni usa `now()`: no aplica.
- No escribe en `turnos` (`modificado_por`: no aplica).

## Historial de cambios
- 2026-09-15 (`today's plan/control-de-stock.md`): workflow creado (n8n
  `createdAt` 2026-09-15).
- 2026-09-23 (paso 34d, decisión 35): si el nombre no coincide, devuelve el
  listado completo con `coincide_nombre: false`.
- 2026-09-23 (paso 47): suma `stock_minimo` al `SELECT` (punto 4 del diseño
  del paso 47).
- 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
  2026-09-28T19:36:21.306Z).

- 2026-11-03: Partes 1 y 2 y Ronda 1 documentadas contra publicado = borrador; SQL y código completos, salida y casos vacíos actualizados.
