# Anticipación mínima para reservar un turno — pendiente

Este archivo es solo referencia. No forma parte del plan activo (ver
`today's plan/latest.md`, flujo `Calendario`).

## Qué quedó pendiente

El Trigger 1 ("Consultar disponibilidad") y el Trigger 2 ("Agendar turno")
del flujo `Calendario`, tal como quedaron armados hoy (2026-07-25), no
aplican ninguna anticipación mínima: si hay un slot libre calculado por el
Code "Calcular slots libres", se puede ofrecer y agendar aunque sea dentro
de los próximos minutos (ej. un paciente escribiendo a las 14:50 podría
agendar un turno a las 15:00).

Se habló de agregar una anticipación mínima configurable (ej. no ofrecer
slots que empiecen en menos de X horas desde el momento de la consulta),
para que la clínica tenga tiempo de prepararse / no se agende algo
imposible de cumplir a último momento. Quedó fuera del alcance de esta
sesión para no bloquear el armado del Trigger 1.

## Próximo paso cuando se retome

1. Definir el valor de anticipación mínima (en minutos, mismo patrón que
   las ventanas de recordatorio del Trigger 5 — un nodo Set al principio
   con la distancia fácilmente editable).
2. Aplicar el filtro en el Code "Calcular slots libres" (Trigger 1):
   descartar del array `slotsLibres` cualquier slot cuyo `hora_inicio`
   quede a menos de esa distancia desde "ahora" (mismo día).
3. Revalidar lo mismo en el Postgres "Revalidar slot libre" del Trigger 2
   (Agendar turno) y del Trigger 4 (Reagendar turno) — no alcanza con
   filtrarlo solo en la consulta de disponibilidad, porque igual que con la
   concurrencia (ver `latest.md` sección 2, "Revalidar disponibilidad justo
   antes de escribir"), puede pasar tiempo entre que se ofrece el slot y se
   confirma.
