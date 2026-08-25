# Horario de atención configurable (en vez de hardcodeado) — pendiente

Este archivo es solo referencia. No forma parte del plan activo (ver
`today's plan/latest.md`, flujo `Calendario`).

## Qué quedó pendiente

El Code "Calcular slots libres" del Trigger 1 (armado hoy, 2026-07-25)
define el horario de atención como una constante fija dentro del propio
código (`HORARIO_ATENCION`, objeto por día de semana, Lunes a Viernes
9:00–18:00, sábado/domingo cerrado) — decisión ya tomada y aprobada para
esta primera versión ("horario de atención hardcodeado por ahora", ver
`latest.md` sección 1).

Limitaciones de este approach que quedaron para más adelante:
- Es el **mismo horario para los 4 dentistas** — no contempla que un
  dentista atienda medio día o tenga días distintos a otro.
- Cualquier cambio (ej. la clínica extiende el horario, o cierra un feriado
  puntual) requiere editar el Code node en n8n, no algo que Dueño pueda
  tocar sin entrar al workflow.

## Próximo paso cuando se retome

1. Evaluar mover el horario de atención a una tabla en Supabase (ej.
   `horarios_atencion` con `dentista_id, dia_semana, hora_inicio,
   hora_fin`, o una versión más simple compartida entre todos si no hace
   falta por-dentista todavía).
2. Si se mueve a Supabase, agregar un Postgres previo al Code (mismo patrón
   que "Duración del tratamiento") que traiga el horario del
   `dentista_id` + día de semana de la `fecha` consultada, y que el Code
   lea ese resultado en vez de la constante `HORARIO_ATENCION`.
3. Contemplar feriados/excepciones puntuales (tabla aparte o columna) si en
   algún momento hace falta — no meterlo en el diseño hasta que sea un
   problema real.
