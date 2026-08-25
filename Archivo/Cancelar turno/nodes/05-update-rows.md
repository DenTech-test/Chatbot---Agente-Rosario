# Nodo 05: Update rows in a table

- **ID en n8n**: `66d21f8b-d1f5-448d-9427-86bc316ee919`
- **Workflow / archivo**: `Cancelar turno.json`
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Update rows in a table
- **Grupo funcional**: forma parte del flujo Calendario — persistencia de la cancelación
- **Estado**: Productivo

- **Descripción**:
  Marca el turno como `cancelado` en la tabla `turnos`.

- **Rol en el sistema**:
  Es el paso que efectivamente libera el horario en base de datos — a partir
  de acá, el slot vuelve a estar disponible para otros clientes.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `turno_id` — viene de `When Executed by Another Workflow` (trigger).

- **Parámetros técnicos**:
  - Operation: Update, tabla `turnos`, matching column `id`.
  - Columnas asignadas: `id = {{ $('When Executed by Another Workflow').item.json.turno_id }}`, `estado = "cancelado"`.

- **Expresiones clave**:
  - `{{ $('When Executed by Another Workflow').item.json.turno_id }}` → id del turno, tomado del trigger original (no del item actual, que en este punto viene de `If`).

- **Comportamiento**:
  Update simple sobre una sola fila, sin tocar `google_event_id` ni otros
  campos — el turno queda marcado como cancelado pero conserva el
  `google_event_id` hasta que `Borrar turno en Google Calendar` borra el
  evento de Google.

- **Salidas**:
  - Fila de `turnos` actualizada.
  - Va a `Borrar turno en Google Calendar`.

- **Conexiones**:
  - Nodo(s) anterior(es): `If` (rama true)
  - Nodo(s) siguiente(s): `Crear turno en Google Calendar`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  No borra ni actualiza `google_event_id` a `NULL` — si el turno se vuelve a
  reactivar en el futuro por algún proceso, quedaría con un `google_event_id`
  apuntando a un evento ya borrado de Google Calendar.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
