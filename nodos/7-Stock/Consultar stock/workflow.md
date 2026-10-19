# Workflow: Consultar stock

- **ID del workflow**: `BcSkTYcF7NFZAuyK`
- **Grupo**: `7-Stock`
- **Estado**: Productivo (activo)
- **`updatedAt` documentado**: 2026-09-28T19:36:21.306Z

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
- Ejemplo real (`pinData`): `{ "dentista_id": 9, "insumo_nombre": "" }`.
- Lo llama un AI Agent: la `description` de la tool y su
  `$fromAI('insumo_nombre', ``, 'string')` están literales en
  `nodos/7-Stock/Stock/05-call-consultar-stock.md`.

## Nodos, en orden

### 1. When Executed by Another Workflow — `n8n-nodes-base.executeWorkflowTrigger` — ID `e42ee142-e70b-44ce-b12c-15578b7965e3`
- **Qué hace**: recibe `dentista_id` e `insumo_nombre`.
- **Parámetros / query / expresiones**: `workflowInputs.values`:
  `dentista_id` (number), `insumo_nombre`.
- **Credencial**: N/A.
- **Manejo de errores**: N/A.

### 2. Consultar stock del consultorio — `n8n-nodes-base.postgres` (v2.7) — ID `33de8cd3-7e5c-45f5-b1d1-52f0cb102fc9`
- **Qué hace**: trae los insumos activos del consultorio del dentista; si el
  nombre buscado matchea alguno (sin tildes ni mayúsculas, `ILIKE`), devuelve
  solo esos con `coincide_nombre = true`; si no matchea ninguno, devuelve
  todos con `coincide_nombre = false`.
- **Parámetros / query / expresiones**: operación `executeQuery`.
- Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)

```sql
WITH base AS (
  SELECT i.id, i.nombre, i.unidad_consumo, i.stock_actual, i.consumo_diario_estimado,
         i.dias_alerta, i.es_critico, i.stock_minimo,
         CASE WHEN i.consumo_diario_estimado > 0
              THEN round(i.stock_actual / i.consumo_diario_estimado)
              ELSE NULL END AS dias_estimados_restantes
  FROM insumos i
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

  `queryReplacement`: `={{ [$json.dentista_id, $json.insumo_nombre ?? null] }}`
- **Credencial**: "Postgres account" (id `BxgCJtUlvqAcshZQ`).
- **Manejo de errores**: `alwaysOutputData: true` (sin `onError` ni
  reintentos). Con 0 filas (consultorio sin insumos, o dentista sin
  consultorio) manda `{}` al nodo siguiente.

### 3. Code in JavaScript — `n8n-nodes-base.code` (v2, JS) — ID `12d98e6b-21b6-45df-a594-f8a4689fb02b`
- **Qué hace**: arma la respuesta `{ cantidad, coincide_nombre, insumos }`
  descartando el ítem vacío que produce `alwaysOutputData`.
- **Parámetros / query / expresiones** (código completo):

```js
const rows = $input.all().map(i => i.json).filter(r => r && r.id);
const coincide_nombre = rows[0]?.coincide_nombre ?? true;
const insumos = rows.map(({ coincide_nombre, ...r }) => r);
return [{ json: { cantidad: insumos.length, coincide_nombre, insumos } }];
```
- **Credencial**: N/A.
- **Manejo de errores**: N/A.

## Conexiones
`When Executed by Another Workflow` (Output 0) → `Consultar stock del consultorio` (Output 0) → `Code in JavaScript`.

Total: 2 conexiones. Sin ramas (If/Switch).

## Salida
`{ cantidad: number, coincide_nombre: boolean, insumos: [ { id, nombre, unidad_consumo, stock_actual, consumo_diario_estimado, dias_alerta, es_critico, stock_minimo, dias_estimados_restantes } ] }`.

Con 0 filas: `{ cantidad: 0, coincide_nombre: true, insumos: [] }` — el Code
siempre devuelve un ítem explícito (no hay "sub-workflow sin respuesta"), y
el prompt lo interpreta como "no hay insumos cargados", no como error.

## Notas / gotchas
- **`alwaysOutputData` + Code con guarda**: el patrón está bien resuelto acá
  (el Code filtra por `r.id` y devuelve ítem explícito), ver sección 5 del
  plan de documentación.
- **Sin casts de tipo**: el `SELECT` no usa `::int` / `::float8`, así que
  `id`, `stock_actual`, `consumo_diario_estimado`, `stock_minimo` y
  `dias_estimados_restantes` llegan tal como los devuelve el driver
  (`bigint`/`numeric` como texto, según la regla de tipos del paso 32 de
  `today's plan/control-de-stock.md`). Otras queries del grupo sí castean.
  ⚠️ a confirmar con Dueño si el agente recibe números o textos (el tipo de
  columna no se leyó en esta sesión).
- **`stock_minimo` se devuelve pero la `description` de la tool no lo
  lista** (nota 05); el prompt v10 sí lo usa (pipeline 1, pasos 3 y 4).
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
