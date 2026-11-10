# Índice del flujo: Cancelar turno

## Visión global

Sub-workflow de n8n (`PG4C3sSwatVgIMjx`) invocado por "Cerebro del agente"
como tool, también desde el wrapper de renegociación y Vencer renegociaciones. Valida que el turno exista,
esté confirmado y pertenezca al cliente; exige inicio futuro, origen sistema o renegociación pendiente antes de escribir. Si puede cancelar, lo marca
como `cancelado` en la tabla `turnos`, y sincroniza el borrado del evento
correspondiente en Google Calendar invocando al sub-workflow compartido
"Sincronizar turno con Calendar". Después de cancelar en la base se confirma la
cancelación; si falla el borrado del
evento, primero se intenta avisar por Telegram a Dueño y después se confirma la cancelación.

Verificado con n8n-nativo: publicado = borrador; `updatedAt` `2026-10-31T23:49:47.689Z`.

## Quién lo llama

- Cerebro del agente: tool `Call 'Cancelar turno'`.
- Cancelar turno (renegociación): Execute Workflow `Call 'Cancelar turno'`, sin origen.
- Vencer renegociaciones: Execute Workflow `Call 'Cancelar turno'`, con origen sistema.

## Nodos principales

- `01-when-executed-by-another-workflow.md` → recibe `turno_id`, `cliente_id` y `origen` del llamador.
- `02-traer-turno.md` → busca el turno, valida titularidad y estado `confirmado`; calcula fecha, hora y puede_cancelar.
- `03-if.md` → bifurca según si el turno fue encontrado.
- `04-update-rows-in-a-table.md` → marca el turno como `cancelado` en la tabla `turnos`.
- `05-call-sincronizar-turno-con-calendar.md` → invoca al sub-workflow compartido de Calendar.
- `06-sync-exitosa-if.md` → bifurca según si el borrado del evento salió bien.
- `07-responder-cancelacion-confirmada.md` → responde éxito al agente (en ambas ramas).
- `08-avisar-fallo-de-borrado-en-calendar.md` → avisa por Telegram si falló el borrado del evento.
- `09-edit-fields.md` → responde error si el turno no existe/no es del cliente/ya no está confirmado.

- `10-se-puede-cancelar.md` → evalúa elegibilidad temporal.
- `11-responder-turno-ya-pasado.md` → rechaza el turno pasado sin modificarlo.
- `Call 'Avisar cambio al dentista'` → nodo publicado sin nota propia previa (ID `42b48c5c-496c-4f84-b45a-7ca82d432220`); aviso asíncrono antes de responder.

## Conexiones y lógica

### When Executed by Another Workflow

- **`When Executed by Another Workflow` → `Traer turno`** (`main`, output 0 → input 0).
  - **Razón**: Confirma que el turno existe y pertenece al cliente antes de cancelar.
  - **Lógica**: Consulta el turno confirmado por `turno_id` y `cliente_id`.

### Traer turno

- **`Traer turno` → `If`** (`main`, output 0 → input 0).
  - **Razón**: Separa la consulta de la decisión.
  - **Lógica**: Evalúa `dentista_id`; `alwaysOutputData: true` permite alcanzar la rama falsa con 0 filas.

### If

- **`If` → `¿Se puede cancelar?`** (`main`, output 0 → input 0).
  - **Razón**: Evalúa elegibilidad temporal antes de cancelar.
  - **Lógica**: Output 0 (true): `dentista_id` no vacío.

- **`If` → `Edit Fields`** (`main`, output 1 → input 0).
  - **Razón**: Responde sin cancelar cuando no hay turno vigente.
  - **Lógica**: Output 1 (false): `dentista_id` vacío; devuelve `cancelado: false` y `motivo: turno_no_encontrado`.

### ¿Se puede cancelar?

- **`¿Se puede cancelar?` → `Update rows in a table`** (`main`, output 0 → input 0).
  - **Razón**: Escribe solo si SQL permite cancelar.
  - **Lógica**: `$json.puede_cancelar === true`: futuro, sistema o renegociación pendiente.

- **`¿Se puede cancelar?` → `Responder turno ya pasado`** (`main`, output 1 → input 0).
  - **Razón**: Rechaza la cancelación por cuenta propia de un turno pasado.
  - **Lógica**: Devuelve cancelado false, motivo turno_ya_paso y mensaje con fecha y hora; no escribe ni sincroniza.

### Update rows in a table

