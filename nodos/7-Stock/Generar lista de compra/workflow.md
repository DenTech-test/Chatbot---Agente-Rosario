# Workflow: Generar lista de compra

- **ID del workflow**: `Ih33GYNAknuIGfEu`
- **Grupo**: `7-Stock`
- **Estado**: **borrador sin publicar** (`active: false`, `activeVersionId: null`). Publicarlo prende el cron: se deja sin publicar hasta el paso 46 de `today's plan/control-de-stock.md`.
- **Versión del borrador**: `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`
- **`updatedAt` documentado**: `2026-10-13T22:10:59.865Z`

Esta nota era la documentación simple de 3 nodos. Ahora el workflow tiene 10 nodos y tres ramas desde el Schedule Trigger; se documenta por nodo según la plantilla. No se borró ningún nodo de la versión anterior.

## Propósito

Diario a las 09:00 (America/Argentina/Buenos_Aires): avanza fechas, genera y envía listas para mañana sin repetirlas, recuerda una vez las compras pendientes y revisa críticos. Todo lo descrito corresponde al **borrador**, sin ejecución automática.

## Documentación vigente

- [01-schedule-trigger.md](01-schedule-trigger.md)
- [02-avanzar-fechas-de-compra.md](02-avanzar-fechas-de-compra.md)
- [03-consultorios-que-compran-manana.md](03-consultorios-que-compran-manana.md)
- [04-call-generar-lista-de-compras.md](04-call-generar-lista-de-compras.md)
- [05-armar-mensaje-de-lista.md](05-armar-mensaje-de-lista.md)
- [06-call-avisar-a-dentistas-del-consultorio.md](06-call-avisar-a-dentistas-del-consultorio.md)
- [07-listas-para-recordar.md](07-listas-para-recordar.md)
- [08-armar-recordatorio.md](08-armar-recordatorio.md)
- [09-call-avisar-a-dentistas-del-consultorio-1.md](09-call-avisar-a-dentistas-del-consultorio-1.md)
- [10-call-avisar-criticos.md](10-call-avisar-criticos.md)

Conexiones una por una, estado y llamadas: `index/7-Stock/Generar lista de compra.md`.

## Historial de cambios

- 2026-09-23: cron original de 3 nodos.
- 2026-10-13: construcción de listas, recordatorio y críticos; los Code de lista y recordatorio descartan ítems sin consultorio para evitar envíos vacíos.
- 2026-10-15: nota simple sustituida por navegación a las 10 notas de nodo; cron deliberadamente sin publicar y sin errorWorkflow (pendiente antes del paso 46).
