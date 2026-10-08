# Índice del flujo: Vencer renegociaciones

## Visión global

Barrido de mantenimiento (`Schedule Trigger` cada hora) que cierra las
renegociaciones abandonadas: si una fila `pendiente` de
`renegociaciones_activas` lleva más de 72 h creada, o el turno afectado ya
pasó, la marca `vencida`, cancela el turno (reutilizando "Cancelar turno")
y avisa al paciente por WhatsApp que el turno quedó cancelado y puede
sacar uno nuevo. Sin este barrido, un paciente que nunca contesta la
cascada de renegociación quedaría secuestrando sus propios mensajes en
"Renegociación de turno" para siempre, con un turno `confirmado` en un día
que el dentista no atiende.

## Nodos principales

- `01-schedule-trigger.md` → dispara el barrido cada hora.
- `02-renegociaciones-a-vencer.md` → detecta las renegociaciones vencidas.
- `03-loop-over-items.md` → procesa cada una de a una.
- `04-marcar-renegociacion-vencida.md` → cierra la fila a `vencida`.
- `05-call-cancelar-turno.md` → cancela el turno afectado.
- `06-tiene-conversacion.md` → decide WhatsApp o Telegram.
- `07-preparar-mensaje-de-cierre.md` → arma el texto de cierre (una sola
  vez).
- `08-avisar-al-paciente.md` → envía el WhatsApp de cierre.
- `09-guardar-aviso-en-el-historial.md` → guarda el aviso en
  `mensajes_historial`.
- `10-avisar-gap-por-telegram.md` → caso borde: sin `conversation_id`.

## Conexiones y lógica

### Detección y cierre determinístico

- **`Schedule Trigger` → `Renegociaciones a vencer` → `Loop Over Items`**
  - **Razón**: separar "detectar vencidas" de "procesarlas" — la query
    corre una sola vez por hora, después cada fila se procesa de a una.
  - **Lógica**: `Renegociaciones a vencer` filtra `estado = 'pendiente'` con
    dos condiciones de vencimiento (72 h desde `created_at`, o el turno ya
    pasó). Si no hay filas, el workflow termina ahí.

- **`Loop Over Items` → `Marcar renegociación vencida` → `Call 'Cancelar turno'`**
  - **Razón**: primero se cierra la fila (con guarda de carrera
    `AND estado = 'pendiente'`), recién después se cancela el turno — si
    el paciente resolvió la renegociación justo antes de esta corrida, la
    guarda corta acá y no se cancela nada.
  - **Inputs de Cancelar turno**: `turno_id = {{ Number($('Renegociaciones a vencer').item.json.turno_id) }}`, `cliente_id = {{ Number($('Renegociaciones a vencer').item.json.cliente_id) }}`, `origen = 'sistema'`. La cancelación queda atribuida al cron, en vez de usar el valor por defecto `paciente`.
  - **Lógica**: `Marcar renegociación vencida` con `RETURNING id`; si
    devuelve 0 filas (comportamiento nativo de n8n con 0 ítems, no un bug
    de "sub-workflow sin respuesta" — acá es la guarda funcionando) o si
    `Call 'Cancelar turno'` no devuelve nada, no vuelve ningún ítem a
    `Loop Over Items`: **termina toda la corrida**, no solo esa rama — las
    renegociaciones siguientes de la lista quedan sin procesar hasta la
    hora siguiente (`today's plan/hallazgos-auditoria-final.md`, tema 10).

### Aviso al paciente (o caso borde)

- **`Call 'Cancelar turno'` → `¿Tiene conversación?`**

  | Rama / output | Condición | Nodo destino |
  |---|---|---|
  | true | `conversation_id` presente | `Preparar mensaje de cierre` |
  | false | `conversation_id` ausente | `Avisar gap por telegram` |

  - **Razón**: el `conversation_id` puede faltar (fila vieja, o falló el
    guardado no-bloqueante en "Detectar turnos afectados") — sin esta rama
    de contención, el intento de avisar por WhatsApp fallaría en silencio.
  - **Lógica**: ver nota 06 para el riesgo sin confirmar del "Bug 2"
    (`Number(NULL)` evaluado con `notEmpty`).

- **`Preparar mensaje de cierre` → `Avisar al paciente` → `Guardar aviso en el historial` → (vuelta a `Loop Over Items`)**
  - **Razón**: arma el texto una sola vez para que el mensaje enviado y el
    guardado en `mensajes_historial` sean idénticos.
  - **Lógica**: `Preparar mensaje de cierre` calcula `mensajeCierre`;
    `Avisar al paciente` lo manda por Chatwoot; `Guardar aviso en el
    historial` lo inserta con `rol = 'assistant'`.

- **`Avisar gap por telegram` → (vuelta a `Loop Over Items`)**
  - **Razón**: deja registro para que Dueño contacte al paciente a mano
    cuando no se le pudo avisar por WhatsApp.
  - **Lógica**: un mensaje de Telegram con los datos de la renegociación y
    el turno.

## Estado actual del flujo

- **Implementados**: los 10 nodos, activo en n8n (id `Lrwhqj6rgUkI7zDc`).
  Camino feliz (V1, vencimiento por 72 h) probado el 2026-09-08/09-10, con
  dos bugs encontrados y corregidos durante las pruebas (ver Historial).
- **Manejo de errores del workflow**: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (`Notificación de error`), para avisar las ejecuciones de producción fallidas. Un corte por 0 ítems no es un error y no dispara ese aviso.
- **En desarrollo**: ninguno.
- **Pendientes**:
  - Confirmar el caso `NULL` del "Bug 2" (nota 06) — no está registrado
    como corrido en `retest-renegociacion-pendientes.md`.
  - El resto de la batería de pruebas de `retest-renegociacion-pendientes.md`
    sección 7, bloque 3 (V2 a V9) — parcialmente cubierto según ese mismo
    documento, sin confirmación de cierre completo.
  - Si `Marcar renegociación vencida` o `Call 'Cancelar turno'` devuelven 0
    ítems, termina toda la corrida (no solo esa rama) sin disparar el workflow de errores — `today's plan/hallazgos-auditoria-final.md`, tema 10 (se
    arregla después del tema 1 de `hallazgos-documentacion.md`).

## Historial de cambios

- 2026-09-08 (`today's plan/plan maestro de mejora/renegociacion-vencida.md`,
  Parte A): workflow creado (10 nodos: los 9 del plan original + `Preparar
  mensaje de cierre`, agregado en modo profesor).
- 2026-09-08/09 (`retest-renegociacion-pendientes.md`): Bug 1 (`turno_id`/
  `cliente_id` llegaban string a "Cancelar turno") corregido con
  `Number(...)` en `Call 'Cancelar turno'`. Bug 2 (`¿Tiene conversación?`
  con tipo `boolean` sobre un string) corregido a `Number(...)` +
  `number`/`notEmpty` — parcialmente, el caso `NULL` queda sin confirmar
  (ver nota 06).
- 2026-09-10: retest V1 (vencimiento por 72 h) corrido, camino completo
  confirmado salvo el borrado de Calendar (bug recurrente aparte, no de
  este workflow).
- 2026-09-24: primera documentación completa (L7) — este workflow nunca
  había tenido notas ni índice en el repo.
- 2026-09-25 (L9b): aclarado que con 0 ítems en `Marcar renegociación
  vencida` o `Call 'Cancelar turno'` termina toda la corrida, no solo la
  rama de esa renegociación.
- 2026-10-08: llamada a Cancelar turno con `origen = 'sistema'`; `errorWorkflow` configurado como Notificación de error. Conexiones sin cambios.
