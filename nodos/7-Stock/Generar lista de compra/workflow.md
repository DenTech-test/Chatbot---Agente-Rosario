# Workflow: Generar lista de compra

- **ID del workflow**: `Ih33GYNAknuIGfEu`
- **Grupo**: `7-Stock`
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-10-28T16:32:54.652Z`

## Propósito

Genera y envía listas de compra, reintenta las no entregadas a las 13 y 17 y recuerda las pendientes. Marca la entrega después de que al menos un dentista recibe el aviso.

Tiene 18 nodos y ramas; la documentación vigente es por nodo. Esta nota conserva el acceso anterior, sin duplicar la configuración.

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
- [11-avisar-falla-de-lista-por-telegram.md](11-avisar-falla-de-lista-por-telegram.md)
- [12-le-llego-la-lista-a-alguien.md](12-le-llego-la-lista-a-alguien.md)
- [13-marcar-lista-enviada.md](13-marcar-lista-enviada.md)
- [14-avisar-lista-sin-entregar-por-telegram.md](14-avisar-lista-sin-entregar-por-telegram.md)
- [15-reintento-de-la-lista.md](15-reintento-de-la-lista.md)
- [16-llego-el-recordatorio.md](16-llego-el-recordatorio.md)
- [17-marcar-recordatorio-enviado.md](17-marcar-recordatorio-enviado.md)
- [18-avisar-recordatorio-sin-entregar-por-telegram.md](18-avisar-recordatorio-sin-entregar-por-telegram.md)

Conexiones y llamadas: `index/7-Stock/Generar lista de compra.md`.

## Historial de cambios

- 2026-09-23: cron original de 3 nodos.
- 2026-10-13: construcción de listas, recordatorio y críticos; los Code de lista y recordatorio descartan ítems sin consultorio para evitar envíos vacíos.
- 2026-10-15: nota simple sustituida por navegación a las 10 notas de nodo; cron deliberadamente sin publicar y sin errorWorkflow (pendiente antes del paso 46).
- 2026-11-03: navegación actualizada contra n8n-nativo; no se eliminaron nodos de este workflow.
