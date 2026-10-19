# Workflow: Consultar listas de compra

- **ID del workflow**: `27GBsHNEeRAzJe98`
- **Grupo**: `7-Stock`
- **Estado**: Productivo; versión publicada `e2ef614e-592c-4733-bdc3-dc9271e1ced1`, idéntica al borrador (`activeVersion.sameAsDraft: true`).
- **`updatedAt` documentado**: `2026-10-13T15:55:25.658Z`

## Propósito

Entrega a Stock las listas pendientes y compras recientes del consultorio del dentista. Sin esta consulta el agente no tendría IDs confiables para registrar la compra ni detectar confirmaciones duplicadas.

## Quién lo llama

| Workflow que lo llama (ID) | Nodo que lo llama | Tipo |
|---|---|---|
| Stock (`p3z8kXAtFMURi26C`) | `Call 'Consultar listas de compra'` | toolWorkflow |

## Entrada (trigger)

`dentista_id: number`; se completa desde el ítem de Stock. Descripción y `$fromAI`: en `nodos/7-Stock/Stock/11-call-consultar-listas-de-compra.md` (no usa `$fromAI`).

## Nodos, en orden

### 1. When Executed by Another Workflow — `n8n-nodes-base.executeWorkflowTrigger` (v1.2) — ID `55d1daf8-0127-40b5-870f-42e54bf60d32`

- **Qué hace**: Recibe dentista_id de la tool de Stock.
- **Parámetros / query / expresiones**:

```json
{
  "inputSource": "workflowInputs",
  "workflowInputs": {
    "values": [
      {
        "name": "dentista_id",
        "type": "number"
      }
    ]
  }
}
```

- **Credencial**: N/A.
- **Manejo de errores**: N/A (falla y detiene).

### 2. Consultar listas — `n8n-nodes-base.postgres` (v2.7) — ID `f3d1544f-08ef-48ba-92ab-4440afb6c786`

- **Qué hace**: Resuelve el consultorio del dentista y consulta listas pendientes con item_id y cantidades en unidad de compra; incluye compras confirmadas en los últimos 7 días con quién y cuándo.
- **Parámetros / query / expresiones**:
- Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$json.dentista_id] }}"
  }
}
```

**`query` literal:**

```sql
WITH d AS (SELECT consultorio_id FROM clientes WHERE id = $1::bigint)
SELECT jsonb_build_object(
  'sin_consultorio', COALESCE((SELECT consultorio_id IS NULL FROM d), true),
  'pendientes', COALESCE((
    SELECT jsonb_agg(jsonb_build_object(
      'lista_id', l.id::int,
      'proveedor', COALESCE(p.nombre, 'Sin proveedor'),
      'creada', to_char(l.created_at AT TIME ZONE 'America/Argentina/Buenos_Aires', 'DD/MM'),
      'items', (SELECT jsonb_agg(jsonb_build_object(
                  'item_id', it.id::int,
                  'insumo', i.nombre,
                  'cantidad', it.cantidad_sugerida::float8,
                  'unidad', i.unidad_compra) ORDER BY i.nombre)
                FROM listas_compra_items it JOIN insumos i ON i.id = it.insumo_id
                WHERE it.lista_id = l.id)
    ) ORDER BY p.nombre NULLS LAST)
    FROM listas_compra l
    JOIN d ON d.consultorio_id = l.consultorio_id
    LEFT JOIN proveedores p ON p.id = l.proveedor_id
    WHERE l.estado = 'pendiente'), '[]'::jsonb),
  'compradas_recientes', COALESCE((
    SELECT jsonb_agg(jsonb_build_object(
      'lista_id', l.id::int,
      'proveedor', COALESCE(p.nombre, 'Sin proveedor'),
      'confirmada_por', c.nombre,
      'confirmada', to_char(l.confirmada_at AT TIME ZONE 'America/Argentina/Buenos_Aires', 'DD/MM HH24:MI')
    ) ORDER BY l.confirmada_at DESC)
    FROM listas_compra l
    JOIN d ON d.consultorio_id = l.consultorio_id
    LEFT JOIN proveedores p ON p.id = l.proveedor_id
    LEFT JOIN clientes c ON c.id = l.confirmada_por
    WHERE l.estado = 'comprada' AND l.confirmada_at > now() - interval '7 days'), '[]'::jsonb)
) AS resultado
```

- **Credencial**: Postgres account (id `BxgCJtUlvqAcshZQ`).
- **Manejo de errores**: `alwaysOutputData: true`; sin onError ni reintentos.

### 3. Armar respuesta — `n8n-nodes-base.code` (v2) — ID `26672aa4-3305-4de6-9639-889e58b79104`

- **Qué hace**: Devuelve {error: false, cantidad, sin_consultorio, pendientes, compradas_recientes}; falta de dentista o resultado produce error: true. Sin pendientes devuelve cantidad 0 y arrays vacíos, no un error.
- **Parámetros / query / expresiones**:

```json
{
  "mode": "runOnceForAllItems"
}
```

**`jsCode` literal:**

```javascript
const t = $('When Executed by Another Workflow').first().json;
if (!t.dentista_id) return [{ json: { error: true, mensaje: 'Falta dentista_id' } }];
const r = $('Consultar listas').first().json.resultado;
if (!r) return [{ json: { error: true, mensaje: 'No se pudieron consultar las listas' } }];
return [{ json: { error: false, cantidad: r.pendientes.length, ...r } }];
```

- **Credencial**: N/A.
- **Manejo de errores**: N/A (falla y detiene).

## Conexiones

- `When Executed by Another Workflow` (main, output 0) → `Consultar listas` (entrada 0).
- `Consultar listas` (main, output 0) → `Armar respuesta` (entrada 0).

## Salida

`{error, cantidad, sin_consultorio, pendientes, compradas_recientes}`. Sin listas: cantidad 0 y arrays vacíos; no es un fallo. Cada pendiente incluye lista_id, proveedor, creada, items [{item_id, insumo, cantidad, unidad}]. Cada reciente incluye lista_id, proveedor, confirmada_por y confirmada. Falta dentista o resultado: error true y mensaje.

## Notas / gotchas

Las cantidades están en unidad_compra. El SELECT agregado genera un resultado aun sin filas; alwaysOutputData también conserva el paso al Code. Consultar no registra ni confirma compras.

## Historial de cambios

- 2026-10-15: documentado contra n8n-nativo, versión publicada idéntica al borrador.
