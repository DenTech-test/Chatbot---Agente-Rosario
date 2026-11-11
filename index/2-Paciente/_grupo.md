# Grupo: 2-Paciente

## Qué hace este grupo

Todo lo que atiende al paciente por WhatsApp: el agente conversacional
("Cerebro del agente") y las seis tools que usa para agendar, reagendar,
cancelar y consultar turnos y precios, más guardar el nombre completo del paciente
cuando lo recibe. "Cerebro del agente" es el punto de entrada conversacional.
Cancelar turno también lo invocan Cancelar turno (renegociación) y Vencer
renegociaciones, del grupo 5-Renegociación.

## Workflows

| Workflow | ID | Tipo de doc | Qué hace (1 línea) | Documentación |
|---|---|---|---|---|
| Consultar precios | `8zsPQItpmQqBjxc6` | Simple (`workflow.md`) + notas por nodo | Devuelve importes formateados, precios por dentista y rango, o `sin_precio` | `nodos/2-Paciente/Consultar precios/workflow.md`, notas `01`–`03` en la misma carpeta |
| Cerebro del agente | `5ap95dap1xBGUVTw` | Por nodo | Agente conversacional de WhatsApp para pacientes; enruta a las tools de este grupo y a los demás grupos | `nodos/2-Paciente/Cerebro del agente/`, `index/2-Paciente/Cerebro del agente.md` |
| Agendar turno | `mzjO31ZGj9opz0d4` | Por nodo | Confirma un turno nuevo, con deduplicación de reintentos | `nodos/2-Paciente/Agendar turno/`, `index/2-Paciente/Agendar turno.md` |
| Reagendar turno | `ffX2QZ5G98mx0J4U` | Por nodo | Mueve un turno existente a un nuevo horario | `nodos/2-Paciente/Reagendar turno/`, `index/2-Paciente/Reagendar turno.md` |
| Cancelar turno | `PG4C3sSwatVgIMjx` | Por nodo | Cancela un turno existente | `nodos/2-Paciente/Cancelar turno/`, `index/2-Paciente/Cancelar turno.md` |
| Consultar mis turnos | `SuvpnwCy2yUryDpF` | Simple (`workflow.md`) | Lista los próximos turnos confirmados del paciente, con `dia_semana` (o `sin_turnos` si no hay) | `nodos/2-Paciente/Consultar mis turnos/workflow.md` |
| Guardar nombre completo | `2aHYnB21hGXWIoKQ` | Simple (`workflow.md`) | Actualiza el nombre completo/corto del cliente | `nodos/2-Paciente/Guardar nombre completo/workflow.md` |

## Cómo se llaman entre sí y con otros grupos

Consultar precios: `nodos/2-Paciente/Consultar precios/workflow.md` contiene el mapa completo y las notas 01–03 documentan cada nodo.

| Desde (workflow → nodo) | Llama a (workflow, ID) | Para qué |
|---|---|---|
| Cerebro del agente → `Call 'Agendar turno'` | Agendar turno (`mzjO31ZGj9opz0d4`) | Confirmar un turno nuevo |
| Cerebro del agente → `Call 'Reagendar turno'` | Reagendar turno (`ffX2QZ5G98mx0J4U`) | Mover un turno existente |
| Cerebro del agente → `Call 'Cancelar turno'` | Cancelar turno (`PG4C3sSwatVgIMjx`) | Cancelar un turno existente |
| Cerebro del agente → `Call 'Consultar mis turnos'` | Consultar mis turnos (`SuvpnwCy2yUryDpF`) | Listar los turnos del paciente |
| Cerebro del agente → `Call 'Consultar precios'` | Consultar precios (`8zsPQItpmQqBjxc6`) | Consultar importes, cobertura por dentista y rango |
| Cerebro del agente → `Call 'Guardar nombre completo'` | Guardar nombre completo (`2aHYnB21hGXWIoKQ`) | Guardar el nombre del paciente |
| Cerebro del agente → `Call 'Consultar disponibilidad'` | Consultar disponibilidad (`O0HPAy2gzbT3uveh`, grupo `4-Compartidas`) | Ver horarios libres antes de agendar/reagendar |
| Cerebro del agente → `Call 'Derivar a dentista'` | Derivar a dentista (`z976901fyjbuhaBy`, grupo `4-Compartidas`) | Derivar la conversación a un humano |
| Cerebro del agente → `Call 'Asesor dentista'` | Asesor dentista (`ATCmt3cnHKezcwZw`, grupo `3-Dentista`) | Enrutar cuando quien escribe es un dentista |
| Cerebro del agente → `Call 'Renegociación de turno'` | Renegociación de turno (`qaIjHARdOqVI2nIt`, grupo `5-Renegociación`) | Continuar una renegociación de turno activa |
| Agendar turno → `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`, grupo `6-Calendar`) | Crear/actualizar el evento del turno nuevo |
| Reagendar turno → `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`, grupo `6-Calendar`) | Actualizar el evento con el nuevo horario |
| Cancelar turno → `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`, grupo `6-Calendar`) | Borrar el evento del turno cancelado |
| Cancelar turno → `Call 'Avisar cambio al dentista'` | Avisar cambio al dentista (`30sSU3xC2lEeiRWb`) | Notifica cancelación sin esperar; llamada publicada verificada el 10/11 |
| Agendar turno → `Call 'Avisar cambio al dentista'` | Avisar cambio al dentista (`30sSU3xC2lEeiRWb`) | Execute Workflow sin espera; notifica el agendado del paciente |
| Reagendar turno → `Call 'Avisar cambio al dentista'` | Avisar cambio al dentista (`30sSU3xC2lEeiRWb`) | Execute Workflow sin espera; notifica el reagendado del paciente; verificado el 11/11 |


## Historial de cambios

- 2026-10-18: Consultar precios nuevo, publicado; tool del Cerebro conectada a ambos agentes. Verificado con n8n-nativo.

- 2026-09-24: Creado en el L3, con las 6 filas de workflows del grupo
  (Cerebro del agente, documentado en el L2, más las 5 tools documentadas
  en este lote) y la tabla de llamadas entre workflows, juntando lo que ya
  documentaban los índices de cada uno.

- 2026-10-26: llamada asíncrona del agendado verificada contra su versión publicada.

- 2026-11-10: elegibilidad temporal de Cancelar turno (turnos-antes-de-salida); aclarados llamadores de renegociación y la llamada publicada a Avisar cambio al dentista.
