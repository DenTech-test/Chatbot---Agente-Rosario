# Nodo 03: Consultar stock de planilla

- **ID en n8n**: `38e314f6-a103-4fed-9328-e8ea776c5b4b`
- **Workflow / archivo**: "Sincronizar pantalla de stock" (`Cycu3ROINJr965W0`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)
- **Nombre visible**: Consultar stock de planilla
- **Grupo funcional**: Pestaña "Stock" de la planilla (vaciar y reescribir)
- **Estado**: Productivo

- **Descripción**:
  Trae una fila por insumo activo del consultorio con lo que muestra la
  planilla: stock, días que dura, fecha de agotamiento, estado de compra,
  proveedor y último movimiento.

- **Rol en el sistema**:
  Es el cálculo de la pantalla de stock. La columna `estado` (paso 40b)
  reemplazó a la vieja `en_alerta` y usa la misma expresión que
  `Generar lista de compras` para que la planilla y la lista de compra no
  puedan discrepar.

- **Credenciales**: "Postgres account" (id `BxgCJtUlvqAcshZQ`), Postgres.

- **Entradas**: el ítem que sale de `Clear sheet`; el `queryReplacement` lee
  `$json.consultorio_id` de ese ítem. ⚠️ a confirmar con Dueño: no se leyó
  la salida de `Clear sheet` en una ejecución; el workflow funcionó en las
  pruebas de los pasos 38/39 y 39c, así que el campo llega.

- **Parámetros técnicos**:
  - Operación `executeQuery`:

```sql
WITH co AS (
  SELECT id, proxima_compra, dias_entre_compras, dias_colchon_compra,
         (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date AS hoy
  FROM consultorios
  WHERE id = $1
),
base AS (
  SELECT i.id, i.nombre, i.stock_actual, i.unidad_consumo, i.es_critico, i.stock_minimo,
         i.dias_alerta, i.proveedor_id, c.consumo_diario,
         co.proxima_compra, co.dias_entre_compras, co.dias_colchon_compra, co.hoy,
         GREATEST(0, co.proxima_compra - co.hoy) AS dias_hasta_compra
  FROM insumos i
  JOIN co ON co.id = i.consultorio_id
  LEFT JOIN consumo_diario_insumos c ON c.insumo_id = i.id
  WHERE i.activo
),
con_estado AS (
  SELECT b.*,
    CASE
      WHEN b.stock_actual <= 0 THEN 'Comprar ya'
      WHEN b.stock_minimo IS NOT NULL AND b.stock_actual <= b.stock_minimo THEN 'Comprar ya'
      WHEN b.consumo_diario IS NULL THEN 'Sin datos'
      WHEN b.consumo_diario = 0 THEN '—'
      WHEN b.proxima_compra IS NULL OR b.dias_entre_compras IS NULL THEN
        CASE WHEN b.stock_actual / b.consumo_diario <= b.dias_alerta
             THEN 'Sumar a la próxima compra' ELSE '—' END
      WHEN b.stock_actual <= b.consumo_diario
             * (b.dias_hasta_compra + CASE WHEN b.es_critico THEN b.dias_colchon_compra ELSE 0 END)
        THEN 'Comprar ya'
      WHEN b.consumo_diario * (b.dias_entre_compras + b.dias_colchon_compra)
             - GREATEST(0, b.stock_actual - b.consumo_diario * b.dias_hasta_compra) > 0
        THEN CASE WHEN b.proxima_compra < b.hoy
                  THEN 'Comprar ya' ELSE 'Sumar a la próxima compra' END
      ELSE '—'
    END AS estado
  FROM base b
)
SELECT
  e.nombre AS insumo,
  concat(e.stock_actual, ' ', e.unidad_consumo) AS stock,
  CASE WHEN e.consumo_diario > 0
       THEN floor(e.stock_actual / e.consumo_diario)::int
       ELSE NULL END AS dias_dura,
  CASE WHEN e.consumo_diario > 0
       THEN to_char(e.hoy + floor(e.stock_actual / e.consumo_diario)::int, 'DD/MM/YYYY')
       ELSE '—' END AS fecha_agotamiento,
  e.estado,
  COALESCE(p.nombre, '—') AS proveedor,
  to_char(
    (SELECT MAX(m.created_at) FROM movimientos_stock m WHERE m.insumo_id = e.id) AT TIME ZONE 'America/Argentina/Buenos_Aires',
    'DD/MM/YYYY HH24:MI'
  ) AS ultimo_movimiento
FROM con_estado e
LEFT JOIN proveedores p ON p.id = e.proveedor_id
ORDER BY CASE e.estado WHEN 'Comprar ya' THEN 1
                       WHEN 'Sumar a la próxima compra' THEN 2
                       WHEN 'Sin datos' THEN 3
                       ELSE 4 END,
         e.nombre
```
  - `queryReplacement`: `={{ [$json.consultorio_id] }}`

