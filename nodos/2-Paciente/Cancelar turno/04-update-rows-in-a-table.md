# Nodo 04: Update rows in a table

- **ID en n8n**: `66d21f8b-d1f5-448d-9427-86bc316ee919`
- **Workflow / archivo**: `"Cancelar turno"` (`PG4C3sSwatVgIMjx`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Update rows in a table
- **Grupo funcional**: Persistencia de la cancelación
- **Estado**: Productivo

- **Descripción**:
  Marca el turno como `cancelado` en la tabla `turnos`.

- **Rol en el sistema**:
  Es el paso que efectivamente libera el horario en base de datos — a
  partir de acá, el slot vuelve a estar disponible para otros clientes.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `turno_id` — viene de `When Executed by Another Workflow` (trigger).

- **Parámetros técnicos**:
  - Operation: Update, tabla `turnos`, matching column `id`.
  - Columnas asignadas: `id = {{ $('When Executed by Another
    Workflow').item.json.turno_id }}`, `estado = "cancelado"`.

- **Expresiones clave**:
  - `{{ $('When Executed by Another Workflow').item.json.turno_id }}` →
    id del turno, tomado del trigger original (no del item actual, que en
    este punto viene de `If`).

- **Comportamiento**:
  Update simple sobre una sola fila, sin tocar `google_event_id` ni otros
  campos — el turno queda marcado como cancelado pero conserva el
  `google_event_id` hasta que la sincronización con Calendar lo borre.

- **Salidas**:
  - Fila de `turnos` actualizada.
  - Va a `Call 'Sincronizar turno con Calendar'`.

- **Conexiones**:
  - Nodo(s) anterior(es): `If` (rama true)
  - Nodo(s) siguiente(s): `Call 'Sincronizar turno con Calendar'`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n). **No completa `modificado_por`**
  (pendiente de `today's plan/historial-de-turnos.md`, paso 4 — el valor
  esperado para este workflow sería `paciente`).

- **Notas / gotchas**:
  No borra ni actualiza `google_event_id` a `NULL` — si el turno se
  vuelve a reactivar en el futuro por algún proceso, quedaría con un
  `google_event_id` apuntando a un evento que "Sincronizar turno con
  Calendar" debería haber borrado.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-15T23:20:09.302Z);
    movida a `nodos/2-Paciente/Cancelar turno/`; actualizada la conexión
    de salida (antes iba directo a `Borrar turno en Google Calendar`, hoy
    va a `Call 'Sincronizar turno con Calendar'`); agregada nota de
    `modificado_por` pendiente.
