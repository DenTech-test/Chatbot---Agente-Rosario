# Índice del flujo: Cancelar turno

## Visión global

Sub-workflow de n8n (`PG4C3sSwatVgIMjx`) invocado por "Cerebro del agente"
como tool para cancelar un turno existente. Valida que el turno exista,
esté confirmado y pertenezca al cliente que pide la cancelación, lo marca
como `cancelado` en la tabla `turnos`, y sincroniza el borrado del evento
correspondiente en Google Calendar invocando al sub-workflow compartido
"Sincronizar turno con Calendar". Al paciente siempre se le confirma la
cancelación (ya es un hecho en base de datos); si falla el borrado del
evento, se avisa por Telegram a Dueño en paralelo.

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

### Validación de titularidad del turno

- **`When Executed by Another Workflow` (trigger) → `Traer turno`**
  - **Razón**: antes de cancelar hay que confirmar que el turno existe, está confirmado y pertenece al cliente.
  - **Lógica**: join `turnos`/`clientes` filtrando por `id`, `cliente_id` y `estado = 'confirmado'`.

- **`Traer turno` → `If`**
  - **Razón**: separar la consulta de la decisión.
  - **Lógica**: evalúa si `dentista_id` vino con valor. Desde el 2026-10-02 `Traer turno` tiene `alwaysOutputData: true`: con 0 filas emite un ítem vacío, así que este `If` siempre corre y la rama false se alcanza.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `dentista_id` no vacío (turno encontrado) | `Update rows in a table` |
| Output 1 (false) | `dentista_id` vacío (turno no encontrado) | `Edit Fields` |

- **`If` → `Edit Fields`** (rama false)
  - **Razón**: cortar el flujo temprano si el turno no es válido para cancelar.
  - **Lógica**: arma una respuesta fija: `{ mensaje: "No encontré ese turno como vigente: puede que ya se haya cancelado o movido.", cancelado: false, motivo: "turno_no_encontrado" }`. El `motivo` le avisa al agente que el turno ya no está vigente (no es un error).

### Cancelación y sincronización con Google Calendar

- **`If` → `Update rows in a table`** (rama true)
  - **Razón**: con el turno validado, se procede a marcarlo como cancelado.
  - **Lógica**: update de `estado = 'cancelado'` sobre la fila del turno.

- **`Update rows in a table` → `Call 'Sincronizar turno con Calendar'`**
  - **Razón**: delega el borrado del evento al sub-workflow compartido.
  - **Lógica**: pasa `turno_id` y espera la respuesta.

- **`Call 'Sincronizar turno con Calendar'` → `¿Sync exitosa?`**
  - **Razón**: separar la invocación de la decisión.
  - **Lógica**: evalúa `sync_exitosa`.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `sync_exitosa == true` | `Responder cancelación confirmada` |
| Output 1 (false) | `sync_exitosa == false` | `Responder cancelación confirmada` **y** `Avisar fallo de borrado en Calendar` |

- **`¿Sync exitosa?` → `Responder cancelación confirmada`** (ambas ramas)
  - **Razón**: el turno ya está cancelado en base de datos sin importar qué pase con Calendar — el paciente siempre recibe la confirmación.
  - **Lógica**: arma la respuesta de éxito.

- **`¿Sync exitosa?` → `Avisar fallo de borrado en Calendar`** (rama false, en paralelo)
  - **Razón**: sin este aviso, el evento quedaría visible en el calendario del dentista sin que nadie se entere.
  - **Lógica**: manda un mensaje de Telegram a Dueño con el id del turno y del evento.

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
