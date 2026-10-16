# Nodo 03: Marcar críticos nuevos

- **ID en n8n**: `3ab50931-7576-4a19-9f62-642727278ce4`
- **Workflow / archivo**: Avisar críticos (`GQnLCLDo45VTzuBd`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Marcar críticos nuevos
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `aeddb877-5424-4ab0-b777-912fe3dfd097`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:56:53.889Z`. Productivo; versión publicada `aeddb877-5424-4ab0-b777-912fe3dfd097`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Marca y agrupa insumos activos, críticos y sin alerta anterior de consultorios con avisos activos, estado Comprar ya, entre 08:00 y 21:00 hora Argentina (límites inclusivos). La marca se toma antes del envío para no repetir avisos simultáneos.
- **Rol en el sistema**: Marca y agrupa insumos activos, críticos y sin alerta anterior de consultorios con avisos activos, estado Comprar ya, entre 08:00 y 21:00 hora Argentina (límites inclusivos). La marca se toma antes del envío para no repetir avisos simultáneos.
- **Credenciales**: Postgres account (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).
- **Entradas**: `Rearmar avisos` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "operation": "executeQuery",
  "options": {}
}
```

**`query` literal:**

```sql
WITH marcados AS (
  UPDATE insumos i
  SET alerta_critico_at = now()
  FROM estado_compra_insumos e, consultorios c
  WHERE e.insumo_id = i.id
    AND c.id = i.consultorio_id
    AND c.avisos_stock_activos
    AND i.es_critico AND i.activo
    AND i.alerta_critico_at IS NULL
    AND e.estado = 'Comprar ya'
    AND (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::time
        BETWEEN time '08:00' AND time '21:00'
  RETURNING i.id, i.consultorio_id, i.nombre, i.stock_actual, i.unidad_consumo, e.consumo_diario
)
SELECT consultorio_id::int AS consultorio_id,
       jsonb_agg(id::int) AS insumo_ids,
       jsonb_agg(jsonb_build_object(
         'insumo', nombre,
         'stock', stock_actual::float8,
         'unidad', unidad_consumo,
         'dias', CASE WHEN consumo_diario > 0
                      THEN floor(stock_actual / consumo_diario)::int END
       ) ORDER BY nombre) AS insumos
FROM marcados
GROUP BY consultorio_id
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Marca y agrupa insumos activos, críticos y sin alerta anterior de consultorios con avisos activos, estado Comprar ya, entre 08:00 y 21:00 hora Argentina (límites inclusivos). La marca se toma antes del envío para no repetir avisos simultáneos.

## Salidas

Por consultorio: `{consultorio_id, insumo_ids, insumos: [{insumo, stock, unidad, dias}]}`. Sin críticos, ítem vacío.

`Armar aviso de críticos` (main, output 0 → entrada 0)

Con 0 filas emite un ítem vacío por `alwaysOutputData: true` y deja correr el nodo siguiente.

## Conexiones

- **Nodo(s) anterior(es)**: `Rearmar avisos` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Armar aviso de críticos` (main, output 0 → entrada 0)

## Manejo de errores (configuración)


```json
{
  "alwaysOutputData": true,
  "executeOnce": true
}
```


- **Error del workflow**: `GauPCQRT2vpzfG9C` (Notificación de error).

## Notas / gotchas

Con 0 filas emite un ítem vacío por `alwaysOutputData: true` y deja correr el nodo siguiente.

Se conserva el ítem vacío cuando no hay críticos para devolver un resumen a Sincronizar. Puede llamar al enviador con consultorio 0 sin mandar mensajes. Se deja así por decisión del 13/10. Un crítico incluido en la lista de mañana también puede producir su aviso urgente: ambos mensajes se conservan a propósito.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T15:56:53.889Z`.
