# Acciones esperadas del agente

Registro vivo de qué acciones/herramientas (tools) se espera que el "cerebro
del agente" (Flujo B) termine teniendo. Transversal a los flujos — no se
vacía ni se archiva junto con un flujo puntual, sigue viviendo acá aunque el
flujo activo cambie. Se actualiza el estado de cada acción a medida que se
va construyendo (ver "Estructura base + una herramienta a la vez" en
`today's plan/cerebro-del-agente.md`).

> Complementa a `Comportamiento esperado del bot.md` (misma carpeta): ese
> describe el comportamiento end-to-end por rol paso a paso y **sin
> estados**; este es el inventario de tools con su ✅/⬜.

## Estado

Auditado contra el estado real de n8n (`n8n_list_workflows` + estructura del
workflow `Cerebro del agente`) el 2026-08-07 — ver conversación de esa fecha.
Las 5 tools de turnos ya estaban conectadas al AI Agent desde antes, pero
esta tabla no se había actualizado.

| # | Acción | Para quién | Qué necesita | Estado |
|---|---|---|---|---|
| 1 | ~~Agendar turno~~ | Paciente | Supabase insert en `turnos` + Google Calendar (crear evento). Depende de #4 (no inventar horario) | ✅ Hecho — workflow `Agendar turno`, tool conectada en `Cerebro del agente`. Desde 2026-08-08, si el dentista/horario pedido no está libre, el agente también negocia ofreciendo un dentista alternativo a esa misma hora (`prompt-cerebro.md`, regla 1) |
| 2 | ~~Cambiar/reprogramar turno~~ | Paciente | Supabase update en `turnos` + Google Calendar (mover evento) | ✅ Hecho — workflow `Reagendar turno`, tool conectada en `Cerebro del agente`. Desde 2026-08-08, mismo comportamiento de negociación que #1 (regla 3) |
| 3 | ~~Cancelar turno~~ | Paciente | Supabase update `estado` en `turnos` + Google Calendar (cancelar evento) | ✅ Hecho — workflow `Cancelar turno`, tool conectada en `Cerebro del agente`. Reprobado end-to-end por chat por Dueño (2026-08-09): agendar → cancelar → se borra del Google Calendar y queda `cancelado` en Supabase, liberando el horario |
| 4 | ~~Consultar disponibilidad~~ | Paciente | Query a `turnos` (y/o Google Calendar freebusy) por dentista/tratamiento/rango de fechas | ✅ Hecho — workflow `Consultar disponibilidad`, tool conectada en `Cerebro del agente` |
| 5 | ~~Consultar mis turnos~~ | Paciente | Query a `turnos` filtrando por `cliente_id` | ✅ Hecho — workflow `Consultar mis turnos`, tool conectada en `Cerebro del agente` |
| 6 | Consultar agenda propia | Dentista (admin) | Query a `turnos` filtrando por `dentista_id` + tratamiento/fecha/paciente | ✅ Hecho — workflow `Consultar agenda propia`, tool conectada en `Asesor Dentista` (antes en `Cerebro del agente`, reconectada el 2026-08-10 al separar los agentes). Reprobado por chat por Dueño (2026-08-09): devuelve la lista real de turnos/tratamientos del dentista que pregunta |
| 7 | Derivar a humano | Ambos | Marcar la conversación para que un dentista humano la tome (Chatwoot assignee o flag `_humano` en Redis, mismo mecanismo que ya usa "recepción de mensajes" para el camino inverso) | ⬜ Pendiente — plan liviano registrado en `futuras mejoras/derivacion-a-dentistas.md`. **Sin marcar ✅ a propósito, ver nota de la sesión 2026-08-11 en `pickup/handoff/latest.md`**: existe `Derivar a dentista` (`z976901fyjbuhaBy`), tool conectada y probada en `Cerebro del agente` desde el 2026-08-10, pero es la "derivación mínima real" (decisión 8 de `asesor-dentista.md`) — solo etiqueta `necesita-dentista` en Chatwoot, sin Chatwoot assignee/flag `_humano` ni el aviso por canal externo que esta fila describía originalmente. Queda para que Dueño confirme si esa versión mínima ya cierra el alcance de esta fila o si sigue pendiente el mecanismo completo |
| 8 | Reprogramación masiva | Dentista (admin) | Afecta múltiples turnos a la vez — la más compleja, dejarla para el final | ✅ Hecho — Fase 3 del plan maestro ("renegociación conversacional completa", no solo notificar). Workflows `Detectar turnos afectados` y `Renegociación de turno` (nuevos) + extensión de `Bloquear horario`, `Cerebro del agente` (enrutamiento) y `Reagendar turno` (auto-resolución). Probado de punta a punta en producción el 2026-08-11: bloqueo real que pisó un turno confirmado → el bot inició la conversación por WhatsApp sin que el paciente escribiera nada → negociación completa → turno reagendado en Supabase + Google Calendar → `renegociaciones_activas.estado='resuelta'`, todo verificado contra ejecuciones reales de n8n y consultas directas a Supabase. Ver `nodos/nodos-Renegociación de turno/` e `index/index-Renegociación de turno.md` |
| 9 | Rol admin general (dueño de la clínica) | Dueño (dueño) | Un rol nuevo (`admin`, distinto de `cliente`/`dentista`) que pueda pedirle al bot la agenda de cualquier dentista por nombre — a diferencia del rol `dentista`, que solo debe ver la suya propia. Sin esto, Dueño no tiene forma de probar/administrar el sistema desde su propio número sin pisar datos de prueba de otros roles | ❌ Descartada (decisión 2026-08-10, ver `futuras mejoras/rol-admin-general.md`) — se resuelve mejor compartiendo los 4 calendarios de Google entre dentistas (`futuras mejoras/compartir-calendarios-con-dentistas.md`), solución visual sin construcción en n8n. El input `rol` quedó reservado sin uso en el trigger de `Asesor Dentista` por si hiciera falta retomarla |
| 10 | Bloquear horario (dentista) | Dentista | Rango de fecha(s)/hora(s) a bloquear en la propia agenda (vacaciones, imprevisto, viaje) — inserta en `bloqueos_agenda` (tabla nueva) y refleja un evento por día en el Google Calendar del dentista | ✅ Hecho — workflow `Bloquear horario` (`pysarHA4RAN2DVit`), tool `Call 'Bloquear horario'` conectada en `Asesor Dentista`. Probado en producción el 2026-08-11 (bloqueo real de rango multi-día, 4 eventos creados en Google Calendar, `Consultar disponibilidad` ya no ofrece esos horarios a pacientes). Desde el 2026-09-05 también lo dispara un aviso de ausencia ("el martes no atiendo", con o sin "movémelos"): el Asesor muestra antes qué turnos quedan afectados y, con el OK, bloquea y arranca la renegociación con cada paciente (retest end-to-end 6/6 el 2026-09-16, `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`) |
| 11 | Cancelar turno de un paciente (dentista) | Dentista | Cancela el turno de un paciente en nombre del dentista, autorizado por `dentista_id` (no `cliente_id`) — libera el horario y borra el evento de Google Calendar | ✅ Hecho — workflow `Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`, clon de `Cancelar turno`), tool `Call 'Cancelar turno (dentista)'` conectada en `Asesor Dentista`. Probado el 2026-08-10 (paso 6.8) |
| 12 | Reagendar turno de un paciente (dentista) | Dentista | Cambia fecha/hora del turno de un paciente en nombre del dentista, autorizado por `dentista_id`, revalidando disponibilidad antes de escribir el cambio | ✅ Hecho — workflow `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`, clon de `Reagendar turno`), tool `Call 'Reagendar turno (dentista)'` conectada en `Asesor Dentista`. Probado el 2026-08-10 (paso 6.8) |

