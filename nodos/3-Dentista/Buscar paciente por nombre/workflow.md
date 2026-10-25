# Workflow: Buscar paciente por nombre

- **ID del workflow**: `Tg36zktXWXiLjkjT`
- **Grupo**: `3-Dentista`
- **Estado**: Productivo
- **`updatedAt` documentado**: 2026-09-07T02:29:16.467Z

## Propósito

Busca pacientes por coincidencia parcial de nombre (ignorando tildes y
mayúsculas), para que "Asesor dentista" pueda resolver el `cliente_id` de un
paciente cuando el dentista solo le da el nombre — paso obligatorio antes de
agendar un turno nuevo (pipeline 6).

## Quién lo llama

| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|
| Asesor dentista (`ATCmt3cnHKezcwZw`) | `Call 'Buscar paciente por nombre'` | toolWorkflow |

## Entrada (trigger)

- `nombre_buscado` (string) — texto que dio el dentista.
- Lo llama un AI Agent (Asesor dentista) como tool; el `$fromAI` y la
  descripción están documentados en
  `nodos/3-Dentista/Asesor dentista/13-call-buscar-paciente-por-nombre.md`.

## Nodos, en orden

### 1. When Executed by Another Workflow — `Execute Workflow Trigger` (`n8n-nodes-base.executeWorkflowTrigger`, v1.2) — ID `9c21b8a0-b049-4bc5-ac88-2fdf7d468888`
- **Qué hace**: punto de entrada. Recibe `nombre_buscado`.
- **Parámetros / query / expresiones**: `workflowInputs.values`:
  `nombre_buscado` (string, sin tipo explícito — string por defecto).
- **Credencial**: N/A
- **Manejo de errores**: N/A

### 2. Execute a SQL query — `Postgres` (`n8n-nodes-base.postgres`, v2.6) — ID `53d367cd-23fd-4d35-8d08-a42dc3da52eb`
- **Qué hace**: busca en `clientes` (`rol = 'cliente'`, es decir pacientes,
  no dentistas) por coincidencia parcial de `nombre` o `nombre_completo`,
  sin distinguir tildes ni mayúsculas, más la fecha de la última consulta de
  cada uno.
- **Parámetros / query / expresiones**:
- Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  ```sql
  SELECT c.id, c.nombre, c.nombre_completo, c.numero,
         (SELECT t.fecha FROM turnos t
          WHERE t.cliente_id = c.id
          ORDER BY t.fecha DESC LIMIT 1) AS ultima_fecha
  FROM clientes c
  WHERE c.rol = 'cliente'
    AND (unaccent(c.nombre) ILIKE unaccent('%' || $1 || '%')
     OR  unaccent(c.nombre_completo) ILIKE unaccent('%' || $1 || '%'))
  ```
  Query Replacement: `={{ [$json.nombre_buscado] }}`.
- **Credencial**: `Postgres account` (id `BxgCJtUlvqAcshZQ`)
- **Manejo de errores**: `alwaysOutputData: true`.

### 3. Code in JavaScript — `Code` (`n8n-nodes-base.code`, v2, modo por defecto) — ID `5dde8ba2-4460-4223-8553-8cf1726edbce`
- **Qué hace**: cuenta las coincidencias reales (filtra ítems sin `id`) y
  arma la respuesta con `cantidad` y `encontrados`.
- **Parámetros / query / expresiones** (código completo, 2 líneas):
  ```javascript
  const rows = $input.all().map(i => i.json).filter(r => r && r.id);
  return [{ json: { cantidad: rows.length, encontrados: rows } }];
  ```
- **Credencial**: N/A
- **Manejo de errores**: N/A.

## Conexiones

`When Executed by Another Workflow` → `Execute a SQL query` → `Code in
JavaScript`.

## Salida

`{ cantidad: number, encontrados: [{ id, nombre, nombre_completo, numero,
ultima_fecha }, ...] }` — `cantidad: 0` (lista vacía) es la respuesta normal
cuando no hay ningún paciente con ese nombre, no un error (reforzado en el
`systemMessage` de "Asesor dentista", pipeline 6 paso 2).

## Notas / gotchas

- **`numero` viaja en la respuesta sin redactar**: el campo `c.numero`
  (teléfono del paciente) sale directo en `encontrados`, aunque el
  `systemMessage` no le pide al modelo que lo muestre — no se probó si el
  modelo lo cita alguna vez al dentista. `⚠️ a confirmar con Dueño` si esto
  es un riesgo a mitigar (ver "A confirmar con Dueño").
- **Requiere la extensión `unaccent` de Postgres** habilitada en la base —
  no se verificó en este lote si está confirmada (`get_advisors`/
  `list_extensions` del MCP de Supabase, fuera de alcance de este lote que
  usa solo el MCP de n8n).
- `rol = 'cliente'` en el `WHERE` es lo que evita que la búsqueda traiga
  dentistas (que también viven en la tabla `clientes`, con `rol =
  'dentista'`).

## Historial de cambios

- 2026-08-14: workflow creado.
- 2026-09-06 (`Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`, "v12"): 2 fixes
  aplicados al sub-workflow (no detallados en el plan más allá de "fixes
  1-2", referidos desde el changelog del prompt) — sin más detalle
  disponible en el repo sobre qué cambió puntualmente.
- 2026-09-07: revisado sin más cambios (`updatedAt` documentado).
- 2026-09-24 (L5): nota nueva (`workflow.md`, simple — 3 nodos, sin ramas),
  escrita contra n8n (updatedAt 2026-09-07T02:29:16.467Z). No tenía notas
  previas en `Archivo/` ni movidas por el L0.
