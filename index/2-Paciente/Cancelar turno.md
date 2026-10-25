# Índice del flujo: Cancelar turno

## Visión global

Sub-workflow de n8n (`PG4C3sSwatVgIMjx`) invocado por "Cerebro del agente"
como tool para cancelar un turno existente. Valida que el turno exista,
esté confirmado y pertenezca al cliente que pide la cancelación, lo marca
como `cancelado` en la tabla `turnos`, y sincroniza el borrado del evento
correspondiente en Google Calendar invocando al sub-workflow compartido
"Sincronizar turno con Calendar". Al paciente siempre se le confirma la
cancelación (ya es un hecho en base de datos); si falla el borrado del
evento, primero se intenta avisar por Telegram a Dueño y después se confirma la cancelación.

Verificado con n8n-nativo: publicado = borrador; `updatedAt` `2026-10-20T23:01:52.025Z`.

## Nodos principales

- `01-when-executed-by-another-workflow.md` → recibe `turno_id`, `cliente_id` desde Cerebro del agente.
- `02-traer-turno.md` → busca el turno, valida titularidad y estado `confirmado`.
- `03-if.md` → bifurca según si el turno fue encontrado.
- `04-update-rows-in-a-table.md` → marca el turno como `cancelado` en la tabla `turnos`.
- `05-call-sincronizar-turno-con-calendar.md` → invoca al sub-workflow compartido de Calendar.
- `06-sync-exitosa-if.md` → bifurca según si el borrado del evento salió bien.
- `07-responder-cancelacion-confirmada.md` → responde éxito al agente (en ambas ramas).
- `08-avisar-fallo-de-borrado-en-calendar.md` → avisa por Telegram si falló el borrado del evento.
- `09-edit-fields.md` → responde error si el turno no existe/no es del cliente/ya no está confirmado.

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

- **`If` → `Update rows in a table`** (`main`, output 0 → input 0).
  - **Razón**: Cancela el turno encontrado.
  - **Lógica**: Output 0 (true): `dentista_id` no vacío; marca `estado = 'cancelado'`.

- **`If` → `Edit Fields`** (`main`, output 1 → input 0).
  - **Razón**: Responde sin cancelar cuando no hay turno vigente.
  - **Lógica**: Output 1 (false): `dentista_id` vacío; devuelve `cancelado: false` y `motivo: turno_no_encontrado`.

### Update rows in a table

- **`Update rows in a table` → `Call 'Sincronizar turno con Calendar'`** (`main`, output 0 → input 0).
  - **Razón**: Borra el evento después de cancelar en la base.
  - **Lógica**: Pasa `turno_id` al sub-workflow compartido y espera su resultado.

### Call 'Sincronizar turno con Calendar'

- **`Call 'Sincronizar turno con Calendar'` → `¿Sync exitosa?`** (`main`, output 0 → input 0).
  - **Razón**: Decide si hace falta el aviso interno.
  - **Lógica**: Evalúa `sync_exitosa` del sub-workflow de Calendar.

### ¿Sync exitosa?

- **`¿Sync exitosa?` → `Responder cancelación confirmada`** (`main`, output 0 → input 0).
  - **Razón**: Sigue el resultado exitoso de Calendar.
  - **Lógica**: `sync_exitosa == true`.

- **`¿Sync exitosa?` → `Avisar fallo de borrado en Calendar`** (`main`, output 1 → input 0).
  - **Razón**: Gestiona el fallo de Calendar antes de responder.
  - **Lógica**: `sync_exitosa == false`. Telegram precede a la confirmación; el turno ya está cancelado.

### Avisar fallo de borrado en Calendar

- **`Avisar fallo de borrado en Calendar` → `Responder cancelación confirmada`** (`main`, output 0 → input 0).
  - **Razón**: Continúa en serie después del intento de aviso interno.
  - **Lógica**: `onError: continueRegularOutput` mantiene la salida aunque Telegram falle; el destino arma la respuesta final de negocio.

## Llamadas a otros workflows

| Nodo | Workflow llamado (ID) | Para qué |
|---|---|---|
| `Call 'Sincronizar turno con Calendar'` | Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`) | Borrar el evento de Google Calendar del turno cancelado |

## Estado actual del flujo

- **Implementados**: los 9 nodos, activo y en producción en n8n (id `PG4C3sSwatVgIMjx`).
- **En desarrollo**: ninguno.
- **Pendientes**: completar `modificado_por` en `Update rows in a table`
  (`today's plan/historial-de-turnos.md`, paso 4).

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