## Por qué cada una

- **Agendar / cambiar / cancelar turno**: pedidas explícitamente por Dueño,
  son las 3 acciones núcleo del bot (ver `CONTEXT.md`).
- **Consultar disponibilidad**: requisito explícito de `CONTEXT.md` — el
  agente nunca debe confirmar un horario sin chequearlo en vivo contra la
  base ("never inventing availability"). Debería construirse antes o junto
  con "Agendar turno", ya que esa acción depende de esta.
- **Consultar mis turnos**: cubre la pregunta típica de paciente "¿cuándo es
  mi próximo turno?".
- **Consultar agenda propia**: requisito explícito de `CONTEXT.md` sobre el
  rol "administrador" (dentista) — ej. "¿cuántos blanqueamientos tengo hoy?",
  "¿cuándo vuelvo a ver a Fulano?".
- **Derivar a humano**: cubre el caso de `CONTEXT.md` — cuando surge un tema
  específico de odontología que el agente no puede manejar, deriva directo
  al dentista correspondiente.
- **Reprogramación masiva**: mencionada en `CONTEXT.md` como caso de uso de
  administrador, pero de mayor complejidad (afecta múltiples turnos a la
  vez) — se deja para el final, después de que agendar/cambiar/cancelar
  individual ya estén probadas.
- **Rol admin general**: no estaba en el diseño original de `CONTEXT.md`
  (que solo distingue `cliente`/`dentista`) — surgió al probar "Consultar
  agenda propia": Dueño, como dueño de la clínica, necesita poder ver la
  agenda de cualquier dentista (para probar, y a futuro para administrar de
  verdad), mientras que un dentista real (Dentista A, Dentista B) solo debe
  poder ver la suya. Sin un tercer rol, esas dos necesidades chocan.
  Descartada el 2026-08-10 a favor de compartir los 4 calendarios de Google
  entre dentistas — resuelve la misma necesidad sin construir nada en n8n.
- **Bloquear horario / Cancelar y reagendar turno de un paciente (dentista)**:
  surgieron el 2026-08-07/09 al pensar la herramienta completa del "asesor
  de secretaría" para los dentistas, no solo consultar (fila #6) — un
  dentista real necesita poder actuar sobre su agenda (ausentarse,
  cancelar/mover un turno de un paciente), no solo mirarla. Son acciones
  privilegiadas (autorizadas por `dentista_id`, no `cliente_id`), por eso
  viven en un agente separado (`Asesor Dentista`) en vez de sumarse como
  reglas del agente de pacientes — ver decisión 1 de
  `today's plan/asesor-dentista.md`.

## Cómo actualizar

Cuando una acción pase de diseño a "probada en n8n" (mismo criterio que el
punto 6 del "Flujo de trabajo" en `AGENTS.md`), marcarla acá como ✅ y anotar
en qué flujo/nodo quedó implementada (referencia a `nodos/` o
`Archivo/<flujo>/nodes/` según corresponda). Si surge una acción nueva no
prevista acá, agregarla a la tabla con su fila y su "por qué".
