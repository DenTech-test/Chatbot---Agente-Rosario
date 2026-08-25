# Renegociación en cascada de turnos (mejora futura)

**Actualización 2026-08-09**: confirmado con Dueño como **Fase 3** del plan
maestro de `today's plan/asesor-dentista.md` (ver su sección "Plan maestro").
Alcance confirmado: **renegociación conversacional completa** (no solo
notificar + primera oferta) — el bot negocia ida y vuelta con cada paciente
afectado hasta lograr una nueva confirmación, igual que ya hace hoy al
agendar/reagendar. El mecanismo de bloqueo de agenda que dispara la cascada
ya no es una decisión pendiente: es la tabla `bloqueos_agenda` que se está
construyendo en la Fase 1 (`dentista_id`, `fecha`, `hora_inicio`,
`hora_fin`). Sigue pendiente de diseñar la pieza nueva: mensajes salientes
iniciados por el bot (no en respuesta a un mensaje entrante) y el estado
conversacional de "este paciente está a mitad de una renegociación". Se
retoma una vez la Fase 1 esté probada en producción.

Contexto de una conversación con Dueño del 2026-07-25, mientras se diseñaba
el sistema de reservas (`flows/Calendario/`). Solo referencia — no forma
parte del alcance actual, se documenta acá para no perder el contexto.

## Plan liviano (registrado 2026-08-07 — fila #8 de `Acciones esperadas del agente.md`)

Tercera función de la lista ("Reprogramación masiva"), después de
"Consultar agenda propia" y "Derivar a humano" — vos mismo la marcaste como
la más compleja, se deja para el final a propósito.

Todavía **no** es un plan completo con nodos/parámetros — depende de que las
otras dos ya estén construidas y probadas (ver "Dependencias antes de poder
construir esto" más abajo, sigue vigente) y de decisiones de diseño propias
que no se resolvieron en esta sesión: la tabla/mecanismo de bloqueo de
agenda (`bloqueos_agenda` vs. reutilizar `turnos`) y el estado
conversacional de la negociación.

Cuando le toque el turno: retomar este archivo completo (no solo esta
sección), confirmar con Dueño las decisiones de diseño pendientes listadas
arriba, y recién ahí escribir el plan completo en `today's plan/latest.md`
siguiendo el flujo de trabajo de "Construcción nueva" de `AGENTS.md`.

## Escenario

Un dentista tiene un imprevisto y necesita cancelar una franja horaria de un
día puntual (ej. de 12:00 a 15:00). El sistema debe:

1. Detectar qué turnos confirmados caen dentro de esa franja bloqueada.
2. Notificar a cada paciente afectado que su turno fue cancelado.
3. Ofrecerle un nuevo horario y negociar conversacionalmente hasta lograr
   una nueva confirmación — priorizando no perder al cliente antes que
   ofrecer la primera opción disponible.

### Ejemplo de conversación
```
Agente: Dentista B tuvo que cancelar tu turno. Te puedo ofrecer horario
        para la semana que viene, el martes tengo lugar.
Cliente: El martes no puedo, ¿para la semana siguiente tenés algo?
Agente: [busca disponibilidad en la semana siguiente y ofrece opciones
         hasta lograr una nueva confirmación]
```

## Mecanismo de aviso del dentista al bot

El dentista le avisa directo al bot por WhatsApp (mismo número). El bot lo
identifica como staff (no como paciente) por número de teléfono, usando la
columna `rol` de la tabla `clientes` (`rol='dentista'`), y le habilita un set
de tools distinto al de un paciente normal.

## Bloqueo de agenda por el dentista (licencias, viajes, imprevistos)

Debate resuelto durante el diseño: **el Google Calendar de cada dentista
queda de solo lectura** (compartido en modo "ver detalles"), nunca de
edición directa. El dentista no carga eventos ("licencia", "viaje", bloqueo
de franja) directamente en Calendar.

Motivo: si el dentista pudiera editar Calendar directamente, Supabase (la
fuente de verdad real de disponibilidad) no se enteraría del bloqueo, y el
bot seguiría ofreciendo esos horarios a los pacientes. Mantener a Supabase
como único punto de escritura evita esa desincronización.

En su lugar, el dentista le avisa al bot por WhatsApp ("no atiendo el 3 y 4
de agosto" / "cancelo mis turnos de hoy de 12 a 15"), y el bot:
- Crea el bloqueo en Supabase (tabla a definir — candidatos: una tabla
  `bloqueos_agenda` con `dentista_id, fecha_inicio, fecha_fin, motivo`, o
  reutilizar `turnos` con un estado especial).
- Refleja el bloqueo como evento en el Google Calendar del dentista (para
  que se vea visualmente).
- Si el bloqueo pisa turnos ya confirmados, dispara el flujo de
  renegociación en cascada descrito arriba.

Este mismo mecanismo cubre tanto "cancelo hoy de 12 a 15" (bloqueo corto)
como "me tomo licencia la semana que viene" (bloqueo largo) — es la misma
operación con distinto alcance temporal, no dos features separadas.

## Dependencias antes de poder construir esto

- Sistema base de reservas funcionando (agendar/cancelar/reagendar/consultar
  disponibilidad) — ver plan en `Archivo/Calendario/planes/` una vez
  construido.
- Identificación de dentistas como staff ya funcionando (columna `rol` de
  `clientes`, whitelist de número de teléfono).
- Definir la tabla/mecanismo de bloqueo de agenda.
- Diseñar el estado conversacional de la negociación (cómo el bot recuerda,
  dentro de una misma conversación, que está en medio de reagendar un turno
  específico y no perder el hilo si el paciente tarda en responder).
