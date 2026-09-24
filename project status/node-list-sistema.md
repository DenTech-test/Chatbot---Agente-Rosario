# Registro de documentación del sistema

> Registro de avance de la operación `today's plan/documentacion-flujos.md` y,
> después, registro permanente: cada workflow con el `updatedAt` de n8n que
> está documentado. Si n8n muestra un `updatedAt` más nuevo, la doc quedó vieja.

## Lotes
| Lote | Contenido | Estado | Fecha | Commit |
|---|---|---|---|---|
| L0 | Preparación: estructura por grupos, plantilla nueva, notas existentes movidas | ✅ | 2026-09-24 | (se completa al commitear) |
| L1 | `1-Entrada`: Recepción anterior | ✅ | 2026-09-24 | `77b5f4b` |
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
| `1-Entrada` | Recepción anterior | `v0AU0ExcDt4flZK9` | 32 | Por nodo | ✅ | 2026-08-17T16:28:05.740Z | 2026-09-24 | 29/29 nodos · 29/29 conexiones | L1 |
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
| 2026-09-24 | Recepción anterior / Verificar debounce | `Archivo/recepción de mensajes/nodes/11-verificar-debounce.md` | La condición leía directo `{{ JSON.parse($json.message.first()).source_id }}`, sin guarda | La condición real es `{{ $json.message ? JSON.parse($json.message.first()).source_id : '' }}` (agrega una guarda ternaria para cuando `message` no existe) |
| 2026-09-24 | Recepción anterior / Unir mensajes | `Archivo/recepción de mensajes/nodes/21-unir-mensajes.md` | La nota decía que el ID ya se había corregido el 2026-07-24 al valor real de "Recepción anterior" (`f116a949-57aa-4131-a342-29b82ed37153`) | El ID real del nodo en n8n es `633a6a78-9b7b-46ad-85ab-d59a2884f9ab`. Comportamiento (código) sin cambios, solo el ID estaba mal |
| 2026-09-24 | Recepción anterior / Descarga Audio | `Archivo/recepción de mensajes/nodes/17-descarga-audio.md` | Credencial "Header Auth account" | Credencial real: "Header Auth  (descargar audio)" (id `D2cQn1QsIcdtU2RM`) |
| 2026-09-24 | Recepción anterior / OpenAI | `Archivo/recepción de mensajes/nodes/18-openai.md` | Credencial "n8n free OpenAI API credits" | Credencial real: "OpenAi account" (id `zo6bVOy7danTBQuk`) |

## A confirmar con Dueño
| Fecha | Workflow / nodo | Qué falta saber |
|---|---|---|

## Historial de cambios
- 2026-09-24: L0 — estructura por grupos creada, notas existentes movidas sin cambios (77 notas: 41 de Asesor dentista + 1 de Cerebro del agente + 27 de Renegociación de turno + 8 de Limpieza de historial).
- 2026-09-24: L1 — `Recepción anterior` documentada completa: 29 notas de nodo (más 3 Sticky Notes resumidas en el index) en `nodos/1-Entrada/Recepción anterior/`, índice nuevo en `index/1-Entrada/Recepción anterior.md` e `index/1-Entrada/_grupo.md`. Verificado nodo por nodo contra `n8n_get_workflow` (updatedAt 2026-08-17T16:28:05.740Z, sin cambios durante la sesión). Chequeo mecánico: 29/29 IDs de nodo únicos, 29/29 conexiones documentadas, 29/29 archivos citados en el index existen. 4 discrepancias encontradas contra las notas archivadas viejas (ver tabla arriba); 0 datos a confirmar con Dueño.