- **Expresiones clave**: la de `queryReplacement` (arriba).

- **Comportamiento**: calcula el `estado` de cada insumo con estas reglas, en
  orden: stock en 0 o menor o igual al mínimo → "Comprar ya"; sin consumo
  calculado → "Sin datos"; consumo 0 → "—"; sin día de compra cargado →
  "Sumar a la próxima compra" si dura menos que `dias_alerta`, si no "—"; si el
  stock no llega al día de compra (más el colchón si es crítico) → "Comprar
  ya"; si no alcanza a cubrir hasta la compra siguiente más el colchón →
  "Sumar a la próxima compra" (o "Comprar ya" si la compra ya está atrasada);
  si no, "—". Ordena por urgencia y después por nombre.

- **Salidas**: un ítem por insumo `{ insumo, stock, dias_dura,
  fecha_agotamiento, estado, proveedor, ultimo_movimiento }`, a `Escribir
  filas`. Los tipos numéricos de las columnas de la planilla salen como texto
  (`stock` es `concat`; `dias_dura` es `::int`).

- **Conexiones**:
  - Nodo(s) anterior(es): `Clear sheet`.
  - Nodo(s) siguiente(s): `Escribir filas` (Output 0).

- **Manejo de errores (configuración)**: sin `onError`, sin `retryOnFail`,
  **sin `alwaysOutputData`**. Con 0 filas (consultorio inexistente o sin
  insumos activos) el flujo se corta acá: `Escribir filas` no corre, tampoco
  la parte de movimientos, y el workflow termina sin devolver ningún ítem al
  que lo llamó (patrón "sub-workflow sin respuesta", sección 5 de
  `today's plan/documentacion-flujos.md`; los 4 llamadores conversacionales
  tienen `onError: continueRegularOutput`). Anotado en "A confirmar".

- **Notas / gotchas**:
  - **Zona horaria**: correcto. `hoy` y `ultimo_movimiento` usan
    `AT TIME ZONE 'America/Argentina/Buenos_Aires'`; `fecha_agotamiento` usa
    `hoy` y no `CURRENT_DATE` (que en esta conexión es UTC y daba un día de
    más entre las 21:00 y las 00:00 de {{CIUDAD}}).
  - **Regla de tipos** (paso 32): `dias_dura` sale `::int`; `stock_actual` se
    convierte a texto con `concat`, no hay `::float8`. `consumo_diario` no se
    devuelve.
  - **Regla del mínimo** (paso 47): el `<=` de la línea de `stock_minimo`
    (corregido de `<` el 2026-09-26, prompt de Stock v10). Esta línea va antes
    de `consumo_diario IS NULL`; si no, un insumo esporádico bajo el mínimo
    caería en "Sin datos".
  - **`en_alerta`** de la primera versión ya no existe: la reemplaza `estado`.
  - No escribe en `turnos`.

- **Historial de cambios**:
  - 2026-09-22 (`today's plan/control-de-stock.md`, pasos 38/39): nodo
    creado (`Consultar stock para planilla`), con `AT TIME ZONE` agregado
    tras la prueba real.
  - 2026-09-23 (paso 40b): query nueva con `estado`.
  - 2026-09-26 (paso 47): regla `stock_minimo` con `<=`.
  - 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:55:59.476Z).
