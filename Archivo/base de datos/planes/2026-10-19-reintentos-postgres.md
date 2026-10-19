> **Tamaño:** L (87 nodos en 36 workflows, solo settings y una opción) · **Construye:** Codex · **Etapa actual:** ✅ CERRADO (19/10) — publicado el 16/10, R2-R5 ✅, documentado y archivado
> - [x] 1 Planificar (OK Dueño 2026-10-16: "yo confío en tu criterio… mandale nomás", sobre qué reintentar; revisión de Codex incorporada)
> - [x] 2 Construir (Codex, 87/87 en 36 workflows; decisiones fuera del encargo: ninguna; el MCP sumó `meta.aiBuilderAssisted` en 14) · [x] 3 Validar (vuelta 1: script R1a sobre los 36 borradores contra la foto `-1739`: 87 nodos con los 4 ajustes, nada más cambiado, los 23 de "Sin reintento" intactos; `n8n_validate_workflow` Cerebro sin errores, Recepción con el falso positivo de `typeVersion` 3.5 de `Recuperar mensajes`, nodo no tocado) · [x] 4 Probar (R6 ❌ → Ronda 1 → R6 ✅ 15120; R1a ✅; **31 activos publicados**, R1b ✅: 77 nodos con reintento y sin timeout en lo publicado; los 5 apagados, 10 nodos, en borrador. **18/10: R2 ✅, R3 ✅, R4 ✅**, ver `## Resultados de Probar (18/10)`) · [x] 5 Monitorear (R5 final ✅ 19/10: 494 ejecuciones, ningún error de conexión)
> - [x] 6 Corregir (ronda 1: Codex sacó `connectionTimeout` de los 87, decisiones fuera del encargo: ninguna; R1a repetido ✅: 87 con reintento, ninguno con timeout, nada más cambiado, 23 sin reintento intactos) · [x] 7 Cerrar y aprender (19/10)
> **Workflows del encargo:** los 36 de la tabla "Nodos con reintento". Antes
> de construir, Claude los respalda (`respaldar_n8n.py`) y anota en
> `## Foto antes de construir` el `updatedAt` de cada uno: esa es la
> referencia del constructor. Un workflow que no coincida, o activo con el
> borrador distinto del publicado, se saltea, se avisa y se retoma en una
> Ronda con su foto nueva.
> **Orden:** se construye **después** de publicar el plan
> `Archivo/cerebro del agente/planes/2026-10-16-nombre-asistente-tema-46.md` (toca el Cerebro y Renegociación).

# Tema 49 — reintentos ante cortes de conexión n8n → Supabase

## Causa (verificada el 16/10)

