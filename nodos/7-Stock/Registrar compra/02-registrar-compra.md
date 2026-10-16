# Nodo 02: Registrar compra

- **ID en n8n**: `c0055799-0cb6-48f9-acc8-9490eabef259`
- **Workflow / archivo**: Registrar compra (`nYSR0XPXOvnZEz0b`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Registrar compra
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `8cbeed6c-642a-4018-a567-a2a0dd98c969`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:56:28.451Z`. Productivo; versión publicada `8cbeed6c-642a-4018-a567-a2a0dd98c969`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Registra en una sola sentencia SQL: valida excepciones y consultorio, cierra listas pendientes ganadas, fija cantidades recibidas, inserta movimientos compra y suma stock convirtiendo por consumo_por_compra. El primero que confirma gana; no duplica una lista ya comprada. Cualquier excepción ajena invalida toda la operación.
- **Rol en el sistema**: Registra en una sola sentencia SQL: valida excepciones y consultorio, cierra listas pendientes ganadas, fija cantidades recibidas, inserta movimientos compra y suma stock convirtiendo por consumo_por_compra. El primero que confirma gana; no duplica una lista ya comprada. Cualquier excepción ajena invalida toda la operación.
- **Credenciales**: Postgres account (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).
- **Entradas**: `When Executed by Another Workflow` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$json.dentista_id, JSON.stringify($json.lista_ids ?? []), JSON.stringify($json.excepciones ?? [])] }}"
  }
}
```

**`query` literal:**

```sql
WITH d AS (
  SELECT id, consultorio_id, nombre FROM clientes WHERE id = $1::bigint
),
pedidas AS (
  SELECT DISTINCT x::bigint AS lista_id FROM jsonb_array_elements_text($2::jsonb) x
),
exc AS (
  SELECT (e->>'item_id')::bigint AS item_id,
         (e->>'cantidad')::numeric AS cantidad
  FROM jsonb_array_elements($3::jsonb) e
),
-- Una excepción es inválida si su ítem no está en las listas pedidas de este
-- consultorio, o si la cantidad falta o es negativa. Con una sola, no se
-- registra nada (decisión 4).
invalidas AS (
  SELECT exc.item_id FROM exc
  WHERE exc.cantidad IS NULL OR exc.cantidad < 0
     OR NOT EXISTS (
       SELECT 1 FROM listas_compra_items it
       JOIN listas_compra l ON l.id = it.lista_id
       JOIN d ON d.consultorio_id = l.consultorio_id
       WHERE it.id = exc.item_id
         AND it.lista_id IN (SELECT lista_id FROM pedidas))
),
ganadas AS (
  UPDATE listas_compra l
  SET estado = 'comprada', confirmada_por = d.id, confirmada_at = now()
  FROM d
  WHERE l.consultorio_id = d.consultorio_id
    AND l.estado = 'pendiente'
    AND l.id IN (SELECT lista_id FROM pedidas)
    AND NOT EXISTS (SELECT 1 FROM invalidas)
  RETURNING l.id, l.proveedor_id
),
items AS (
  UPDATE listas_compra_items it
  SET cantidad_recibida = COALESCE(
        (SELECT exc.cantidad FROM exc WHERE exc.item_id = it.id LIMIT 1),
        it.cantidad_sugerida)
  WHERE it.lista_id IN (SELECT id FROM ganadas)
  RETURNING it.id, it.lista_id, it.insumo_id, it.cantidad_recibida
),
mov AS (
  INSERT INTO movimientos_stock (insumo_id, tipo, cantidad, dentista_id, confirmado, nota)
  SELECT it.insumo_id, 'compra', it.cantidad_recibida * i.consumo_por_compra,
         $1::bigint, true, 'Lista de compra ' || it.lista_id
  FROM items it JOIN insumos i ON i.id = it.insumo_id
  WHERE it.cantidad_recibida > 0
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
  'sin_consultorio', COALESCE((SELECT consultorio_id IS NULL FROM d), true),
  'dentista_nombre', (SELECT nombre FROM d),
  'consultorio_id', (SELECT consultorio_id FROM d),
  'registradas', COALESCE((
    SELECT jsonb_agg(jsonb_build_object('lista_id', g.id::int,
             'proveedor', COALESCE(p.nombre, 'Sin proveedor')))
    FROM ganadas g LEFT JOIN proveedores p ON p.id = g.proveedor_id), '[]'::jsonb),
  'items', COALESCE((
    SELECT jsonb_agg(jsonb_build_object('insumo', i.nombre,
             'sugerido', li.cantidad_sugerida::float8,
             'recibido', it.cantidad_recibida::float8,
             'unidad', i.unidad_compra) ORDER BY i.nombre)
    FROM items it
    JOIN insumos i ON i.id = it.insumo_id
    JOIN listas_compra_items li ON li.id = it.id), '[]'::jsonb),
  'stock_nuevo', COALESCE((
    SELECT jsonb_agg(jsonb_build_object('insumo', nombre,
             'stock_actual', stock_actual::float8, 'unidad', unidad_consumo) ORDER BY nombre)
    FROM stock), '[]'::jsonb),
  'ya_cargadas', COALESCE((
    SELECT jsonb_agg(jsonb_build_object('lista_id', l.id::int,
             'proveedor', COALESCE(p.nombre, 'Sin proveedor'),
             'confirmada_por', c.nombre,
             'confirmada', to_char(l.confirmada_at AT TIME ZONE 'America/Argentina/Buenos_Aires', 'DD/MM HH24:MI')))
    FROM listas_compra l
    JOIN d ON d.consultorio_id = l.consultorio_id
    LEFT JOIN proveedores p ON p.id = l.proveedor_id
    LEFT JOIN clientes c ON c.id = l.confirmada_por
    WHERE l.id IN (SELECT lista_id FROM pedidas)
      AND l.id NOT IN (SELECT id FROM ganadas)
      AND l.estado = 'comprada'), '[]'::jsonb),
  'no_encontradas', COALESCE((
    SELECT jsonb_agg(pd.lista_id)
    FROM pedidas pd
    WHERE pd.lista_id NOT IN (SELECT id FROM ganadas)
      AND NOT EXISTS (SELECT 1 FROM listas_compra l
                      JOIN d ON d.consultorio_id = l.consultorio_id
                      WHERE l.id = pd.lista_id AND l.estado = 'comprada')), '[]'::jsonb),
  'excepciones_invalidas', COALESCE((SELECT jsonb_agg(item_id) FROM invalidas), '[]'::jsonb)
) AS resultado
```

## Expresiones clave

**`options.queryReplacement`**:

```text
={{ [$json.dentista_id, JSON.stringify($json.lista_ids ?? []), JSON.stringify($json.excepciones ?? [])] }}
```

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Registra en una sola sentencia SQL: valida excepciones y consultorio, cierra listas pendientes ganadas, fija cantidades recibidas, inserta movimientos compra y suma stock convirtiendo por consumo_por_compra. El primero que confirma gana; no duplica una lista ya comprada. Cualquier excepción ajena invalida toda la operación.

## Salidas

Un ítem `{resultado: {...}}` con sin_consultorio, dentista_nombre, consultorio_id, registradas, items, stock_nuevo, ya_cargadas, no_encontradas y excepciones_invalidas; lo recuperan por nombre Preparar aviso al resto y Armar respuesta.

`Call 'Sincronizar pantalla de stock'` (main, output 0 → entrada 0)

Con 0 filas emite un ítem vacío por `alwaysOutputData: true` y deja correr el nodo siguiente.

## Conexiones

- **Nodo(s) anterior(es)**: `When Executed by Another Workflow` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Call 'Sincronizar pantalla de stock'` (main, output 0 → entrada 0)

## Manejo de errores (configuración)


```json
{
  "alwaysOutputData": true
}
```


- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

Con 0 filas emite un ítem vacío por `alwaysOutputData: true` y deja correr el nodo siguiente.

La sincronización está fijada en consultorio 1; revisar antes de incorporar otro consultorio. La escritura de compra ya ocurrió si Sheets falla después. El resultado usa campos originales del nodo SQL, no la salida de Sheets.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T15:56:28.451Z`.
