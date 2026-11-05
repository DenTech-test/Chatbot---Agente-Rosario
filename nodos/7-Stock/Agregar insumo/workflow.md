# Workflow: Agregar insumo

- **ID del workflow**: `8vA87uY3ucUcZoJ7`
- **Grupo**: `7-Stock`
- **Estado**: Productivo; publicado = borrador.
- **`updatedAt` documentado**: `2026-11-01T01:39:15.830Z`

## Propósito

Agrega insumos y sincroniza solo si el alta devolvió ok. Los resultados inválidos o duplicados responden sin sincronizar.

Tiene 5 nodos y ramas; la documentación vigente es por nodo. Esta nota conserva el acceso anterior, sin duplicar la configuración.

## Documentación vigente

- [01-when-executed-by-another-workflow.md](01-when-executed-by-another-workflow.md)
- [02-agregar-insumo-a-la-base.md](02-agregar-insumo-a-la-base.md)
- [03-se-agrego.md](03-se-agrego.md)
- [04-call-sincronizar-pantalla-de-stock.md](04-call-sincronizar-pantalla-de-stock.md)
- [05-respuesta.md](05-respuesta.md)

Conexiones y llamadas: `index/7-Stock/Agregar insumo.md`.

## Historial de cambios

- 2026-09-26 (`today's plan/control-de-stock.md`, paso 47): workflow creado
  (n8n `createdAt` 2026-09-26).
- 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
  2026-09-28T19:31:31.750Z).

- 2026-10-26: C1 documentado contra publicado = borrador; query completa, validación numérica y nuevos resultados.
- 2026-11-03: navegación actualizada contra n8n-nativo; no se eliminaron nodos de este workflow.