Ejecuciones con el corte (últimos 7 días): `Recepción anterior` 14918
(16/10 18:12 UTC, el "sí" perdido de D5, `Contar Mensajes Previos`:
`read ECONNRESET`), `Vencer renegociaciones` 14551 (15/10 04:00, "socket
disconnected before secure TLS connection", **60 s** colgado), 14585 y 14771
(16/10 16:00, ECONNRESET), `Limpieza - Purgar memoria` 14552.

Registros de Supabase (`supavisor_logs` y `postgres_logs`): en la ventana de
cada falla (18:12:10-18:12:50 y 15:59:50-16:00:22 del 16/10) **no llegó
ningún pedido al pooler**, y segundos después las conexiones nuevas se
autenticaron normal (16:00:30). La base y las consultas están bien: son
microcortes de red de pocos segundos entre el VPS de n8n y el pooler. No se
pueden arreglar desde n8n; sí se puede reintentar.

Hoy **ningún** nodo Postgres (121) tiene `retryOnFail`: el primer corte tira
la ejecución entera. En un cron lo cubre la corrida siguiente; en un mensaje
de paciente, el mensaje se pierde sin aviso.

## Decisiones

1. **Reintento en los nodos Postgres**: `retryOnFail: true`, `maxTries: 3`,
   `waitBetweenTries: 3000`. Tres intentos separados por 3 s cubren cortes
   de hasta ~6-10 s, que es lo que se vio.
2. **`options.connectionTimeout: 10`** (segundos) en esos mismos nodos. El
   valor por defecto es 30, y la 14551 quedó 60 s colgada en el
   apretón de manos TLS. Una conexión sana tarda menos de 1 s (la más lenta
   vista, `Buscar rol` en la 14918, 4,5 s). Estimación, no tope: ~36 s de
   conexión y esperas con 3 intentos. `connectionTimeout` limita solo la
   conexión, no la consulta, y n8n reutiliza el pool de conexiones sin
   mirar ese valor: su efecto se verifica en Probar (R6), no se da por
   hecho.
3. **Qué se reintenta** (decidido por Claude, con el OK general de Dueño del
   16/10): lecturas; guardar mensajes en `mensajes_historial` (un duplicado
   no hace daño); y los `UPDATE`/`DELETE` que dejan un valor fijo (marcar
   estado, guardar `google_event_id`, cerrar renegociación, revertir
   horario, purgar). **No** se reintentan: los `INSERT` que crean registros
   de negocio (turnos, bloqueos, renegociaciones, clientes, resúmenes,
   reservas de recordatorio), lo que suma o resta stock o crea listas, y
   los crons de stock que marcan y avisan (la corrida siguiente los cubre).
   **Tampoco** los `UPDATE` con guarda de estado cuyo `RETURNING` decide la
   rama siguiente (`Marcar renegociación vencida`, `Volver a pendiente`,
   `Cerrar renegociación (cancelada)`): si la base guardó y se perdió la
   respuesta, el reintento devuelve 0 filas y el flujo toma la rama
   equivocada (ej. no cancela el turno, y como la renegociación ya quedó
   `vencida` la corrida siguiente no la recoge; revisión de Codex, hallazgo
   1). Riesgo aceptado en lo que sí se reintenta: un mensaje o aviso
   duplicado en `mensajes_historial` y, en `Avisar al paciente` (`Guardar
   aviso en historial y memoria`), también en la memoria del chat: el bot ve
   el mismo aviso dos veces, sin efecto en lo que hace. Lo visto es que los
   cortes pasan antes de llegar a la base.
4. **No se tocan** los `Postgres Chat Memory` (sub-nodos: n8n no aplica el
   reintento a los sub-nodos de un agente). Si se repite un corte ahí, se
   abre tema aparte.
5. **Workflows apagados** (crons que se prenden en la salida o en el paso
   46 de stock): se edita el borrador, **no se publican** (publicarlos los
   prende).
6. Si el borrador de un workflow no es igual al publicado al momento de
   construir (`versionId` ≠ `activeVersionId`) y el workflow está activo,
   el constructor **no lo toca** y lo avisa: publicar arrastraría cambios
   ajenos.
7. **Riesgos que ya existían y quedan igual** (revisión de Codex, hallazgos
   2 y 10): `Marcar resultado` (Recordatorios) y `Guardar aviso en historial
   y memoria` (Avisar al paciente) tienen `alwaysOutputData` +
   `continueErrorOutput` (patrón 34: doble salida si fallan los 3
   intentos); `Insertar mensaje assistant` de Renegociación corre en
   paralelo a la respuesta sin `onError` (patrón 4). El reintento baja la
   frecuencia; el arreglo de fondo va aparte.
8. **Fuera de alcance a propósito:** `Limpieza de turnos sin calendario`,
   `Limpieza manual - n8n_chat_histories` (borra e inserta de prueba),
   `Agente rosario`, `Clinica` y `Prueba postgres` (viejos o manuales, ya
   fuera de alcance en `node-list-sistema.md`).
9. Fuera de este plan (anotado en hallazgos): mirar la red del VPS con
   Dueño (Hostinger/Easypanel), y que `Recepción anterior` avise al paciente
   ("se me cortó, ¿me repetís?") si falla igual después de los reintentos.

## Foto antes de construir

Respaldos `respaldos-n8n/<id>-2026-10-16-1739.json`.

| Workflow | Id | updatedAt | Estado | Borrador = publicado |
|---|---|---|---|---|
| Agendar turno | `mzjO31ZGj9opz0d4` | 2026-10-08T02:03:05.821Z | activo | sí |
| Agendar turno (dentista) | `2LPXRyLlHfLdU4lH` | 2026-10-08T02:03:06.401Z | activo | sí |
| Ajustar stock | `EDgQdsBlFBtw5kWW` | 2026-10-06T22:18:24.161Z | activo | sí |
| Asesor dentista | `ATCmt3cnHKezcwZw` | 2026-10-16T20:23:45.973Z | activo | sí |
| Avisar a dentistas del consultorio | `otYrSWpO3WHdnBSQ` | 2026-10-13T16:39:34.986Z | activo | sí |
| Avisar al paciente | `JZEfWBgoX5MWKhxJ` | 2026-10-16T02:08:35.769Z | activo | sí |
| Avisar derivación a dentista | `pU7IB0AHZpsh0brO` | 2026-10-11T22:29:04.325Z | activo | sí |
| Barrido de turnos sin confirmar | `E4G8z2LvH7jl2XnI` | 2026-10-02T20:59:44.271Z | apagado | no (apagado, no se publica) |
| Bloquear horario | `pysarHA4RAN2DVit` | 2026-10-06T22:18:21.984Z | activo | sí |
| Buscar paciente por nombre | `Tg36zktXWXiLjkjT` | 2026-10-02T21:00:03.333Z | activo | sí |
| Cancelar turno | `PG4C3sSwatVgIMjx` | 2026-10-08T01:50:56.663Z | activo | sí |
| Cancelar turno (dentista) | `dOYqA4iAM1OVenKT` | 2026-10-11T22:30:41.586Z | activo | sí |
| Cerebro del agente | `5ap95dap1xBGUVTw` | 2026-10-16T20:23:45.429Z | activo | sí |
| Consultar agenda propia | `OiYh8KSPIoyxcnIX` | 2026-10-02T21:00:03.333Z | activo | sí |
| Consultar bloqueos propios | `939oGHOgnuYil45K` | 2026-10-02T20:59:46.986Z | activo | sí |
| Consultar disponibilidad | `O0HPAy2gzbT3uveh` | 2026-10-02T21:00:03.333Z | activo | sí |
| Consultar listas de compra | `27GBsHNEeRAzJe98` | 2026-10-13T15:55:25.658Z | activo | sí |
| Consultar mis turnos | `SuvpnwCy2yUryDpF` | 2026-10-16T16:27:19.878Z | activo | sí |
| Consultar stock | `BcSkTYcF7NFZAuyK` | 2026-10-02T20:59:44.271Z | activo | sí |
| Consultar turnos afectados por bloqueo | `PNAjDFEmBDfemoZP` | 2026-10-02T20:59:46.986Z | activo | sí |
| Consultar turnos pendientes de cierre | `JJPA73cGR1wTesUs` | 2026-10-02T20:59:44.271Z | activo | sí |
| Detectar turnos afectados | `QQNHlE4sFH5Lt74l` | 2026-10-11T22:30:37.377Z | activo | sí |
| Enviar cierre de día | `1nqFcnLYryrgBMPw` | 2026-10-02T20:59:44.271Z | apagado | no (apagado, no se publica) |
| Enviar recordatorios de turnos | `I8WHgH3sbXWp5EE8` | 2026-10-16T02:09:43.952Z | apagado | no (apagado, no se publica) |
| Enviar recuento | `edqoK2zhxq12Gl84` | 2026-10-02T20:59:44.271Z | apagado | no (apagado, no se publica) |
| Guardar nombre completo | `2aHYnB21hGXWIoKQ` | 2026-10-02T21:00:03.333Z | activo | sí |
| Limpieza - Purgar memoria n8n_chat_histories | `JEBhk4uylKdWfKNZ` | 2026-10-02T20:59:55.851Z | activo | sí |
| Limpieza - Resumir y purgar mensajes_historial | `JdPyPr0gZHzYdD3z` | 2026-10-02T20:59:55.851Z | activo | sí |
| Preguntar por turno terminado | `anwvewnEPNwMX41E` | 2026-10-02T20:59:44.271Z | apagado | no (apagado, no se publica) |
| Reagendar turno | `ffX2QZ5G98mx0J4U` | 2026-10-08T01:51:08.864Z | activo | sí |
| Reagendar turno (dentista) | `lY33QUWMDnhzyZMX` | 2026-10-11T22:30:40.784Z | activo | sí |
| Recepción anterior | `v0AU0ExcDt4flZK9` | 2026-10-05T04:34:22.488Z | activo | sí |
| Renegociación de turno | `qaIjHARdOqVI2nIt` | 2026-10-16T20:23:45.705Z | activo | sí |
| Sincronizar pantalla de stock | `Cycu3ROINJr965W0` | 2026-10-13T15:57:13.311Z | activo | sí |
| Sincronizar turno con Calendar | `EiYAShjmkhLNSSpj` | 2026-10-06T22:18:22.282Z | activo | sí |
| Vencer renegociaciones | `Lrwhqj6rgUkI7zDc` | 2026-10-11T22:30:38.564Z | activo | sí |

## Encargo para el constructor

Por cada nodo de la tabla "Nodos con reintento", en el **borrador** de su
workflow, dos operaciones en el mismo `update_workflow` del workflow:

1. `setNodeSettings` → `{"retryOnFail": true, "maxTries": 3, "waitBetweenTries": 3000}`.
2. `setNodeParameter` → path `/options/connectionTimeout`, value `10`. Si el
   nodo no tiene `options`, crear el objeto con solo esa clave; no tocar las
   otras opciones que ya tenga (por ejemplo `queryReplacement`).

No tocar ningún otro parámetro, setting, nodo ni conexión. No tocar los nodos
de la tabla "Sin reintento" ni los `Postgres Chat Memory`. Un
`update_workflow` por workflow, con `versionName` "Tema 49: reintento en
nodos Postgres". No publicar.

**Terminó cuando:** el constructor relee cada borrador y confirma que los 87
nodos tienen los tres settings y la opción, y que no cambió nada más. La
validación de n8n por id la hace Claude en Validar con
`n8n_validate_workflow` (`n8n-mcp`), contra la del respaldo:
`validate_workflow` de `n8n-nativo` solo recibe código SDK.

### Nodos con reintento (87)

| Workflow | Id | Nodo | typeVersion | Estado |
|---|---|---|---|---|
| Agendar turno | `mzjO31ZGj9opz0d4` | Revalidar slot libre | 2.6 | activo |
| Agendar turno | `mzjO31ZGj9opz0d4` | Duración del tratamiento | 2.6 | activo |
| Agendar turno | `mzjO31ZGj9opz0d4` | Marcar turno con error de sync | 2.6 | activo |
| Agendar turno | `mzjO31ZGj9opz0d4` | Buscar turno error existente | 2.6 | activo |
| Agendar turno | `mzjO31ZGj9opz0d4` | Reactiva turno existente | 2.6 | activo |
| Agendar turno (dentista) | `2LPXRyLlHfLdU4lH` | Revalidar slot libre | 2.6 | activo |
| Agendar turno (dentista) | `2LPXRyLlHfLdU4lH` | Duración del tratamiento | 2.6 | activo |
| Agendar turno (dentista) | `2LPXRyLlHfLdU4lH` | Marcar turno con error de sync | 2.6 | activo |
| Agendar turno (dentista) | `2LPXRyLlHfLdU4lH` | Buscar turno error existente | 2.6 | activo |
| Agendar turno (dentista) | `2LPXRyLlHfLdU4lH` | Reactiva turno existente | 2.6 | activo |
| Agendar turno (dentista) | `2LPXRyLlHfLdU4lH` | Traer datos de contacto | 2.7 | activo |
| Agendar turno (dentista) | `2LPXRyLlHfLdU4lH` | Guardar aviso en historial (agendar dentista) | 2.7 | activo |
| Ajustar stock | `EDgQdsBlFBtw5kWW` | Buscar insumo | 2.7 | activo |
| Asesor dentista | `ATCmt3cnHKezcwZw` | Traer agenda del dentista | 2.7 | activo |
| Asesor dentista | `ATCmt3cnHKezcwZw` | Último mensaje del bot | 2.7 | activo |
| Avisar a dentistas del consultorio | `otYrSWpO3WHdnBSQ` | Dentistas del consultorio | 2.7 | activo |
| Avisar a dentistas del consultorio | `otYrSWpO3WHdnBSQ` | Guardar en el historial | 2.7 | activo |
| Avisar al paciente | `JZEfWBgoX5MWKhxJ` | Guardar aviso en historial y memoria | 2.7 | activo |
| Avisar derivación a dentista | `pU7IB0AHZpsh0brO` | Buscar dentistas a avisar | 2.7 | activo |
| Avisar derivación a dentista | `pU7IB0AHZpsh0brO` | Guardar aviso en el historial | 2.7 | activo |
| Barrido de turnos sin confirmar | `E4G8z2LvH7jl2XnI` | Dentistas a revisar | 2.7 | apagado |
| Bloquear horario | `pysarHA4RAN2DVit` | Buscar calendario del dentista | 2.6 | activo |
| Bloquear horario | `pysarHA4RAN2DVit` | Guardar google_event_id en bloqueo | 2.6 | activo |
| Bloquear horario | `pysarHA4RAN2DVit` | Chequear bloqueo existente | 2.6 | activo |
| Buscar paciente por nombre | `Tg36zktXWXiLjkjT` | Execute a SQL query | 2.6 | activo |
| Cancelar turno | `PG4C3sSwatVgIMjx` | Traer turno | 2.6 | activo |
| Cancelar turno | `PG4C3sSwatVgIMjx` | Update rows in a table | 2.6 | activo |
| Cancelar turno (dentista) | `dOYqA4iAM1OVenKT` | Traer turno | 2.6 | activo |
| Cancelar turno (dentista) | `dOYqA4iAM1OVenKT` | Update rows in a table | 2.6 | activo |
| Cancelar turno (dentista) | `dOYqA4iAM1OVenKT` | Guardar aviso en historial (cancelar dentista) | 2.7 | activo |
| Cancelar turno (dentista) | `dOYqA4iAM1OVenKT` | Cerrar renegociación (cancelar dentista) | 2.6 | activo |
| Cerebro del agente | `5ap95dap1xBGUVTw` | Buscar cliente por telefono | 2.6 | activo |
| Cerebro del agente | `5ap95dap1xBGUVTw` | Traer historial de conversacion | 2.6 | activo |
| Cerebro del agente | `5ap95dap1xBGUVTw` | Guardar mensaje del usuario | 2.6 | activo |
| Cerebro del agente | `5ap95dap1xBGUVTw` | Execute a SQL query | 2.6 | activo |
| Cerebro del agente | `5ap95dap1xBGUVTw` | Buscar renegociación activa | 2.6 | activo |
| Consultar agenda propia | `OiYh8KSPIoyxcnIX` | Turnos agendados del dentista | 2.6 | activo |
| Consultar bloqueos propios | `939oGHOgnuYil45K` | Bloqueos activos del dentista | 2.6 | activo |
| Consultar disponibilidad | `O0HPAy2gzbT3uveh` | Turnos ocupados del día | 2.6 | activo |
| Consultar disponibilidad | `O0HPAy2gzbT3uveh` | Duración del tratamiento | 2.6 | activo |
| Consultar listas de compra | `27GBsHNEeRAzJe98` | Consultar listas | 2.7 | activo |
| Consultar mis turnos | `SuvpnwCy2yUryDpF` | Turnos agendados del paciente | 2.6 | activo |
| Consultar stock | `BcSkTYcF7NFZAuyK` | Consultar stock del consultorio | 2.7 | activo |
| Consultar turnos afectados por bloqueo | `PNAjDFEmBDfemoZP` | Turnos afectados en el rango | 2.7 | activo |
| Consultar turnos pendientes de cierre | `JJPA73cGR1wTesUs` | Turnos pendientes de cierre | 2.7 | activo |
| Detectar turnos afectados | `QQNHlE4sFH5Lt74l` | Turnos afectados | 2.6 | activo |
| Detectar turnos afectados | `QQNHlE4sFH5Lt74l` | Guardar conversation_id en renegociación | 2.7 | activo |
| Enviar cierre de día | `1nqFcnLYryrgBMPw` | Dentistas a revisar | 2.7 | apagado |
| Enviar cierre de día | `1nqFcnLYryrgBMPw` | Guardar cierre en el historial | 2.7 | apagado |
| Enviar recordatorios de turnos | `I8WHgH3sbXWp5EE8` | Avisos que tocan | 2.7 | apagado |
| Enviar recordatorios de turnos | `I8WHgH3sbXWp5EE8` | Marcar resultado | 2.7 | apagado |
| Enviar recuento | `edqoK2zhxq12Gl84` | Dentistas a revisar | 2.7 | apagado |
| Enviar recuento | `edqoK2zhxq12Gl84` | Insumos a recortar | 2.7 | apagado |
| Enviar recuento | `edqoK2zhxq12Gl84` | Guardar recuento en el historial | 2.7 | apagado |
| Guardar nombre completo | `2aHYnB21hGXWIoKQ` | Execute a SQL query | 2.6 | activo |
| Limpieza - Purgar memoria n8n_chat_histories | `JEBhk4uylKdWfKNZ` | Sesiones a purgar | 2.6 | activo |
| Limpieza - Purgar memoria n8n_chat_histories | `JEBhk4uylKdWfKNZ` | Traer mensajes de la sesión | 2.6 | activo |
| Limpieza - Purgar memoria n8n_chat_histories | `JEBhk4uylKdWfKNZ` | Purgar mensajes viejos | 2.6 | activo |
| Limpieza - Resumir y purgar mensajes_historial | `JdPyPr0gZHzYdD3z` | Conversaciones a archivar | 2.6 | activo |
| Limpieza - Resumir y purgar mensajes_historial | `JdPyPr0gZHzYdD3z` | Traer mensajes de la conversación | 2.6 | activo |
| Limpieza - Resumir y purgar mensajes_historial | `JdPyPr0gZHzYdD3z` | Purgar mensajes crudos | 2.6 | activo |
| Preguntar por turno terminado | `anwvewnEPNwMX41E` | Dentistas a revisar | 2.7 | apagado |
| Preguntar por turno terminado | `anwvewnEPNwMX41E` | Guardar pregunta en el historial | 2.7 | apagado |
| Reagendar turno | `ffX2QZ5G98mx0J4U` | Traer turno | 2.6 | activo |
| Reagendar turno | `ffX2QZ5G98mx0J4U` | Revalidar slot libre | 2.6 | activo |
| Reagendar turno | `ffX2QZ5G98mx0J4U` | Duración del tratamiento | 2.6 | activo |
| Reagendar turno | `ffX2QZ5G98mx0J4U` | Actualizar turno | 2.6 | activo |
| Reagendar turno | `ffX2QZ5G98mx0J4U` | Cerrar renegociación si corresponde | 2.6 | activo |
| Reagendar turno | `ffX2QZ5G98mx0J4U` | Revertir turno a horario anterior | 2.6 | activo |
| Reagendar turno (dentista) | `lY33QUWMDnhzyZMX` | Traer turno | 2.6 | activo |
| Reagendar turno (dentista) | `lY33QUWMDnhzyZMX` | Revalidar slot libre | 2.6 | activo |
| Reagendar turno (dentista) | `lY33QUWMDnhzyZMX` | Duración del tratamiento | 2.6 | activo |
| Reagendar turno (dentista) | `lY33QUWMDnhzyZMX` | Actualizar turno | 2.6 | activo |
| Reagendar turno (dentista) | `lY33QUWMDnhzyZMX` | Revertir turno a horario anterior | 2.6 | activo |
| Reagendar turno (dentista) | `lY33QUWMDnhzyZMX` | Guardar aviso en historial (reagendar dentista) | 2.7 | activo |
| Reagendar turno (dentista) | `lY33QUWMDnhzyZMX` | Cerrar renegociación si corresponde | 2.6 | activo |
| Recepción anterior | `v0AU0ExcDt4flZK9` | Contar Mensajes Previos | 2.6 | activo |
| Recepción anterior | `v0AU0ExcDt4flZK9` | Buscar rol | 2.6 | activo |
| Renegociación de turno | `qaIjHARdOqVI2nIt` | Insertar mensaje assistant | 2.6 | activo |
| Sincronizar pantalla de stock | `Cycu3ROINJr965W0` | Consultar stock de planilla | 2.7 | activo |
| Sincronizar pantalla de stock | `Cycu3ROINJr965W0` | Consultar movimientos del mes | 2.7 | activo |
| Sincronizar turno con Calendar | `EiYAShjmkhLNSSpj` | Traer turno completo | 2.6 | activo |
| Sincronizar turno con Calendar | `EiYAShjmkhLNSSpj` | Buscar nombre del paciente | 2.6 | activo |
| Sincronizar turno con Calendar | `EiYAShjmkhLNSSpj` | Buscar tratamiento | 2.6 | activo |
| Sincronizar turno con Calendar | `EiYAShjmkhLNSSpj` | Guardar google_event_id | 2.6 | activo |
| Vencer renegociaciones | `Lrwhqj6rgUkI7zDc` | Renegociaciones a vencer | 2.7 | activo |
| Vencer renegociaciones | `Lrwhqj6rgUkI7zDc` | Guardar aviso en el historial | 2.7 | activo |

### Sin reintento (23, no se tocan)

| Workflow | Nodo |
|---|---|
| Vencer renegociaciones | Marcar renegociación vencida |
| Vencer renegociaciones | Volver a pendiente |
| Cancelar turno (renegociación) | Cerrar renegociación (cancelada) |
| Agendar turno | Insertar turno |
| Agendar turno (dentista) | Insertar turno |
| Agregar insumo | Agregar insumo a la base |
| Ajustar stock | Insertar movimiento de ajuste |
| Ajustar stock | Actualizar stock_actual |
| Avisar críticos | Rearmar avisos |
| Avisar críticos | Marcar críticos nuevos |
| Avisar críticos | Desmarcar no enviados |
| Bloquear horario | Insertar bloqueo |
| Cerebro del agente | Crear cliente nuevo |
| Detectar turnos afectados | Insertar renegociaciones |
| Enviar recordatorios de turnos | Reservar aviso |
| Generar lista de compra | Consultorios que compran mañana |
| Generar lista de compra | Avanzar fechas de compra |
| Generar lista de compra | Listas para recordar |
| Generar lista de compras | Execute a SQL query |
| Limpieza - Resumir y purgar mensajes_historial | Guardar resumen |
| Registrar cierre de día | Registrar cierre |
| Registrar compra | Registrar compra |
| Registrar recuento | Query |

## Casos de prueba

Inicio en UTC anotado al arrancar. Un corte real no se puede provocar; se
prueba que nada cambió de comportamiento y que la configuración quedó.

| # | Cómo | Esperado |
|---|---|---|
| R1a | Antes de publicar: script por API sobre los **borradores** de los 36, más los workflows de "Sin reintento" que no están entre ellos | Los 87 nodos con `retryOnFail`, `maxTries 3`, `waitBetweenTries 3000`, `connectionTimeout 10`; los 23 de "Sin reintento" iguales al respaldo; nada más cambiado |
| R1b | Después de publicar: el mismo script sobre lo **publicado** (los apagados, sobre el borrador) | Igual que R1a |
| R6 | Workflow de prueba `ZZ Prueba reintento` (manual, se borra al final): un nodo Postgres con la misma credencial y settings, consulta que falla siempre (`SELECT 1/0`) | Falla después de 3 intentos (dura ≥ 6 s): n8n aplica el reintento en esta versión. Un corte real no se puede provocar |
| R2 | Bandeja: A3 → A4 → `sí`, A6, A8 (cancela por el bot el turno de A4, como pide `pruebas/casos.md`) | Igual que hoy |
| R3 | Bandeja: B1-B3 (dentista), C1 (Stock), D1 → D5 (el caso que originó el tema) | Igual que hoy |
| R4 | `Vencer renegociaciones` (cron, cada hora) | Las corridas siguientes en verde |
| R5 | Monitoreo de 48 h: errores con `ECONNRESET`/`TLS`/`socket`, **y** ejecuciones verdes con un nodo Postgres de ≥ 3 s (señal de reintento). Los 17 nodos con `onError: continue…` pueden esconder el fallo en una ejecución verde: mirar su salida de error | Ningún mensaje de paciente perdido por un corte |

Limpieza: la de `pruebas/casos.md`.

## Resultados de Probar (18/10)

Corrida por la bandeja desde las 16:10 UTC, `<M>` = miércoles 21/10. Preparación
en 0 filas; limpieza completa (renegociaciones, turnos 240-241 y su historial,
bloqueo 97, dentista 36 sin consultorio; stock igual: guantes 324, anestesia 79).

| Caso | Resultado | Dato |
|---|---|---|
| R2: A3 | ✅ | Ofrece los cuatro dentistas |
| R2: A4 → sí | ✅ | Pidió el "sí" (vale: A15 solo lo permite saltear). Turno 240, dentista 9, `confirmado`, con evento; `turnos_eventos` `creado`/`paciente`; `modificado_por` vacío |
| R2: A6 | ✅ | "Por ahora solo podemos seguir la conversación por acá" |
| R2: A8 → sí | ✅ | Turno 240 `cancelado`, `cambio_estado`/`paciente`; `Cancelar turno` 15231 y `Sincronizar turno con Calendar` 15232 en verde |
| R3: B1 | ✅ | "No tenés turnos confirmados a futuro" |
| R3: B2 → sí | ✅ | Turno 241, dentista 36, con evento; aviso al paciente con fecha legible ("miércoles 21 de octubre a las 11:00") |
| R3: B3 | ✅ | No lo encuentra y no agenda |
| R3: C1 | ✅ | 324 pares, igual a la base |
| R3: D1 → sí | ✅ | Bloqueo 97, renegociación 59 `pendiente` (conv. 192), llegó la apertura |
| R3: D5 → sí | ✅ | Turno 241 al 28/10 11:00, `confirmado`, con evento; renegociación 59 `resuelta` |
| R4 | ✅ | `Vencer renegociaciones`: 42 de 42 corridas en verde desde la publicación |

Las 81 ejecuciones de la corrida (15210 en adelante) dieron todas `success`.
Para la limpieza, el turno 241 se canceló por el bot del dentista (conv. 196).

**R5 parcial (a las ~42 h, script de solo lectura sobre la API de n8n, que
recorre las ejecuciones y sus `runData`):** 179 ejecuciones desde la
publicación (la primera, 2026-10-16T22:00Z), **todas `success`**. Ningún
error con `ECONNRESET`/`TLS`/`socket`/`timeout`, ni en nodos con `onError:
continue`. Cuatro nodos Postgres de ≥ 3 s, todos en crons de madrugada:

| Ejecución | Workflow | Nodo | Duración |
|---|---|---|---|
| 15124 (16/10 22:00Z) | `Vencer renegociaciones` | `Renegociaciones a vencer` | 5,1 s |
| 15125 (16/10 22:00Z) | `Limpieza - Purgar memoria n8n_chat_histories` | `Sesiones a purgar` | 9,4 s |
| 15128 (17/10 01:00Z) | `Vencer renegociaciones` | `Renegociaciones a vencer` | 37,6 s |
| 15129 (17/10 01:00Z) | `Limpieza - Purgar memoria n8n_chat_histories` | `Sesiones a purgar` | 16,7 s |

Lectura: 5 s entra en la conexión lenta conocida (~4 s). Las de 9-38 s son
compatibles con reintentos que terminaron bien (n8n no registra cuántos
intentos hubo). Si fueron reintentos, sin el tema 49 esas corridas habrían
quedado en error; no se puede confirmar desde n8n.
Hubo poco tráfico real (fin de semana), así que la prueba de fuego son los
cortes con pacientes reales.

**R5 final ✅ (19/10, ~63 h, mismo script):** 494 ejecuciones
(16/10 22:00Z → 19/10 13:00Z), 490 `success` y 4 `error`, **ninguna por la
conexión**:

| Ejecución | Workflow | Error | Causa |
|---|---|---|---|
| 15506 / 15507 | `ZZ Probar sub-workflow` → `Cerebro del agente` | `Postgres Chat Memory`: "Key parameter is empty" | Prueba en borrador del plan de horarios (H1, su Ronda 1) |
| 15569 / 15570 | `Recepción anterior` → `Cerebro del agente` | "OpenAI: Rate limit reached" | Sin crédito en OpenAI (18/10) |

Ningún nodo Postgres lento nuevo desde el 17/10 01:00Z: siguen los mismos 4
de la tabla de arriba.

## Próximos pasos

1. ✅ (16/10) Causa verificada y plan escrito.
2. ✅ (16/10) Codex revisó el plan: 12 hallazgos, incorporados (tabla al
   final). OK de Dueño.
3. ✅ Construir (Codex) después del tema 46; Ronda 1 sin `connectionTimeout`.
4. ✅ Validar (script) → R6 → publicar los 31 activos (16/10). ✅ (18/10) R2,
   R3 y R4, y R5 parcial (ver `## Resultados de Probar (18/10)`). **Sigue:**
   la pasada final de R5 después de 2026-10-18T21:05Z, con el mismo script:
   `python scripts/tema49_r5.py scripts 2026-10-16T21:05:00Z` (esperado:
   todas `success`; los Postgres lentos nuevos, anotarlos en la tabla de R5).
   ✅ (19/10) R5 final: ver el bloque "R5 final" de los resultados.
5. ✅ (19/10) Cerrado: tema 49 en hallazgos, patrón 36, documentación de
   Codex (87 notas de nodo + 32 filas de `node-list-sistema.md`; Cerebro,
   Asesor, Renegociación y Consultar disponibilidad sin cambiar el
   `updatedAt`, lo documenta el plan de horarios), diff revisado,
   `check_datos.py` limpio, script borrado y plan archivado. Queda de Dueño:
   archivar `ZZ Prueba reintento` en la UI (el MCP no archiva). Lo pedido
   originalmente: tema 49 ✅ en hallazgos; patrón en
   `auditoria nocturna/patrones.md` ("nodo Postgres sin reintento");
   documentar los settings en `nodos/` (una línea por nodo) y `updatedAt` en
   `node-list-sistema.md`; archivar `ZZ Prueba reintento`
   (`JrclguBIqG5NFYWB`) en n8n; borrar `scripts/tema49_r5.py`; archivar el plan.

## Ronda 1 (16/10) — `connectionTimeout: 10` impide conectar

**Causa (R6, workflow `ZZ Prueba reintento` `JrclguBIqG5NFYWB`, misma
credencial):** con `retryOnFail` + `options.connectionTimeout: 10`, `SELECT
1/0` falló dos veces con "Connection terminated due to connection timeout"
(ejec. 15118, 36 s; 15119, 27 s) y a Supabase no le llegó ningún pedido.
Sacando solo `connectionTimeout` (mismo nodo, mismo reintento), la consulta
conectó y dio "division by zero" (ejec. 15120, 18,9 s = 3 intentos de ~4 s
más 2 esperas de 3 s): **el reintento funciona; el timeout de conexión
rompe la conexión**. Era el riesgo del hallazgo 12 de Codex (n8n reutiliza
pools y el valor no se comporta como dice la documentación). Decisión 2
queda **anulada**: no se usa `connectionTimeout`.

**Encargo (Codex, sobre los borradores):** en los 87 nodos de la tabla,
`setNodeParameter` path `/options` con el objeto `options` **del respaldo**
`respaldos-n8n/<id>-2026-10-16-1739.json` (el de antes de construir: sin
`connectionTimeout`; si allí el nodo no tenía `options`, poner `{}`). No
tocar `retryOnFail`/`maxTries`/`waitBetweenTries`. Un `update_workflow` por
workflow, `versionName` "Tema 49 ronda 1: sin connectionTimeout".
**Terminó cuando:** los 87 tienen el reintento y **ninguno** tiene
`connectionTimeout`; el resto igual al respaldo.
**Pruebas a repetir:** R1a (con la condición nueva) ✅ y R6 ya hecho (15120) ✅.

**Dato aparte (para el tema 49 en hallazgos):** en R6 cada conexión nueva a
Supabase tardó ~4 s (15120: 18,9 s para 3 intentos con 6 s de espera), y en
la 14918 `Buscar rol` tardó 4,5 s. Una conexión sana debería tardar menos
de 1 s: la red del VPS al pooler es lenta además de cortarse. Revisarlo con
Dueño del lado de Hostinger/Easypanel (decisión 9).

`ZZ Prueba reintento` (`JrclguBIqG5NFYWB`) queda sin publicar; se archiva al cerrar.

## Revisión de Codex (16/10, `high`, solo lectura)

| # | Hallazgo | Qué se hizo |
|---|---|---|
| 1 | `UPDATE` con guarda + `RETURNING` que decide la rama: un reintento después del commit toma la rama equivocada | Los 3 pasan a "Sin reintento" (decisión 3) |
| 2 | Patrón 34 en `Marcar resultado` y `Guardar aviso en historial y memoria` | Riesgo previo, anotado (decisión 7) |
| 3 | `validate_workflow` de n8n-nativo no valida por id | Lo valida Claude con `n8n-mcp` (encargo) |
| 4 | R5 no ve fallos dentro de ejecuciones verdes | R5 reescrito |
| 5 | Faltan pruebas del reintento en sí | R6 nuevo (fallo controlado) |
| 6 | Faltan D5, A3 y A8 (limpieza del calendario) | R2 y R3 ampliados |
| 7 | Sin referencia de `updatedAt` | `## Foto antes de construir` + Ronda para los salteados |
| 8 | R1 no cubre los excluidos de otros workflows ni separa borrador de publicado | R1a y R1b |
| 9 | `Avisar al paciente` duplica también la memoria | Aceptado explícitamente (decisión 3) |
| 10 | Patrón 4 en `Insertar mensaje assistant` | Riesgo previo, anotado (decisión 7) |
| 11 | 3 nodos fuera de las dos tablas | Fuera de alcance explícito (decisión 8) |
| 12 | Los ~40 s no son un tope | Decisión 2 reescrita; se verifica en R6 |
