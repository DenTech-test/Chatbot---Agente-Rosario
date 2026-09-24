# Nodo 18: Update rows in a table (Cancelar turno (dentista))

- **ID en n8n**: `f9fdcb58-1d40-4f1b-9ad2-421b79d84557`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, `operation: update`)
- **Nombre visible**: Update rows in a table
- **Grupo funcional**: Persistencia de la cancelación
- **Estado**: Productivo.

- **Descripción**:
  Actualiza el turno a `estado = 'cancelado'`.

- **Rol en el sistema**:
  Es la escritura real que efectiviza la cancelación en `turnos` — libera el
  horario para que `Consultar disponibilidad` vuelva a ofrecerlo.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - `{ dentista_id, google_event_id, google_calendar_id }` (de `Traer turno`, vía la rama `true` de `If`).
  - Viene de: `If` (rama true).

- **Parámetros técnicos**:
  - `schema`: `public`, `table`: `turnos`, `operation`: `update`.
  - Columnas mapeadas: `id = {{ $('When Executed by Another Workflow').item.json.turno_id }}`, `estado = "cancelado"` (matching column: `id`).

- **Expresiones clave**:
  - `{{ $('When Executed by Another Workflow').item.json.turno_id }}` →
    referencia directa al trigger (no al `id` de `Traer turno`, que no
    devuelve `id` de turno en su `SELECT`).

- **Comportamiento**: Actualiza solo `estado` de la fila con ese `id`, sin
  tocar el resto de columnas.

- **Salidas**: `{ success: true }` (respuesta estándar de un update de n8n).
  Va a: `Borrar turno en Google Calendar`.

- **Conexiones**:
  - Nodo(s) anterior(es): `If` (rama true).
  - Nodo(s) siguiente(s): `Borrar turno en Google Calendar`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Idéntico al nodo homónimo del "Cancelar turno" original — no depende de
    `dentista_id`/`cliente_id`, solo del `turno_id`, que ya llegó validado
    por `Traer turno`/`If`.

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original.
