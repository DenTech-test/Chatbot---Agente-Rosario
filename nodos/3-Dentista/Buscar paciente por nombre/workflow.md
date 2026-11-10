# Workflow: Buscar paciente por nombre

- **ID del workflow**: `Tg36zktXWXiLjkjT`
- **Grupo**: `3-Dentista`
- **Estado**: Productivo
- **`updatedAt` documentado**: 2026-10-31T23:49:55.122Z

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
  SELECT c.id::int AS id, c.nombre, c.nombre_completo, c.numero,
         (SELECT t.fecha FROM turnos t
          WHERE t.cliente_id = c.id
          ORDER BY t.fecha DESC LIMIT 1) AS ultima_fecha
  FROM clientes c
  CROSS JOIN LATERAL (
    SELECT replace(replace(replace(btrim(coalesce($1, '')), '\', '\\'), '%', '\%'), '_', '\_') AS patron,
           length(regexp_replace(coalesce($1, ''), '[^[:alpha:]]', '', 'g')) AS letras
  ) b
  WHERE c.rol = 'cliente'
    AND b.letras >= 2
    AND (unaccent(c.nombre) ILIKE unaccent('%' || b.patron || '%')
     OR  unaccent(c.nombre_completo) ILIKE unaccent('%' || b.patron || '%'))
  ORDER BY ultima_fecha DESC NULLS LAST, c.nombre
  LIMIT 11
  ```
  Query Replacement: `={{ [$json.nombre_buscado] }}`.
- **Credencial**: `Postgres account` (id `BxgCJtUlvqAcshZQ`)
- **Manejo de errores**: `alwaysOutputData: true`.

### 3. Code in JavaScript — `Code` (`n8n-nodes-base.code`, v2, modo por defecto) — ID `5dde8ba2-4460-4223-8553-8cf1726edbce`
- **Qué hace**: cuenta las coincidencias reales (filtra ítems sin `id`) y
  arma la respuesta con `cantidad`, `encontrados` y `hay_mas`; rechaza búsquedas con menos de dos letras.
- **Parámetros / query / expresiones** (código completo):
  ```javascript
  const buscado = String($('When Executed by Another Workflow').first().json.nombre_buscado ?? '').trim();
  if ((buscado.match(/\p{L}/gu) || []).length < 2) {
    return [{ json: { cantidad: 0, encontrados: [], motivo: 'nombre_muy_corto',
      mensaje: 'Necesito al menos el nombre del paciente para buscarlo.' } }];
  }
  const rows = $input.all().map(i => i.json).filter(r => r && r.id);
  const hayMas = rows.length > 10;
  const encontrados = rows.slice(0, 10);
  const out = { cantidad: encontrados.length, encontrados, hay_mas: hayMas };
  if (hayMas) out.mensaje = 'Hay más de 10 pacientes con ese nombre: pedile nombre y apellido para achicar la búsqueda.';
  return [{ json: out }];
  ```
- **Credencial**: N/A
- **Manejo de errores**: N/A.

## Conexiones

`When Executed by Another Workflow` → `Execute a SQL query` → `Code in
JavaScript`.

## Salida

Con menos de 2 letras devuelve `{ cantidad: 0, encontrados: [], motivo: "nombre_muy_corto", mensaje: "Necesito al menos el nombre del paciente para buscarlo." }`. Espacios y símbolos no cuentan como letras.

`{ cantidad: number, encontrados: [{ id, nombre, nombre_completo, numero,
ultima_fecha }, ...], hay_mas: boolean, mensaje?: string }` — `cantidad: 0` (lista vacía) es la respuesta normal
cuando no hay ningún paciente con ese nombre, no un error (reforzado en el
`systemMessage` de "Asesor dentista", pipeline 6 paso 2).

## Notas / gotchas

- SQL exige al menos 2 letras, recorta espacios y escapa `\`, `%` y `_` para que no funcionen como comodines. `id::int` devuelve el ID numérico.
- `LIMIT 11` permite detectar si hay más de 10 coincidencias. Ordena por última consulta descendente (nulos al final) y nombre; el Code entrega solo las primeras 10 y `hay_mas: true` con mensaje para pedir nombre y apellido si recibió 11. Con hasta 10, `hay_mas: false`.
- Con 0 filas SQL, `alwaysOutputData: true` entrega un ítem vacío; el Code lo filtra y devuelve cantidad 0, sin cortar la respuesta.
- No se cambió el prompt del Asesor: no se garantiza que use motivo, hay_mas o mensaje; la protección principal es no devolver la base entera y limitar coincidencias.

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

- 2026-10-31: mínimo de dos letras, escape de comodines, LIMIT 11, id::int y Code con hay_mas (turnos-antes-de-salida); publicado 01/11.
- 2026-11-10: documentación actualizada contra la versión publicada. Fuente: n8n-nativo.get_workflow_details; versión publicada `f9ce8506-bb00-45a0-97de-6bae75b89fe8`; publicado = borrador; `updatedAt: 2026-10-31T23:49:55.122Z`; leído el 2026-11-10.
