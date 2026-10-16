# Nodo 03: Consultorios que compran mañana

- **ID en n8n**: `3f23e312-8ccd-43c1-a5cb-9ab9aa9f7b0d`
- **Workflow / archivo**: Generar lista de compra (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Consultorios que compran mañana
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T22:10:59.865Z`. **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

- **Descripción**: Reserva lista_enviada_para con UPDATE RETURNING antes de generar. Exige compra mañana, intervalo configurado, avisos activos y marca distinta; repetir el cron no reenvía la lista del mismo día de compra.
- **Rol en el sistema**: Reserva lista_enviada_para con UPDATE RETURNING antes de generar. Exige compra mañana, intervalo configurado, avisos activos y marca distinta; repetir el cron no reenvía la lista del mismo día de compra.
- **Credenciales**: Postgres account (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).
- **Entradas**: `Avanzar fechas de compra` (main, output 0 → entrada 0)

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
SET lista_enviada_para = proxima_compra
WHERE proxima_compra = (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date + 1
  AND dias_entre_compras IS NOT NULL
  AND avisos_stock_activos
  AND lista_enviada_para IS DISTINCT FROM proxima_compra
RETURNING id::int AS consultorio_id
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Reserva lista_enviada_para con UPDATE RETURNING antes de generar. Exige compra mañana, intervalo configurado, avisos activos y marca distinta; repetir el cron no reenvía la lista del mismo día de compra.

## Salidas

Por reserva ganada `{consultorio_id: number}` (RETURNING id::int). Con cero filas puede haber ítem success que los Code posteriores descartan.

`Call 'Generar lista de compras'` (main, output 0 → entrada 0)

Sin `alwaysOutputData`: si la operación devuelve 0 ítems, se corta esta rama y no corre el siguiente nodo. Un UPDATE sin filas puede devolver `{success: true}` en Postgres; los Code posteriores filtran o conservan ese ítem según su código literal. No confundir 0 filas afectadas con 0 ítems de salida.

## Conexiones

- **Nodo(s) anterior(es)**: `Avanzar fechas de compra` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Call 'Generar lista de compras'` (main, output 0 → entrada 0)

## Manejo de errores (configuración)


```json
{
  "executeOnce": true
}
```


- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

Sin `alwaysOutputData`: si la operación devuelve 0 ítems, se corta esta rama y no corre el siguiente nodo. Un UPDATE sin filas puede devolver `{success: true}` en Postgres; los Code posteriores filtran o conservan ese ítem según su código literal. No confundir 0 filas afectadas con 0 ítems de salida.

El cambio está **en borrador sin publicar**. No confundir estado de documentación completo con cron activado. Falta configurar `errorWorkflow` antes del paso 46. `lista_enviada_para` y `recordada_at` se marcan antes del envío: un fallo de envío no libera esas reservas automáticamente.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T22:10:59.865Z`.
