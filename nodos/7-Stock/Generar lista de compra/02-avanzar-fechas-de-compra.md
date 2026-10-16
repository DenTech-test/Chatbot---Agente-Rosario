# Nodo 02: Avanzar fechas de compra

- **ID en n8n**: `4fb99bac-09f8-4e70-84ee-2ba4491ab470`
- **Workflow / archivo**: Generar lista de compra (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Avanzar fechas de compra
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T22:10:59.865Z`. **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

- **Descripción**: Adelanta proxima_compra vencida o de hoy hasta la primera fecha futura usando floor(diferencia/dias_entre_compras)+1. No depende de que alguien confirme una compra ni del interruptor de avisos.
- **Rol en el sistema**: Adelanta proxima_compra vencida o de hoy hasta la primera fecha futura usando floor(diferencia/dias_entre_compras)+1. No depende de que alguien confirme una compra ni del interruptor de avisos.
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
UPDATE consultorios
SET proxima_compra = proxima_compra + dias_entre_compras * (
      floor(((now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date - proxima_compra)::numeric
            / dias_entre_compras)::int + 1)
WHERE proxima_compra <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date
  AND dias_entre_compras IS NOT NULL
RETURNING id
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Adelanta proxima_compra vencida o de hoy hasta la primera fecha futura usando floor(diferencia/dias_entre_compras)+1. No depende de que alguien confirme una compra ni del interruptor de avisos.

## Salidas

IDs de consultorios cuya fecha fue adelantada (RETURNING id); el siguiente UPDATE no usa esos IDs como filtro.

`Consultorios que compran mañana` (main, output 0 → entrada 0)

Con 0 filas emite un ítem vacío por `alwaysOutputData: true` y deja correr el nodo siguiente.

## Conexiones

- **Nodo(s) anterior(es)**: `Schedule Trigger` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Consultorios que compran mañana` (main, output 0 → entrada 0)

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
