# Workflow: Barrido de turnos sin confirmar

- **ID del workflow**: `E4G8z2LvH7jl2XnI`
- **Grupo**: `7-Stock`
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:38:43.175Z`

## Propósito

Cierra automáticamente los turnos sin confirmar por dentista; continúa tras fallas y emite un único resumen al terminar.

Tiene 8 nodos y ramas; la documentación vigente es por nodo. Esta nota conserva el acceso anterior, sin duplicar la configuración.

## Documentación vigente

- [01-schedule-trigger.md](01-schedule-trigger.md)
- [02-dentistas-a-revisar.md](02-dentistas-a-revisar.md)
- [03-loop-over-items.md](03-loop-over-items.md)
- [04-call-registrar-cierre-de-dia.md](04-call-registrar-cierre-de-dia.md)
- [05-marcar-resultado-del-dentista.md](05-marcar-resultado-del-dentista.md)
- [06-resumir-barrido.md](06-resumir-barrido.md)
- [07-hubo-fallos.md](07-hubo-fallos.md)
- [08-avisar-fallas-del-barrido-por-telegram.md](08-avisar-fallas-del-barrido-por-telegram.md)

Conexiones y llamadas: `index/7-Stock/Barrido de turnos sin confirmar.md`.

## Historial de cambios

- 2026-09-22 (`today's plan/control-de-stock.md`, paso 35): workflow creado y
  probado a mano contra los turnos de prueba; se corrigió el bug de los
  arrays; después, guarda `hora_cierre_dia IS NOT NULL` en `Dentistas a
  revisar`.
- 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt
  2026-09-26T19:18:16.955Z).
- 2026-11-03: navegación actualizada contra n8n-nativo; no se eliminaron nodos de este workflow.
