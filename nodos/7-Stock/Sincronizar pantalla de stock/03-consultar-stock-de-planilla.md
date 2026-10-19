# Nodo 03: Consultar stock de planilla

- **ID en n8n**: `38e314f6-a103-4fed-9328-e8ea776c5b4b`
- **Workflow / archivo**: Sincronizar pantalla de stock (`Cycu3ROINJr965W0`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Consultar stock de planilla
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `99512b90-ae61-406c-8595-3590609a97d9`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:57:13.311Z`. Productivo; versión publicada `99512b90-ae61-406c-8595-3590609a97d9`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Lee estado_compra_insumos como fuente única de stock, días, agotamiento, estado, proveedor y último movimiento. Filtra consultorio_id del trigger, ordena por urgencia y nombre. Ya no duplica el cálculo de estado en este workflow.
- **Rol en el sistema**: Lee estado_compra_insumos como fuente única de stock, días, agotamiento, estado, proveedor y último movimiento. Filtra consultorio_id del trigger, ordena por urgencia y nombre. Ya no duplica el cálculo de estado en este workflow.
- **Credenciales**: Postgres account (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).
- **Entradas**: `When Executed by Another Workflow` (main, output 0 → entrada 0)

## Parámetros técnicos

- Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('When Executed by Another Workflow').first().json.consultorio_id] }}"
  }
}
```

**`query` literal:**

```sql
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
    (SELECT MAX(m.created_at) FROM movimientos_stock m WHERE m.insumo_id = e.insumo_id) AT TIME ZONE 'America/Argentina/Buenos_Aires',
    'DD/MM/YYYY HH24:MI'
  ) AS ultimo_movimiento
FROM estado_compra_insumos e
LEFT JOIN proveedores p ON p.id = e.proveedor_id
WHERE e.consultorio_id = $1
ORDER BY CASE e.estado WHEN 'Comprar ya' THEN 1
                       WHEN 'Sumar a la próxima compra' THEN 2
                       WHEN 'Sin datos' THEN 3
                       ELSE 4 END,
         e.nombre
```

## Expresiones clave

**`options.queryReplacement`**:

```text
={{ [$('When Executed by Another Workflow').first().json.consultorio_id] }}
```

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Lee estado_compra_insumos como fuente única de stock, días, agotamiento, estado, proveedor y último movimiento. Filtra consultorio_id del trigger, ordena por urgencia y nombre. Ya no duplica el cálculo de estado en este workflow.

## Salidas

Un ítem por insumo `{insumo, stock, dias_dura, fecha_agotamiento, estado, proveedor, ultimo_movimiento}`; stock es texto, dias_dura integer o null. Sin insumos, ítem vacío para seguir al borrado y recuperación.

`Clear sheet` (main, output 0 → entrada 0)

Con 0 filas emite un ítem vacío por `alwaysOutputData: true` y deja correr el nodo siguiente.

## Conexiones

- **Nodo(s) anterior(es)**: `When Executed by Another Workflow` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Clear sheet` (main, output 0 → entrada 0)

## Manejo de errores (configuración)


```json
{
  "alwaysOutputData": true
}
```


- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

Con 0 filas emite un ítem vacío por `alwaysOutputData: true` y deja correr el nodo siguiente.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T15:57:13.311Z`.
