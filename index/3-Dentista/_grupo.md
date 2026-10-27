# Grupo: 3-Dentista

## Qué hace este grupo

Todo lo que atiende al dentista por WhatsApp: el agente conversacional
("Asesor dentista") y las tools que usa para consultar/bloquear su agenda,
cancelar/reagendar/agendar turnos de sus pacientes, y derivar a Stock.
"Asesor dentista" es el único punto de entrada del grupo — las demás tools
nunca se invocan directo desde fuera de este grupo, solo desde el Asesor
(salvo "Detectar turnos afectados", que "Bloquear horario" invoca en el
grupo `5-Renegociación`).

"Agendar turno (dentista)", "Cancelar turno (dentista)" y "Reagendar turno
(dentista)" son clones de sus equivalentes de paciente (`2-Paciente`), con la
autorización cambiada de `cliente_id` a `dentista_id` y una llamada al sub-workflow compartido `Avisar al paciente` que
avisa al paciente por WhatsApp cuando el dentista actúa sobre su turno (ver
`today's plan/notificacion-acciones-dentista.md`). Los tres invocan a
`Sincronizar turno con Calendar` (`6-Calendar`), igual que sus equivalentes
de paciente.

## Workflows

| Workflow | ID | Tipo de doc | Qué hace (1 línea) | Documentación |
|---|---|---|---|---|
| Asesor dentista | `ATCmt3cnHKezcwZw` | Por nodo | Agente conversacional de WhatsApp para dentistas; enruta a las tools de este grupo, a Stock y a los demás grupos | `nodos/3-Dentista/Asesor dentista/`, `index/3-Dentista/Asesor dentista.md` |
| Bloquear horario | `pysarHA4RAN2DVit` | Por nodo | Bloquea un rango de fecha(s)/hora(s) en la agenda de un dentista, con cobertura parcial | `nodos/3-Dentista/Bloquear horario/`, `index/3-Dentista/Bloquear horario.md` |
| Consultar agenda propia | `OiYh8KSPIoyxcnIX` | Simple (`workflow.md`) | Lista los próximos turnos confirmados del dentista | `nodos/3-Dentista/Consultar agenda propia/workflow.md` |
| Consultar bloqueos propios | `939oGHOgnuYil45K` | Simple (`workflow.md`) | Lista los bloqueos de agenda vigentes del dentista | `nodos/3-Dentista/Consultar bloqueos propios/workflow.md` |
| Buscar paciente por nombre | `Tg36zktXWXiLjkjT` | Simple (`workflow.md`) | Busca pacientes por coincidencia parcial de nombre | `nodos/3-Dentista/Buscar paciente por nombre/workflow.md` |
| Consultar turnos afectados por bloqueo | `PNAjDFEmBDfemoZP` | Simple (`workflow.md`) | Preview de qué turnos confirmados caen dentro de un rango a bloquear | `nodos/3-Dentista/Consultar turnos afectados por bloqueo/workflow.md` |
| Agendar turno (dentista) | `2LPXRyLlHfLdU4lH` | Por nodo | Agenda un turno nuevo en nombre del dentista y avisa al paciente por WhatsApp | `nodos/3-Dentista/Agendar turno (dentista)/`, `index/3-Dentista/Agendar turno (dentista).md` |
| Cancelar turno (dentista) | `dOYqA4iAM1OVenKT` | Por nodo | Cancela el turno de un paciente en nombre del dentista y avisa por WhatsApp | `nodos/3-Dentista/Cancelar turno (dentista)/`, `index/3-Dentista/Cancelar turno (dentista).md` |
| Reagendar turno (dentista) | `lY33QUWMDnhzyZMX` | Por nodo | Reagenda el turno de un paciente en nombre del dentista y avisa por WhatsApp | `nodos/3-Dentista/Reagendar turno (dentista)/`, `index/3-Dentista/Reagendar turno (dentista).md` |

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
| Asesor dentista → `Call 'Stock'2` | Stock (`p3z8kXAtFMURi26C`, grupo `7-Stock`) | Camino directo: el `Clasificador` dijo stock |
| Asesor dentista → `Call 'Stock'` | Stock (`p3z8kXAtFMURi26C`, grupo `7-Stock`) | Camino de respaldo: el `AI Agent` contestó `DERIVAR_STOCK` |
| Bloquear horario → `Call 'Detectar turnos afectados'` | Detectar turnos afectados (`QQNHlE4sFH5Lt74l`, grupo `5-Renegociación`) | Arrancar la cascada de renegociación de los turnos afectados |
| Agendar turno (dentista) → `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`, grupo `6-Calendar`) | Crear el evento del turno agendado en Google Calendar |
| Cancelar turno (dentista) → `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`, grupo `6-Calendar`) | Borrar el evento del turno cancelado en Google Calendar |
| Reagendar turno (dentista) → `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`, grupo `6-Calendar`) | Actualizar el evento del turno reagendado en Google Calendar |
| Agendar turno (dentista) (`2LPXRyLlHfLdU4lH`, publicado) → `Call 'Avisar al paciente'` | Avisar al paciente (`JZEfWBgoX5MWKhxJ`) | Execute Workflow; espera el resultado (`waitForSubWorkflow: true`) |
| Cancelar turno (dentista) (`dOYqA4iAM1OVenKT`, publicado) → `Call 'Avisar al paciente'` | Avisar al paciente (`JZEfWBgoX5MWKhxJ`) | Execute Workflow; espera el resultado (`waitForSubWorkflow: true`) |
| Reagendar turno (dentista) (`lY33QUWMDnhzyZMX`, publicado) → `Call 'Avisar al paciente'` | Avisar al paciente (`JZEfWBgoX5MWKhxJ`) | Execute Workflow; espera el resultado (`waitForSubWorkflow: true`) |


## Historial de cambios

- 2026-09-24: Creado en el L5, con las 6 filas de workflows documentados en
  ese lote (Asesor dentista, Bloquear horario y las 4 tools simples) y la
  tabla de llamadas entre workflows.
- 2026-09-24 (L6): agregadas las 3 filas de "Agendar/Cancelar/Reagendar turno
  (dentista)" (documentación completa, `Por nodo`) y sus 3 llamadas a
  `Sincronizar turno con Calendar` (`6-Calendar`).
- 2026-09-28 (L11): revisados contra n8n Asesor dentista, Consultar agenda propia, Consultar bloqueos propios y Reagendar turno (dentista); las llamadas entre workflows no cambiaron.
- 2026-10-01: Asesor dentista revisado contra n8n (escalón 4: clasificador antes del agente, 31 nodos); suma la llamada `Call 'Stock'2` a Stock.

- 2026-10-26: llamadas al aviso compartido verificadas con n8n-nativo; se distingue lo publicado de los borradores apagados.
