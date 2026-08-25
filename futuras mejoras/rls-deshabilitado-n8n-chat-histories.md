# RLS deshabilitado en `n8n_chat_histories` — referencia para revisión futura

Este archivo es solo referencia, no forma parte de ningún plan de trabajo
actual. Documenta un hallazgo de seguridad para no perderlo, a revisar
cuando Dueño tenga tiempo — explícitamente no se soluciona ahora
(2026-08-07).

## El problema

`mcp__supabase__list_tables` marcó un advisory de nivel **crítico**: la
tabla `public.n8n_chat_histories` (la que usa el nodo `Postgres Chat
Memory` de `Cerebro del agente`, y del futuro `Asesor Dentista`) tiene Row
Level Security deshabilitado. Es la única tabla del proyecto en ese estado
— `clientes`, `turnos`, `tratamientos`, `mensajes_historial`,
`resumenes_conversaciones` sí tienen RLS habilitado.

Con RLS deshabilitado, cualquiera con la `anon key` del proyecto puede leer
o modificar todas las filas de esa tabla — expone el historial completo de
conversaciones (de pacientes y, a futuro, de dentistas) si esa key llegara
a filtrarse o usarse desde un cliente que no sea n8n.

## SQL de remediación (no aplicado)

```sql
ALTER TABLE public.n8n_chat_histories ENABLE ROW LEVEL SECURITY;
```

**Ojo**: habilitar RLS sin definir políticas bloquea todo acceso a la
tabla, incluido el de n8n vía la credencial de servicio si esa credencial
usa la `anon`/`authenticated` key en vez de la `service_role` key. Antes de
correr este SQL hay que:
1. Confirmar qué credencial usa el nodo `Postgres Chat Memory` (`Postgres
   account`) — si es `service_role`, RLS no la afecta y el `ALTER TABLE`
   solo sería seguro correrlo directo. Si es `anon`/`authenticated`, hace
   falta al menos una política que permita el acceso que n8n necesita antes
   de habilitar RLS.
2. Decidir si conviene la misma relación de siempre en este proyecto (n8n
   accede vía service role, sin políticas granulares) — sería el enfoque
   más simple, mismo criterio que ya aplica al resto de las tablas.

## Cuándo retomar

Cuando Dueño quiera avanzar, confirmar primero qué credencial usa
`Postgres Chat Memory` en n8n, y entra como tarea puntual/mecánica en el
flujo de trabajo normal del proyecto (ver `AGENTS.md`) — no necesita
discusión de diseño, es aplicar el `ALTER TABLE` con la política correcta
si hace falta.
