# Grupo: 3-Dentista

## Qué hace este grupo

Todo lo que atiende al dentista por WhatsApp: el agente conversacional
("Asesor dentista") y las tools que usa para consultar/bloquear su agenda,
cancelar/reagendar/agendar turnos de sus pacientes, y derivar a Stock.
"Asesor dentista" es el único punto de entrada del grupo — las demás tools
nunca se invocan directo desde fuera de este grupo, solo desde el Asesor
(salvo "Detectar turnos afectados", que "Bloquear horario" invoca en el
grupo `5-Renegociación`).

**Pendiente (L6)**: "Agendar turno (dentista)", "Cancelar turno (dentista)"
y "Reagendar turno (dentista)" todavía no están documentados en la
estructura nueva — sus filas quedan en ⬜ hasta ese lote.

## Workflows

| Workflow | ID | Tipo de doc | Qué hace (1 línea) | Documentación |
|---|---|---|---|---|
| Asesor dentista | `ATCmt3cnHKezcwZw` | Por nodo | Agente conversacional de WhatsApp para dentistas; enruta a las tools de este grupo, a Stock y a los demás grupos | `nodos/3-Dentista/Asesor dentista/`, `index/3-Dentista/Asesor dentista.md` |
| Bloquear horario | `pysarHA4RAN2DVit` | Por nodo | Bloquea un rango de fecha(s)/hora(s) en la agenda de un dentista, con cobertura parcial | `nodos/3-Dentista/Bloquear horario/`, `index/3-Dentista/Bloquear horario.md` |
| Consultar agenda propia | `OiYh8KSPIoyxcnIX` | Simple (`workflow.md`) | Lista los próximos turnos confirmados del dentista | `nodos/3-Dentista/Consultar agenda propia/workflow.md` |
| Consultar bloqueos propios | `939oGHOgnuYil45K` | Simple (`workflow.md`) | Lista los bloqueos de agenda vigentes del dentista | `nodos/3-Dentista/Consultar bloqueos propios/workflow.md` |
| Buscar paciente por nombre | `Tg36zktXWXiLjkjT` | Simple (`workflow.md`) | Busca pacientes por coincidencia parcial de nombre | `nodos/3-Dentista/Buscar paciente por nombre/workflow.md` |
| Consultar turnos afectados por bloqueo | `PNAjDFEmBDfemoZP` | Simple (`workflow.md`) | Preview de qué turnos confirmados caen dentro de un rango a bloquear | `nodos/3-Dentista/Consultar turnos afectados por bloqueo/workflow.md` |
| Agendar turno (dentista) | `2LPXRyLlHfLdU4lH` | ⬜ pendiente L6 | Agenda un turno nuevo en nombre del dentista | — |
| Cancelar turno (dentista) | `dOYqA4iAM1OVenKT` | ⬜ pendiente L6 | Cancela el turno de un paciente en nombre del dentista | — |
| Reagendar turno (dentista) | `lY33QUWMDnhzyZMX` | ⬜ pendiente L6 | Reagenda el turno de un paciente en nombre del dentista | — |

## Cómo se llaman entre sí y con otros grupos

| Desde (workflow → nodo) | Llama a (workflow, ID) | Para qué |
|---|---|---|
| Cerebro del agente (`2-Paciente`) → `Call 'Asesor dentista'` | Asesor dentista (`ATCmt3cnHKezcwZw`) | Enrutar cuando quien escribe es un dentista |
| Asesor dentista → `Call 'Consultar agenda propia'` | Consultar agenda propia (`OiYh8KSPIoyxcnIX`) | Traer los turnos vigentes del dentista |
| Asesor dentista → `Call 'Bloquear horario'` | Bloquear horario (`pysarHA4RAN2DVit`) | Bloquear un rango de fecha(s)/hora(s) |
| Asesor dentista → `Call 'Cancelar turno (dentista)'` | Cancelar turno (dentista) (`dOYqA4iAM1OVenKT`) | Cancelar el turno de un paciente |
| Asesor dentista → `Call 'Reagendar turno (dentista)'` | Reagendar turno (dentista) (`lY33QUWMDnhzyZMX`) | Reagendar el turno de un paciente |
| Asesor dentista → `Call 'Consultar disponibilidad'` | Consultar disponibilidad (`O0HPAy2gzbT3uveh`, grupo `4-Compartidas`) | Chequear horarios libres |
| Asesor dentista → `Call 'Consultar bloqueos propios'` | Consultar bloqueos propios (`939oGHOgnuYil45K`) | Traer bloqueos vigentes del dentista |
| Asesor dentista → `Call 'Buscar paciente por nombre'` | Buscar paciente por nombre (`Tg36zktXWXiLjkjT`) | Resolver `cliente_id` por nombre |
| Asesor dentista → `Call 'Agendar turno (dentista)'` | Agendar turno (dentista) (`2LPXRyLlHfLdU4lH`) | Agendar un turno nuevo |
| Asesor dentista → `Call 'Consultar turnos afectados por bloqueo'` | Consultar turnos afectados por bloqueo (`PNAjDFEmBDfemoZP`) | Preview de a quién afecta un bloqueo |
| Asesor dentista → `Call 'Stock'` | Stock (`p3z8kXAtFMURi26C`, grupo `7-Stock`) | Derivar consultas/avisos de insumos y asistencia |
| Bloquear horario → `Call 'Detectar turnos afectados'` | Detectar turnos afectados (`QQNHlE4sFH5Lt74l`, grupo `5-Renegociación`) | Arrancar la cascada de renegociación de los turnos afectados |

## Historial de cambios

- 2026-09-24: Creado en el L5, con las 6 filas de workflows documentados en
  este lote (Asesor dentista, Bloquear horario y las 4 tools simples) y la
  tabla de llamadas entre workflows. Las 3 filas de "Agendar/Cancelar/
  Reagendar turno (dentista)" quedan pendientes del L6.
