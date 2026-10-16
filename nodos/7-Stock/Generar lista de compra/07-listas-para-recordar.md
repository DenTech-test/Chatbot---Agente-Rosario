# Nodo 07: Listas para recordar

- **ID en n8n**: `115400f8-fb8c-4e6a-9552-bdae9fc361fc`
- **Workflow / archivo**: Generar lista de compra (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Listas para recordar
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T22:10:59.865Z`. **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

- **Descripción**: Marca recordada_at antes de enviar para listas programadas pendientes de al menos 47 horas, una única vez y solo con avisos activos. Agrupa los proveedores por consultorio.
- **Rol en el sistema**: Marca recordada_at antes de enviar para listas programadas pendientes de al menos 47 horas, una única vez y solo con avisos activos. Agrupa los proveedores por consultorio.
- **Credenciales**: Postgres account (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).
- **Entradas**: `Schedule Trigger` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "operation": "executeQuery",
  "options": {}
}
```

**`query` literal:**

```sql
WITH r AS (
  UPDATE listas_compra l
  SET recordada_at = now()
  FROM consultorios c
  WHERE c.id = l.consultorio_id
    AND c.avisos_stock_activos
    AND l.estado = 'pendiente'
    AND l.motivo = 'programada'
    AND l.recordada_at IS NULL
    AND l.created_at <= now() - interval '47 hours'
  RETURNING l.consultorio_id, l.proveedor_id
)
SELECT r.consultorio_id::int AS consultorio_id,
       string_agg(COALESCE(p.nombre, 'lo que no tiene proveedor'), ', ' ORDER BY p.nombre) AS proveedores
FROM r LEFT JOIN proveedores p ON p.id = r.proveedor_id
GROUP BY r.consultorio_id
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Marca recordada_at antes de enviar para listas programadas pendientes de al menos 47 horas, una única vez y solo con avisos activos. Agrupa los proveedores por consultorio.

## Salidas

Por consultorio `{consultorio_id, proveedores}` tras marcar recordada_at. Sin listas no hay consultorio válido para enviar.

`Armar recordatorio` (main, output 0 → entrada 0)

Con 0 filas emite un ítem vacío por `alwaysOutputData: true` y deja correr el nodo siguiente.

## Conexiones

- **Nodo(s) anterior(es)**: `Schedule Trigger` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Armar recordatorio` (main, output 0 → entrada 0)

## Manejo de errores (configuración)


```json
{
  "alwaysOutputData": true,
  "executeOnce": true
}
```


- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

Con 0 filas emite un ítem vacío por `alwaysOutputData: true` y deja correr el nodo siguiente.

El cambio está **en borrador sin publicar**. No confundir estado de documentación completo con cron activado. Falta configurar `errorWorkflow` antes del paso 46. `lista_enviada_para` y `recordada_at` se marcan antes del envío: un fallo de envío no libera esas reservas automáticamente.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T22:10:59.865Z`.