- **`Update rows in a table` → `Call 'Sincronizar turno con Calendar'`** (`main`, output 0 → input 0).
  - **Razón**: Borra el evento después de cancelar en la base.
  - **Lógica**: Pasa `turno_id` al sub-workflow compartido y espera su resultado.

### Call 'Sincronizar turno con Calendar'

- **`Call 'Sincronizar turno con Calendar'` → `¿Sync exitosa?`** (`main`, output 0 → input 0).
  - **Razón**: Decide si hace falta el aviso interno.
  - **Lógica**: Evalúa `sync_exitosa` del sub-workflow de Calendar.

### ¿Sync exitosa?

- **`¿Sync exitosa?` → `Call 'Avisar cambio al dentista'`** (`main`, output 0 → input 0).
  - **Razón**: Notifica al dentista después de la sincronización exitosa.
  - **Lógica**: `sync_exitosa == true`.

- **`¿Sync exitosa?` → `Avisar fallo de borrado en Calendar`** (`main`, output 1 → input 0).
  - **Razón**: Gestiona el fallo de Calendar antes de responder.
  - **Lógica**: `sync_exitosa == false`. Telegram precede a la confirmación; el turno ya está cancelado.

### Avisar fallo de borrado en Calendar

- **`Avisar fallo de borrado en Calendar` → `Call 'Avisar cambio al dentista'`** (`main`, output 0 → input 0).
  - **Razón**: Continúa en serie después del intento de aviso interno.
  - **Lógica**: `onError: continueRegularOutput` mantiene la salida aunque Telegram falle; el destino intenta el aviso al dentista.

### Call 'Avisar cambio al dentista'

- **`Call 'Avisar cambio al dentista'` → `Responder cancelación confirmada`** (`main`, output 0 → input 0).
  - **Razón**: La respuesta queda al final del camino exitoso de cancelación.
  - **Lógica**: `waitForSubWorkflow: false`, `onError: continueRegularOutput`; no espera al sub-workflow. Pasa turno_id del trigger, accion cancelo, fecha_anterior y hora_anterior vacías; es_renegociacion es la cadena true solo si origen es sistema y false en otro caso; origen usa paciente como respaldo.

## Llamadas a otros workflows

| Nodo | Workflow llamado (ID) | Para qué |
|---|---|---|
| `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`) | Borrar el evento de Google Calendar del turno cancelado |
| `Call 'Avisar cambio al dentista'` | Avisar cambio al dentista (`30sSU3xC2lEeiRWb`) | Avisar cancelación sin esperar; llamada existente contrastada con lo publicado |

## Estado actual del flujo

- **Implementados**: los 12 nodos, activo y en producción en n8n (id `PG4C3sSwatVgIMjx`).
- **En desarrollo**: ninguno.
- **Pendientes**: nota propia de `Call 'Avisar cambio al dentista'` (faltante previo fuera del encargo). `modificado_por` ya usa origen o paciente en la escritura publicada.

## Historial de cambios

- 2026-08-07: Documentación inicial (6 nodos, HTTP Request DELETE directo a Google Calendar).
- Fecha no registrada (entre 2026-08-07 y 2026-08-15): se reemplazó el
  HTTP Request directo por el sub-workflow compartido "Sincronizar turno
  con Calendar", y se agregó el aviso de Telegram para el caso de fallo.
- 2026-09-24: Índice reescrito desde cero contra el estado real de n8n (9
  nodos, `updatedAt` 2026-08-15T23:20:09.302Z) — la documentación archivada
  describía una estructura (6 nodos, HTTP Request directo) que ya no
  existe.
- 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): `Traer turno` con `alwaysOutputData: true` y `Edit Fields` con mensaje nuevo y `motivo: "turno_no_encontrado"`. Conexiones sin cambios (9/9). Verificado contra n8n (`updatedAt` 2026-10-02T23:55:56.868Z).
- 2026-10-25: W5 de respuesta-subworkflows-y-horario, publicado el 2026-10-21 15:07 UTC: recableado en serie con `Responder…` al final. 9/9 conexiones contrastadas una por una con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-20T23:01:52.025Z`.

- 2026-10-31: elegibilidad temporal y respuesta turno_ya_paso (turnos-antes-de-salida), publicado 01/11.
- 2026-11-10: 12 nodos y 12 conexiones cotejadas; reflejada la llamada existente a Avisar cambio al dentista, ausente del mapa previo. Falta su nota propia; no se modificó n8n.
