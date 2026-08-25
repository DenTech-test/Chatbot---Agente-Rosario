# Índice del flujo: Cancelar turno

## Visión global

Sub-workflow de n8n invocado por "Cerebro del agente" como tool para
cancelar un turno existente. Valida que el turno exista, esté confirmado y
pertenezca al cliente que pide la cancelación, lo marca como `cancelado` en
la tabla `turnos`, y borra el evento correspondiente en el Google Calendar
del dentista.

## Nodos principales

- `01-trigger.md` → recibe `turno_id`, `cliente_id` desde Cerebro del agente.
- `02-traer-turno.md` → busca el turno, valida titularidad y estado `confirmado`.
- `03-if.md` → bifurca según si el turno fue encontrado.
- `04-edit-fields.md` → responde error si el turno no existe/no es del cliente/ya no está confirmado.
- `05-update-rows.md` → marca el turno como `cancelado` en la tabla `turnos`.
- `06-borrar-turno-google-calendar.md` → borra el evento en Google Calendar (HTTP Request DELETE).

## Conexiones y lógica

### Validación de titularidad del turno

- **`When Executed by Another Workflow` (trigger) → `Traer turno`**
  - **Razón**: antes de cancelar hay que confirmar que el turno existe, está confirmado y pertenece al cliente que pide la cancelación.
  - **Lógica**: join `turnos`/`clientes` filtrando por `id`, `cliente_id` y `estado = 'confirmado'`; trae también los datos necesarios para borrar el evento de Google Calendar.

- **`Traer turno` → `If`**
  - **Razón**: separar la consulta de la decisión.
  - **Lógica**: evalúa si `dentista_id` vino con valor (turno encontrado) o vacío (no encontrado/no autorizado).

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `dentista_id` no vacío (turno encontrado) | `Update rows in a table` |
| Output 1 (false) | `dentista_id` vacío (turno no encontrado) | `Edit Fields` |

- **`If` → `Edit Fields`** (rama false)
  - **Razón**: cortar el flujo temprano si el turno no es válido para cancelar, sin tocar base de datos ni Google Calendar.
  - **Lógica**: arma una respuesta fija de error para que el agente se la comunique al cliente.

### Cancelación y sincronización con Google Calendar

- **`If` → `Update rows in a table`** (rama true)
  - **Razón**: con el turno validado, se procede a marcarlo como cancelado.
  - **Lógica**: update de `estado = 'cancelado'` sobre la fila del turno.

- **`Update rows in a table` → `Borrar turno en Google Calendar`**
  - **Razón**: hay que borrar el evento de Google Calendar para que no siga apareciendo en la agenda del dentista.
  - **Lógica**: DELETE directo a la API REST de Google Calendar usando el `google_event_id` traído por `Traer turno`.

## Estado actual del flujo

- **Implementados**: los 6 nodos, activo y en producción en n8n (id `PG4C3sSwatVgIMjx`).
- **En desarrollo**: ninguno.
- **Pendientes**: ninguno.

## Historial de cambios

- 2026-08-07: Documentación inicial, junto con "Agendar turno", bajo un
  índice compartido `index-Calendario.md` que agrupaba ambos sub-workflows
  del flujo de turnos.
- 2026-08-07: Dueño renombró en n8n el nodo "Crear turno en Google Calendar"
  (HTTP Request DELETE) a "Borrar turno en Google Calendar"; se actualizó la
  documentación en consecuencia.
- 2026-08-07: Separado en su propio índice independiente — el agrupador
  "Calendario" se descartó porque no reflejaba cómo se terminó organizando
  el proyecto (cada sub-workflow de turnos se documenta y archiva por
  separado, igual que cualquier otro flujo).
