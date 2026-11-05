# Nodo 02: Agregar insumo a la base

- **ID en n8n**: `1946ea89-e08e-4825-8aa8-4364232696b5`
- **Workflow / archivo**: "Agregar insumo" (`8vA87uY3ucUcZoJ7`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Agregar insumo a la base
- **Grupo funcional**: Agregar insumo, grupo `7-Stock`.
- **Estado**: Productivo; publicado = borrador.
- **`updatedAt` documentado**: `2026-11-01T01:39:15.830Z`.

- **Descripción**: Valida consultorio, duplicados, stock inicial obligatorio y mínimo opcional; inserta el insumo y su movimiento de alta cuando corresponde. Siempre devuelve una fila resultado; los errores de negocio no disparan sincronización.
- **Rol en el sistema**: Concentra toda la validación y el alta en una sola consulta, para que el insumo y su movimiento inicial se escriban juntos o no se escriba nada.
- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`, `postgres`).
- **Entradas**: `When Executed by Another Workflow` (main, salida 0 → entrada 0)

## Parámetros técnicos

`query` literal:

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
p AS (
  SELECT NULLIF(trim($4::text), '') AS ini_txt, NULLIF(trim($5::text), '') AS min_txt
),
v AS (
  SELECT
    (ini_txt ~ '^[0-9]+([.,][0-9]+)?$') AS ini_ok,
    (min_txt IS NULL OR min_txt ~ '^[0-9]+([.,][0-9]+)?$') AS min_ok,
    CASE WHEN ini_txt ~ '^[0-9]+([.,][0-9]+)?$' THEN replace(ini_txt, ',', '.')::numeric END AS ini,
    CASE WHEN min_txt ~ '^[0-9]+([.,][0-9]+)?$' THEN replace(min_txt, ',', '.')::numeric END AS minimo
  FROM p
),
ins AS (
  INSERT INTO insumos (consultorio_id, nombre, unidad_consumo, unidad_compra,
                       consumo_por_compra, stock_actual, stock_minimo)
  SELECT d.consultorio_id, trim($2), trim($3), trim($3), 1, v.ini, v.minimo
  FROM d, v
  WHERE NOT EXISTS (SELECT 1 FROM existe) AND COALESCE(v.ini_ok, false) AND v.min_ok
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
                    WHEN NOT COALESCE((SELECT ini_ok FROM v), false) THEN 'stock_inicial_invalido'
                    WHEN NOT (SELECT min_ok FROM v) THEN 'stock_minimo_invalido'
                    ELSE 'error' END,
  'mensaje', COALESCE(
    (SELECT 'Insumo agregado: ' || nombre || ', ' || stock_actual::float8 || ' ' || unidad_consumo
            || COALESCE(', mínimo ' || stock_minimo::float8, '') || '.' FROM ins),
    (SELECT 'Ya existe un insumo cargado como ' || nombre || '.' FROM existe),
    CASE WHEN NOT EXISTS (SELECT 1 FROM d) THEN 'Tu usuario no tiene un consultorio asociado.'
         WHEN NOT COALESCE((SELECT ini_ok FROM v), false) THEN 'No se agregó nada: falta el stock inicial o no es un número. Preguntale cuántas unidades hay ahora (un número, por ejemplo 20; el 0 también vale).'
         WHEN NOT (SELECT min_ok FROM v) THEN 'No se agregó nada: el mínimo tiene que ser un número (por ejemplo 5), o dejarlo vacío. Preguntale qué mínimo quiere.' END,
    'No se pudo agregar el insumo.'),
  'consultorio_id', (SELECT consultorio_id FROM d),
  'insumo', (SELECT json_build_object('id', id::int, 'nombre', nombre,
             'stock_actual', stock_actual::float8, 'unidad', unidad_consumo,
             'stock_minimo', stock_minimo::float8) FROM ins),
  'movimientos', (SELECT count(*) FROM mov)::int
) AS resultado
```

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$json.dentista_id, $json.nombre, $json.unidad, $json.stock_inicial ?? '', $json.stock_minimo ?? ''] }}"
  }
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Valida consultorio, duplicados, stock inicial obligatorio y mínimo opcional; inserta el insumo y su movimiento de alta cuando corresponde. Siempre devuelve una fila resultado; los errores de negocio no disparan sincronización.
- **Salidas**: `{resultado: {resultado: "ok"|"ya_existe"|"sin_consultorio"|"stock_inicial_invalido"|"stock_minimo_invalido"|"error", mensaje, consultorio_id, insumo, movimientos}}`; siempre una fila.

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `¿Se agregó?` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: La consulta construye un resultado JSON en una fila, aun sin coincidencias. Valida antes de convertir: inicial obligatorio, mínimo opcional; acepta 0 y decimales con punto o coma. Rechaza negativos, texto, `+5`, `.5` y `1e2`; no inserta insumo ni movimiento si el dato es inválido. Orden de resultado: `sin_consultorio`, `ya_existe`, `ok`, errores del inicial/mínimo. Un duplicado devuelve `ya_existe` aun sin inicial.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
