# Nodo 02: Traer turno

- **ID en n8n**: `64c8a54b-1910-46ad-b2bb-0f6c3e2c285d`
- **Workflow / archivo**: `"Cancelar turno"` (`PG4C3sSwatVgIMjx`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Traer turno
- **Grupo funcional**: Validación de titularidad del turno
- **Estado**: Productivo

- **Descripción**:
  Busca el turno a cancelar, validando que exista, que esté `confirmado` y
  que pertenezca al cliente que pide la cancelación.

- **Rol en el sistema**:
  Es el filtro de seguridad/consistencia: evita que un cliente cancele un
  turno de otro cliente, o que se intente cancelar un turno que ya no está
  activo.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `turno_id`, `cliente_id` — vienen de `When Executed by Another
    Workflow` (trigger).

- **Parámetros técnicos**:
  - Operation: Execute Query
  - Query:
    ```sql
    SELECT t.id, t.dentista_id, t.google_event_id, c.google_calendar_id
    FROM turnos t JOIN clientes c ON c.id = t.dentista_id
    WHERE t.id = $1 AND t.cliente_id = $2 AND t.estado = 'confirmado'
    ```
  - Query Replacement: `={{[ $json.turno_id, $json.cliente_id] }}`

- **Expresiones clave**:
  - `{{[ $json.turno_id, $json.cliente_id] }}` → arma el array de
    parámetros posicionales `$1` (turno_id) y `$2` (cliente_id).

- **Comportamiento**:
  Hace join con `clientes` (usando `dentista_id`) y filtra por `t.id`,
  `t.cliente_id` y `estado = 'confirmado'` simultáneamente. Si el turno no
  existe, no pertenece a ese cliente, o ya no está confirmado, la query no
  devuelve filas.

- **Salidas**:
  - `{ id, dentista_id, google_event_id, google_calendar_id }` (o ningún
    item si no matchea).
  - Va a `If`.

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow` (trigger)
  - Nodo(s) siguiente(s): `If`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  El filtro `t.cliente_id = $2` es el que garantiza que un cliente no
  pueda cancelar el turno de otro. La query agrega `t.id` a la selección
  respecto de la versión archivada (necesario para el mensaje de aviso de
  Telegram del nodo 08, que referencia `Traer turno`.`id`).

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial (sin `t.id` en el `SELECT`).
  - Fecha no registrada: se agregó `t.id` al `SELECT`.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-15T23:20:09.302Z);
    movida a `nodos/2-Paciente/Cancelar turno/`.
