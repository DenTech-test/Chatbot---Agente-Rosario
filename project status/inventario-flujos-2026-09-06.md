# Inventario de workflows activos y estado de documentación — 2026-09-06

> Relevamiento hecho por Claude (MCP n8n en solo lectura) a pedido de Dueño:
> "registrar todos los flujos pendientes por registrar". Esto es el **mapa de
> qué falta**, no la documentación en sí — escribir las notas de nodo de cada
> flujo es una pasada aparte, con la plantilla `guías de escritura/1. nodes/
> readme-nodes-2.md`, y conviene acordar el alcance antes (¿todos los ~10 sin
> documentar de una, o los críticos primero?).

Instancia: `<N8N_HOST>` (única / PROD). 24 workflows
activos; los inactivos (experimentos viejos, "Chatbot v0", "[DEV] …", etc.)
no se listan.

## Leyenda de estado

- ✅ **Documentado**: tiene notas de nodo por cada nodo relevante + está en un
  `node-list-<flujo>.md`.
- 🟡 **Parcial**: algunos nodos documentados (normalmente los `Call` desde el
  orquestador, o los tocados por una tarea puntual), pero no el flujo entero.
- ❌ **Sin documentar**: no tiene notas de nodo propias ni aparece en ningún
  `node-list`.

---

## Orquestadores y entrada

| Workflow | ID | Nodos | Rol | Doc |
|---|---|---|---|---|
| **Recepción anterior** | `v0AU0ExcDt4flZK9` | 32 | Punto de entrada real activo (webhook WhatsApp → buffer/debounce → deriva a Cerebro). Nota: "Recepción de mensajes" `kkESFCiI0YLgirxD` está **inactivo** — este es el vivo. | ❌ **Nada.** Gap más grande del proyecto. |
| **Cerebro del agente** | `5ap95dap1xBGUVTw` | 40 | Orquestador paciente. Enruta dentista→Asesor, detecta renegociación activa, corre el `AI Agent` + cadena `Verificar grounding` (desconectada), divide y manda respuestas. | 🟡 index ✅, node-list ✅, pero **1/40 nodos** con nota (`Filtrar cierre`). Deuda reconocida en el propio node-list. |
| **Asesor dentista** | `ATCmt3cnHKezcwZw` | 12 | Orquestador dentista (agenda propia, bloqueos, cancelar/reagendar turnos de pacientes). | ✅ nodos 01-09, index, node-list. |

## Herramientas del Cerebro (paciente)

| Workflow | ID | Nodos | Rol | Doc |
|---|---|---|---|---|
| Agendar turno | `mzjO31ZGj9opz0d4` | 17 | Insert en `turnos` + evento Calendar. Revalida slot. | ❌ |
| Reagendar turno | `ffX2QZ5G98mx0J4U` | 18 | Mueve un turno + actualiza Calendar + auto-cierra renegociación. | 🟡 solo `Cerrar renegociación si corresponde` (nota 26 en `nodos-Renegociación de turno/`). |
| Cancelar turno | `PG4C3sSwatVgIMjx` | 9 | Pasa `turnos.estado` a `cancelado` + borra evento Calendar + avisa Telegram si falla. También lo llamará el plan `renegociacion-vencida`. | ❌ |
| Consultar disponibilidad | `O0HPAy2gzbT3uveh` | 5 | Slots libres por dentista/tratamiento/fecha. Tool **compartida** Cerebro + Asesor + Renegociación. | 🟡 notas 40-41 en `nodos-Asesor dentista/` (`Turnos ocupados del día`, `Calcular slots libres`). |
| Consultar mis turnos | `SuvpnwCy2yUryDpF` | 2 | Turnos vigentes por `cliente_id`. | ❌ |
| Guardar nombre completo | `2aHYnB21hGXWIoKQ` | 2 | Guarda `nombre_completo` + `nombre` corto. | ❌ |
| Derivar a dentista | `z976901fyjbuhaBy` | 4 | Etiqueta `necesita-dentista` en Chatwoot. Tool compartida. | 🟡 notas 32-35, 39 en `nodos-Asesor dentista/`. |

## Herramientas del Asesor (dentista)

