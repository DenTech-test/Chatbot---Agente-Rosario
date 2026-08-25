# Nodo 16: Traer turno (Cancelar turno (dentista))

- **ID en n8n**: `31fd18cd-596e-4c94-be00-ec352add4500`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`), clon de `Traer turno` en "Cancelar turno" (`PG4C3sSwatVgIMjx`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Traer turno
- **Grupo funcional**: Validación de autorización antes de cancelar (lado dentista)
- **Estado**: Productivo.

- **Descripción**:
  Busca el turno por `id`, exigiendo que pertenezca al `dentista_id` que lo
  pide y que esté `confirmado` — si no matchea, el turno no existe para
  efectos de esta acción (no revela turnos de otros dentistas).

- **Rol en el sistema**:
  Es el punto exacto donde se aplica la autorización — la única diferencia
  de lógica real respecto al "Traer turno" original de pacientes (que filtra
  por `cliente_id` en vez de `dentista_id`). Sin este filtro, cualquier
  dentista podría cancelar el turno de otro dentista.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - `{ turno_id, dentista_id }`.
  - Viene de: `When Executed by Another Workflow`.

- **Parámetros técnicos**:
  - Query:
    ```sql
    SELECT t.dentista_id, t.google_event_id, c.google_calendar_id
    FROM turnos t
    JOIN clientes c ON c.id = t.dentista_id
    WHERE t.id = $1 AND t.dentista_id = $2 AND t.estado = 'confirmado'
    ```
  - Query Replacement: `={{[ $json.turno_id, $json.dentista_id] }}`.

- **Expresiones clave**:
  - `$json.turno_id`, `$json.dentista_id` → del trigger.

- **Comportamiento**: Si hay match, devuelve 1 fila con `dentista_id`,
  `google_event_id` y `google_calendar_id` del turno. Si no hay match (turno
  inexistente, no `confirmado`, o de otro dentista), devuelve 0 filas.

- **Salidas**:
  - `{ dentista_id, google_event_id, google_calendar_id }` (0 o 1 fila). Va a: `If`.

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow`.
  - Nodo(s) siguiente(s): `If`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Este `JOIN` con `clientes` (alias `c`) trae el calendario del **dentista
    dueño del turno** (`c.id = t.dentista_id`), no el del dentista que pide
    cancelar — en este caso son la misma persona (solo se puede cancelar el
    turno propio), pero conceptualmente el join siempre resuelve el
    calendario a partir de `t.dentista_id`, no del parámetro `$2` de la
    query.
  - Único cambio real respecto al original: `t.dentista_id = $2` en vez de
    `t.cliente_id = $2` — confirmado leyendo el original vía
    `n8n_get_workflow` (id `PG4C3sSwatVgIMjx`).

- **Historial de cambios**:
  - 2026-08-09: nodo clonado del original con el cambio de columna de autorización.
