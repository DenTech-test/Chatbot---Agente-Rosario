# Nodo 09: Consultar movimientos del mes

- **ID en n8n**: `60c5aa89-7ea6-4d5a-b9bd-ec341f5b7b85`
- **Workflow / archivo**: "Sincronizar pantalla de stock" (`Cycu3ROINJr965W0`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Consultar movimientos del mes
- **Grupo funcional**: Sincronizar pantalla de stock, grupo `7-Stock`.
- **Estado**: Productivo; publicado = borrador.
- **`updatedAt` documentado**: `2026-10-22T03:22:15.017Z`.

- **Descripción**: Consulta los movimientos del consultorio y mes. Se ejecuta antes de borrar la pestaña; si falla la consulta, el borrado no llega a ejecutarse.
- **Rol en el sistema**: Arma el contenido del historial (decisión 34). Los descuentos por turno se agrupan en una fila por turno y solo detallan lo que difiere de la receta.
- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`, `postgres`).
- **Entradas**: `Esperar pestaña` (main, salida 0 → entrada 0)

## Parámetros técnicos

`query` literal:

```sql
WITH mov AS (
  SELECT mv.*, i.nombre AS insumo, i.unidad_consumo,
         mv.created_at AT TIME ZONE 'America/Argentina/Buenos_Aires' AS local_ts,
         d.nombre AS dentista
  FROM movimientos_stock mv
  JOIN insumos i ON i.id = mv.insumo_id
  LEFT JOIN clientes d ON d.id = mv.dentista_id
  WHERE i.consultorio_id = $1
    AND mv.created_at >= (to_date($2, 'YYYY-MM')::timestamp AT TIME ZONE 'America/Argentina/Buenos_Aires')
    AND mv.created_at <  ((to_date($2, 'YYYY-MM') + interval '1 month')::timestamp AT TIME ZONE 'America/Argentina/Buenos_Aires')
),
por_turno AS (
  SELECT m.turno_id,
         min(m.local_ts) AS local_ts,
         min(m.dentista) AS dentista,
         bool_and(m.confirmado) AS confirmado,
         string_agg(
           CASE WHEN -m.cantidad <> COALESCE(r.esperado, 0)
                THEN m.insumo || ' ' || trim_scale(-m.cantidad) || ' (receta ' || trim_scale(COALESCE(r.esperado, 0)) || ')'
           END, ', ' ORDER BY m.insumo
         ) AS cambios
  FROM mov m
  JOIN turnos t ON t.id = m.turno_id
  LEFT JOIN LATERAL (
    SELECT sum(rc.cantidad) AS esperado
    FROM recetas_consumo rc
    WHERE rc.consultorio_id = $1
      AND rc.insumo_id = m.insumo_id
      AND (rc.tratamiento_id IS NULL OR rc.tratamiento_id = t.tratamiento_id)
  ) r ON true
  WHERE m.tipo = 'consumo' AND m.turno_id IS NOT NULL
  GROUP BY m.turno_id
),
filas AS (
  SELECT p.local_ts,
         COALESCE(p.dentista, '—') AS dentista,
         'Turno '
           || CASE WHEN t.fecha <> p.local_ts::date THEN to_char(t.fecha, 'DD/MM') || ' ' ELSE '' END
           || to_char(t.hora_inicio, 'HH24:MI') || ' '
           || COALESCE(c.nombre, 'paciente') || ' (' || COALESCE(tr.nombre, 'sin tratamiento') || '): '
           || COALESCE('con cambios — ' || p.cambios, 'receta') AS que_paso,
         CASE WHEN p.confirmado THEN '—' ELSE 'sin confirmar (descuento automático)' END AS motivo
  FROM por_turno p
  JOIN turnos t ON t.id = p.turno_id
  LEFT JOIN clientes c ON c.id = t.cliente_id
  LEFT JOIN tratamientos tr ON tr.id = t.tratamiento_id
  UNION ALL
  SELECT m.local_ts,
         COALESCE(m.dentista, '—'),
         initcap(m.tipo) || ': ' || m.insumo || ' '
           || CASE WHEN m.cantidad > 0 THEN '+' ELSE '−' END
           || trim_scale(abs(m.cantidad)) || ' '
           || CASE WHEN abs(m.cantidad) = 1 OR m.unidad_consumo = 'ml' THEN m.unidad_consumo
                   WHEN m.unidad_consumo ~ '[aeiou]$' THEN m.unidad_consumo || 's'
                   ELSE m.unidad_consumo || 'es' END,
         COALESCE(NULLIF(trim(m.nota), ''), '—')
  FROM mov m
  WHERE NOT (m.tipo = 'consumo' AND m.turno_id IS NOT NULL)
)
SELECT $2 AS mes,
       to_char(local_ts, 'YYYY-MM-DD') AS dia,
       to_char(local_ts, 'HH24:MI') AS hora,
       dentista, que_paso, motivo
FROM filas
ORDER BY local_ts DESC
```

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Meses a sincronizar').item.json.consultorio_id, $('Meses a sincronizar').item.json.mes] }}"
  }
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Filtra por el consultorio y por el rango del mes en hora de {{CIUDAD}}. Por cada turno con consumo arma una fila "Turno HH:MM <paciente> (<tratamiento>): receta" o "con cambios — <insumo cantidad (receta n)>", con motivo "sin confirmar (descuento automático)" si algún movimiento no está confirmado. El resto de los movimientos (ajuste, recuento, compra, etc.) van como "<Tipo>: <insumo> ±cantidad <unidad>" con la nota como motivo. Devuelve una fila por movimiento o turno, de más nuevo a más viejo, con el mes repetido en cada fila. Corre antes de borrar la pestaña: si la consulta falla, el borrado no llega a ejecutarse.
- **Salidas**: `{mes, dia, hora, dentista, que_paso, motivo}` por movimiento; cero filas produce `{}`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Esperar pestaña` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Armar hoja del mes` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: `retryOnFail: true`, `maxTries: 3`, `waitBetweenTries: 3000`, `alwaysOutputData: true`
- **Notas / gotchas**: Con cero filas emite `{}` por `alwaysOutputData: true`; el siguiente nodo recibe un ítem. Zona horaria: correcta, todas las conversiones usan `AT TIME ZONE`, incluidos los límites del mes. Se ejecuta una vez por ítem de mes: el día 1 corre dos veces y cada corrida devuelve solo las filas de su mes (`$2 AS mes`). Los nombres de dentistas y pacientes entran como texto de la planilla (los que ven los dentistas), sin anonimizar. Regla de tipos: todas las columnas de salida son texto; no hay `::int` / `::float8` porque no se devuelven números.

## Historial de cambios

- 2026-09-23 (`today's plan/control-de-stock.md`, paso 39c): nodo creado
    (nodo 8 del diseño), probado 5/5.
  - 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:55:59.476Z).
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
