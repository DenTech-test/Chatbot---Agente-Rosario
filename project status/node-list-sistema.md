# Registro de documentación del sistema

> Registro de avance de la operación `today's plan/documentacion-flujos.md` y,
> después, registro permanente: cada workflow con el `updatedAt` de n8n que
> está documentado. Si n8n muestra un `updatedAt` más nuevo, la doc quedó vieja.

## Lotes
| Lote | Contenido | Estado | Fecha | Commit |
|---|---|---|---|---|
| L0 | Preparación: estructura por grupos, plantilla nueva, notas existentes movidas | ✅ | 2026-09-24 | (se completa al commitear) |
| L1 | `1-Entrada`: Recepción anterior | ⬜ | | |
| L2 | `2-Paciente`: Cerebro del agente | ⬜ | | |
| L3 | `2-Paciente`: las 5 tools del paciente | ⬜ | | |
| L4 | `4-Compartidas` + `6-Calendar` | ⬜ | | |
| L5 | `3-Dentista` (parte A): Asesor, Bloquear horario y 4 tools simples | ⬜ | | |
| L6 | `3-Dentista` (parte B): Agendar, Cancelar y Reagendar (dentista) | ⬜ | | |
| L7 | `5-Renegociación` (los 4) | ⬜ | | |
| L8 | `8-Programados` (los 3) | ⬜ | | |
| L9 | Cierre: mapa del sistema, borrado de estructura vieja, AGENTS.md | ⬜ | | |
| L10 | `7-Stock` (espera pasos 42 y 47 de control-de-stock.md) | ⬜ | | |

## Workflows
| Grupo | Workflow | ID | Nodos | Tipo de doc | Estado | `updatedAt` documentado | Fecha | Chequeo | Lote |
|---|---|---|---|---|---|---|---|---|---|
| `1-Entrada` | Recepción anterior | `v0AU0ExcDt4flZK9` | 32 | | ⬜ | | | | L1 |
| `2-Paciente` | Cerebro del agente | `5ap95dap1xBGUVTw` | 40 | | ⬜ | | | | L2 |
| `2-Paciente` | Agendar turno | `mzjO31ZGj9opz0d4` | 17 | | ⬜ | | | | L3 |
| `2-Paciente` | Reagendar turno | `ffX2QZ5G98mx0J4U` | 18 | | ⬜ | | | | L3 |
| `2-Paciente` | Cancelar turno | `PG4C3sSwatVgIMjx` | 9 | | ⬜ | | | | L3 |
| `2-Paciente` | Consultar mis turnos | `SuvpnwCy2yUryDpF` | 2 | | ⬜ | | | | L3 |
| `2-Paciente` | Guardar nombre completo | `2aHYnB21hGXWIoKQ` | 2 | | ⬜ | | | | L3 |
| `3-Dentista` | Asesor dentista | `ATCmt3cnHKezcwZw` | 18 | | ⬜ | | | | L5 |
| `3-Dentista` | Bloquear horario | `pysarHA4RAN2DVit` | 11 | | ⬜ | | | | L5 |
| `3-Dentista` | Consultar agenda propia | `OiYh8KSPIoyxcnIX` | 3 | | ⬜ | | | | L5 |
| `3-Dentista` | Consultar bloqueos propios | `939oGHOgnuYil45K` | 3 | | ⬜ | | | | L5 |
| `3-Dentista` | Buscar paciente por nombre | `Tg36zktXWXiLjkjT` | 3 | | ⬜ | | | | L5 |
| `3-Dentista` | Consultar turnos afectados por bloqueo | `PNAjDFEmBDfemoZP` | 3 | | ⬜ | | | | L5 |
| `3-Dentista` | Agendar turno (dentista) | `2LPXRyLlHfLdU4lH` | 23 | | ⬜ | | | | L6 |
| `3-Dentista` | Cancelar turno (dentista) | `dOYqA4iAM1OVenKT` | 14 | | ⬜ | | | | L6 |
| `3-Dentista` | Reagendar turno (dentista) | `lY33QUWMDnhzyZMX` | 22 | | ⬜ | | | | L6 |
| `4-Compartidas` | Consultar disponibilidad | `O0HPAy2gzbT3uveh` | 5 | | ⬜ | | | | L4 |
| `4-Compartidas` | Derivar a dentista | `z976901fyjbuhaBy` | 4 | | ⬜ | | | | L4 |
| `6-Calendar` | Sincronizar turno con Calendar | `EiYAShjmkhLNSSpj` | 17 | | ⬜ | | | | L4 |
| `5-Renegociación` | Detectar turnos afectados | `QQNHlE4sFH5Lt74l` | 8 | | ⬜ | | | | L7 |
| `5-Renegociación` | Renegociación de turno | `qaIjHARdOqVI2nIt` | 16 | | ⬜ | | | | L7 |
| `5-Renegociación` | Cancelar turno (renegociación) | `D13joDImr3hO0bnL` | 4 | | ⬜ | | | | L7 |
| `5-Renegociación` | Vencer renegociaciones | `Lrwhqj6rgUkI7zDc` | 10 | | ⬜ | | | | L7 |
| `8-Programados` | Limpieza - Resumir y purgar mensajes_historial | `JdPyPr0gZHzYdD3z` | 8 | | ⬜ | | | | L8 |
| `8-Programados` | Limpieza - Purgar memoria n8n_chat_histories | `JEBhk4uylKdWfKNZ` | 6 | | ⬜ | | | | L8 |
| `8-Programados` | Notificación de error | `GauPCQRT2vpzfG9C` | 2 | | ⬜ | | | | L8 |
| `7-Stock` | *(la lista se arma en el L10, ver ahí)* | | | | ⬜ | | | | L10 |

## Fuera de alcance
- Todo lo inactivo y viejo: `Chatbot v0`, `Chatbot v0.1`, los `[DEV] …`, los
  `Tool: …`, `Agente …`, `Video Tutorial …`, `Clinica`, `Prueba postgres`,
  `Webhook Prueba DenTech`, `AI - Newsletter …` y
  `Recordatorios de Turnos (Polling 24h y 2h)`.
- `Recepción de mensajes` (`kkESFCiI0YLgirxD`): está archivado en n8n; el vivo
  es "Recepción anterior".
- `Limpieza manual - n8n_chat_histories` (`8dHSBzC4XaFsocvg`) y
  `Limpieza de turnos sin calendario` (`o7DqMpzd02H9Fklp`): inactivos.

## Discrepancias (fuente vs n8n)
| Fecha | Workflow / nodo | Fuente | Qué dice la fuente | Qué hay en n8n |
|---|---|---|---|---|

## A confirmar con Dueño
| Fecha | Workflow / nodo | Qué falta saber |
|---|---|---|

## Historial de cambios
- 2026-09-24: L0 — estructura por grupos creada, notas existentes movidas sin cambios (77 notas: 41 de Asesor dentista + 1 de Cerebro del agente + 27 de Renegociación de turno + 8 de Limpieza de historial).
