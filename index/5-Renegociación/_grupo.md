# Grupo: 5-Renegociación

## Qué hace este grupo

Fase 3 del plan maestro del "Asesor Dentista": cuando un dentista bloquea
una franja de agenda que pisa turnos ya confirmados, este grupo avisa a
cada paciente afectado y negocia conversacionalmente con él (ida y vuelta,
no solo notifica) hasta lograr un reagendo o, si el paciente lo pide, una
cancelación — el bot inicia la conversación, algo que el resto del sistema
no hace (siempre responde a un mensaje entrante). Un barrido de
mantenimiento cierra las negociaciones que el paciente abandona sin
responder. Los 4 workflows del grupo se disparan encadenados: "Bloquear
horario" (grupo `3-Dentista`) → "Detectar turnos afectados" → "Renegociación
de turno" ⇄ ("Cerebro del agente", grupo `2-Paciente`, deriva las
respuestas del paciente mientras la negociación siga `pendiente`) →
"Cancelar turno (renegociación)" (si el paciente cancela) o el reagendo
directo vía "Reagendar turno" (grupo `2-Paciente`); "Vencer
renegociaciones" corre aparte, una vez por hora, sin que nadie lo dispare.

## Workflows

| Workflow | ID | Tipo de doc | Qué hace (1 línea) | Documentación |
|---|---|---|---|---|
| Detectar turnos afectados | `QQNHlE4sFH5Lt74l` | Por nodo | Detecta qué turnos confirmados pisa un bloqueo y arranca la negociación de cada uno | `nodos/5-Renegociación/Detectar turnos afectados/`, `index/5-Renegociación/Detectar turnos afectados.md` |
| Renegociación de turno | `qaIjHARdOqVI2nIt` | Por nodo | Agente que negocia el reagendo (o cancela, si el paciente lo pide) con el paciente afectado | `nodos/5-Renegociación/Renegociación de turno/`, `index/5-Renegociación/Renegociación de turno.md` |
| Cancelar turno (renegociación) | `D13joDImr3hO0bnL` | Por nodo | Cierra la renegociación solo si se canceló el turno; devuelve éxito o rechazo con mensaje | `nodos/5-Renegociación/Cancelar turno (renegociación)/`, `index/5-Renegociación/Cancelar turno (renegociación).md` |
| Vencer renegociaciones | `Lrwhqj6rgUkI7zDc` | Por nodo | Barrido horario que cierra las renegociaciones abandonadas (72 h o turno ya pasado) | `nodos/5-Renegociación/Vencer renegociaciones/`, `index/5-Renegociación/Vencer renegociaciones.md` |

## Cómo se llaman entre sí y con otros grupos

| Desde (workflow → nodo) | Llama a (workflow, ID) | Para qué |
|---|---|---|
| Detectar turnos afectados → `Call 'Renegociación de turno'` | Renegociación de turno (`qaIjHARdOqVI2nIt`) | Arrancar la negociación (`es_inicio = true`) con el paciente del turno afectado |
| Renegociación de turno → `Call 'Consultar disponibilidad'` | Consultar disponibilidad (`O0HPAy2gzbT3uveh`, grupo `4-Compartidas`) | Ofrecer horarios reales al negociar el reagendo |
| Renegociación de turno → `Call 'Reagendar turno'` | Reagendar turno (`ffX2QZ5G98mx0J4U`, grupo `2-Paciente`) | Confirmar el nuevo horario acordado con el paciente |
| Renegociación de turno → `Call 'Cancelar turno (renegociación)'` | Cancelar turno (renegociación) (`D13joDImr3hO0bnL`) | Cancelar el turno si el paciente lo pide en vez de reprogramar |
| Cancelar turno (renegociación) → `Call 'Cancelar turno'` | Cancelar turno (`PG4C3sSwatVgIMjx`, grupo `2-Paciente`) | Ejecutar la cancelación real (turno + Google Calendar) |
| Vencer renegociaciones → `Call 'Cancelar turno'` | Cancelar turno (`PG4C3sSwatVgIMjx`, grupo `2-Paciente`) | Cancelar el turno de una renegociación que venció sin resolverse |

Quién llama **hacia** este grupo (documentado en el `_grupo.md` del
llamador): "Bloquear horario" (`3-Dentista`) → `Call 'Detectar turnos
afectados'` (arranca la cascada al confirmar un bloqueo); "Cerebro del
agente" (`2-Paciente`) → `Call 'Renegociación de turno'` (deriva las
respuestas del paciente mientras la fila esté `pendiente`).

## Historial de cambios

- 2026-08-11: diseño y construcción completa de la Fase 3 (4 de los 5
  workflows nombrados en el plan original viven en este grupo; el quinto,
  la extensión de "Bloquear horario", vive en `3-Dentista`).
- 2026-09-08/10: doc 4 (cancelación explícita) y `renegociacion-vencida.md`
  (barrido de vencimiento) suman "Cancelar turno (renegociación)" y
  "Vencer renegociaciones".
- 2026-09-24: `_grupo.md` creado en el L7, junto con la documentación
  completa de los 4 workflows. Reemplaza al índice combinado viejo
  (`index/index-Renegociación de turno.md`), que mezclaba estos 4
  workflows con partes de "Bloquear horario", "Cerebro del agente" y
  "Reagendar turno" que ahora viven en los índices de esos otros grupos
  (documentadas en el L2, L3 y L5).

- 2026-11-10: Cancelar turno (renegociación) pasa a seis notas por nodo y un índice propio (turnos-antes-de-salida, publicado 01/11).