| Workflow | ID | Nodos | Rol | Doc |
|---|---|---|---|---|
| Consultar agenda propia | `OiYh8KSPIoyxcnIX` | 3 | Turnos del dentista + `dia_semana` calculado. | 🟡 solo el `Call` (nota 05 en `nodos-Asesor dentista/`); nodos internos ❌. |
| Consultar bloqueos propios | `939oGHOgnuYil45K` | 2 | Bloqueos activos del dentista. | ❌ |
| Buscar paciente por nombre | `Tg36zktXWXiLjkjT` | 2 | Búsqueda parcial de pacientes. | ❌ |
| Cancelar turno (dentista) | `dOYqA4iAM1OVenKT` | 9 | Variante dentista de Cancelar turno. | ✅ notas 15-20 en `nodos-Asesor dentista/`. |
| Reagendar turno (dentista) | `lY33QUWMDnhzyZMX` | 17 | Variante dentista de Reagendar. **0 ejecuciones retenidas.** | ✅ notas 21-31 en `nodos-Asesor dentista/`. |
| Bloquear horario | `pysarHA4RAN2DVit` | 9 | Inserta bloqueo + evento Calendar + dispara la cascada de renegociación. | 🟡 notas 10-14 en `nodos-Asesor dentista/` + nota 01 en `nodos-Renegociación`. **Falta** el `Set` "Bloqueo ya existente" agregado el 05/09. |

## Cascada de renegociación

| Workflow | ID | Nodos | Rol | Doc |
|---|---|---|---|---|
| Detectar turnos afectados | `QQNHlE4sFH5Lt74l` | 7 | Busca turnos que pisa un bloqueo → crea filas `renegociaciones_activas` → llama a Renegociación por cada uno. | ✅ notas 01-08 en `nodos-Renegociación de turno/`. |
| Renegociación de turno | `qaIjHARdOqVI2nIt` | 15 | `AI Agent` que negocia por WhatsApp la nueva fecha con el paciente. | ✅ notas 09-22 en `nodos-Renegociación de turno/`. |

## Calendar

| Workflow | ID | Nodos | Rol | Doc |
|---|---|---|---|---|
| Sincronizar turno con Calendar | `EiYAShjmkhLNSSpj` | 17 | Crea/mueve/borra el evento de Google Calendar de un turno. Lo llaman Cancelar turno y otros. | ❌ La carpeta `nodos/nodos-Calendario/` **existe pero está vacía**; no hay index. |

## Programados / infraestructura

| Workflow | ID | Nodos | Rol | Doc |
|---|---|---|---|---|
| Limpieza - Resumir y purgar `mensajes_historial` | `JdPyPr0gZHzYdD3z` | 8 | Cron: resume conversaciones viejas y purga los mensajes crudos. | ✅ `nodos-Limpieza de historial/`, index, node-list. |
| Limpieza - Purgar memoria `n8n_chat_histories` | `JEBhk4uylKdWfKNZ` | 6 | Cron: purga la memoria del `Postgres Chat Memory`. | ❌ |
| Notificación de error | `GauPCQRT2vpzfG9C` | 2 | `errorWorkflow` del Cerebro (avisa por Telegram). | ❌ |

---

## Resumen de la deuda

- **Sin documentar (10)**: Recepción anterior, Agendar turno, Cancelar turno,
  Consultar mis turnos, Guardar nombre completo, Consultar bloqueos propios,
  Buscar paciente por nombre, Sincronizar turno con Calendar, Limpieza -
  Purgar memoria, Notificación de error.
- **Parciales (6)**: Cerebro del agente (1/40), Reagendar turno, Consultar
  disponibilidad, Derivar a dentista, Consultar agenda propia, Bloquear
  horario (falta 1 nodo nuevo).
- **Completos (6)**: Asesor dentista, Detectar turnos afectados, Renegociación
  de turno, Limpieza - Resumir, Cancelar turno (dentista), Reagendar turno
  (dentista).

## Sugerencia de orden para saldarla

1. **Recepción anterior** (`v0AU0ExcDt4flZK9`) — es la entrada y no hay nada.
   Sin esto, el mapa del sistema empieza por el medio.
2. **Cerebro del agente** — pasar de 1/40 a completo. Es el corazón.
3. **Sincronizar turno con Calendar** — crítico y compartido; además tiene
   carpeta vacía esperándolo.
4. Herramientas del Cerebro sin documentar (Agendar / Cancelar / Consultar mis
   turnos / Guardar nombre completo).
5. Herramientas del Asesor sueltas (Consultar bloqueos propios, Buscar
   paciente por nombre, internals de Consultar agenda propia).
6. Programados sueltos (Limpieza - Purgar memoria, Notificación de error).

**Decisión pendiente para Dueño**: ¿cada workflow tiene su propia carpeta
`nodos/nodos-<workflow>/` + `index/` + `node-list`, o se agrupan por
"iniciativa" como hasta ahora (`nodos-Asesor dentista/` cubre 6 workflows)?
El agrupamiento actual funciona pero hace que buscar "los nodos de Agendar
turno" no tenga un lugar obvio. `AGENTS.md` hoy asume una carpeta por
"flujo activo", sin definir si un flujo = un workflow o un flujo = una
iniciativa con varios workflows.
