# Grupo: 2-Paciente

## Qué hace este grupo

Todo lo que atiende al paciente por WhatsApp: el agente conversacional
("Cerebro del agente") y las cinco tools que usa para agendar, reagendar,
cancelar y consultar turnos, más guardar el nombre completo del paciente
cuando lo recibe. "Cerebro del agente" es el único punto de entrada del
grupo — las cinco tools nunca se invocan directo desde fuera de este
grupo, solo desde el Cerebro.

## Workflows

| Workflow | ID | Tipo de doc | Qué hace (1 línea) | Documentación |
|---|---|---|---|---|
| Cerebro del agente | `5ap95dap1xBGUVTw` | Por nodo | Agente conversacional de WhatsApp para pacientes; enruta a las tools de este grupo y a los demás grupos | `nodos/2-Paciente/Cerebro del agente/`, `index/2-Paciente/Cerebro del agente.md` |
| Agendar turno | `mzjO31ZGj9opz0d4` | Por nodo | Confirma un turno nuevo, con deduplicación de reintentos | `nodos/2-Paciente/Agendar turno/`, `index/2-Paciente/Agendar turno.md` |
| Reagendar turno | `ffX2QZ5G98mx0J4U` | Por nodo | Mueve un turno existente a un nuevo horario | `nodos/2-Paciente/Reagendar turno/`, `index/2-Paciente/Reagendar turno.md` |
| Cancelar turno | `PG4C3sSwatVgIMjx` | Por nodo | Cancela un turno existente | `nodos/2-Paciente/Cancelar turno/`, `index/2-Paciente/Cancelar turno.md` |
| Consultar mis turnos | `SuvpnwCy2yUryDpF` | Simple (`workflow.md`) | Lista los próximos turnos confirmados del paciente, con `dia_semana` (o `sin_turnos` si no hay) | `nodos/2-Paciente/Consultar mis turnos/workflow.md` |
| Guardar nombre completo | `2aHYnB21hGXWIoKQ` | Simple (`workflow.md`) | Actualiza el nombre completo/corto del cliente | `nodos/2-Paciente/Guardar nombre completo/workflow.md` |

## Cómo se llaman entre sí y con otros grupos

| Desde (workflow → nodo) | Llama a (workflow, ID) | Para qué |
|---|---|---|
| Cerebro del agente → `Call 'Agendar turno'` | Agendar turno (`mzjO31ZGj9opz0d4`) | Confirmar un turno nuevo |
| Cerebro del agente → `Call 'Reagendar turno'` | Reagendar turno (`ffX2QZ5G98mx0J4U`) | Mover un turno existente |
| Cerebro del agente → `Call 'Cancelar turno'` | Cancelar turno (`PG4C3sSwatVgIMjx`) | Cancelar un turno existente |
| Cerebro del agente → `Call 'Consultar mis turnos'` | Consultar mis turnos (`SuvpnwCy2yUryDpF`) | Listar los turnos del paciente |
| Cerebro del agente → `Call 'Guardar nombre completo'` | Guardar nombre completo (`2aHYnB21hGXWIoKQ`) | Guardar el nombre del paciente |
| Cerebro del agente → `Call 'Consultar disponibilidad'` | Consultar disponibilidad (`O0HPAy2gzbT3uveh`, grupo `4-Compartidas`) | Ver horarios libres antes de agendar/reagendar |
| Cerebro del agente → `Call 'Derivar a dentista'` | Derivar a dentista (`z976901fyjbuhaBy`, grupo `4-Compartidas`) | Derivar la conversación a un humano |
| Cerebro del agente → `Call 'Asesor dentista'` | Asesor dentista (`ATCmt3cnHKezcwZw`, grupo `3-Dentista`) | Enrutar cuando quien escribe es un dentista |
| Cerebro del agente → `Call 'Renegociación de turno'` | Renegociación de turno (`qaIjHARdOqVI2nIt`, grupo `5-Renegociación`) | Continuar una renegociación de turno activa |
| Agendar turno → `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`, grupo `6-Calendar`) | Crear/actualizar el evento del turno nuevo |
| Reagendar turno → `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`, grupo `6-Calendar`) | Actualizar el evento con el nuevo horario |
| Cancelar turno → `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`, grupo `6-Calendar`) | Borrar el evento del turno cancelado |

## Historial de cambios

- 2026-09-24: Creado en el L3, con las 6 filas de workflows del grupo
  (Cerebro del agente, documentado en el L2, más las 5 tools documentadas
  en este lote) y la tabla de llamadas entre workflows, juntando lo que ya
  documentaban los índices de cada uno.
