# Nodo 02: Traer turno

- **ID en n8n**: `af16a2ed-83f0-4a35-bb77-ba8c78c33a9c`
- **Workflow / archivo**: `Reagendar turno`
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Traer turno
- **Grupo funcional**: validación de titularidad del turno
- **Estado**: Productivo

- **Descripción**:
  Busca el turno a reagendar, validando que exista, esté confirmado y
  pertenezca al cliente que pide el cambio. Trae también los datos
  necesarios para revalidar el nuevo horario y actualizar el evento de
  Google Calendar.

- **Rol en el sistema**:
  Es el filtro de seguridad y de datos: sin esta validación, cualquier
  cliente podría reagendar el turno de otro pasando cualquier `turno_id`.

- **Credenciales**:
  - Postgres: `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `turno_id`, `cliente_id` (desde el trigger).

- **Parámetros técnicos**:
  - Operation: Execute Query
  - Query:
    ```sql
    SELECT t.dentista_id, t.tratamiento_id, t.google_event_id, c.google_calendar_id
    FROM turnos t
    JOIN clientes c ON c.id = t.dentista_id
    WHERE t.id = $1 AND t.cliente_id = $2 AND t.estado = 'confirmado'
    ```
  - Query Replacement: `={{[ $json.turno_id, $json.cliente_id] }}`

- **Expresiones clave**:
  - `{{[ $json.turno_id, $json.cliente_id] }}` → parámetros posicionales
    `$1`/`$2`.

- **Comportamiento**:
  Filtra por `id`, `cliente_id` (titularidad) y `estado = 'confirmado'`. El
  join contra `clientes c ON c.id = t.dentista_id` usa la tabla `clientes`
  compartida entre dentistas y pacientes, filtrando por `dentista_id` para
  traer el `google_calendar_id` del dentista dueño del turno. Si no
  encuentra fila (turno inexistente, de otro cliente, o no confirmado), el
  siguiente nodo (`If: ¿turno existe?`) evalúa `dentista_id` vacío.

- **Salidas**:
  - Una fila (o ninguna) con `dentista_id`, `tratamiento_id`,
    `google_event_id`, `google_calendar_id`.
  - Va a `If: ¿turno existe?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Reagendar turno` (trigger)
  - Nodo(s) siguiente(s): `If: ¿turno existe?`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  Acá el filtro `t.cliente_id = $2` sí está presente desde el diseño
  original de este flujo (a diferencia del bug que hubo que corregir en
  "Cancelar turno" — ver `Archivo/Cancelar turno/nodes/02-traer-turno.md`).
  No hace falta ninguna corrección de titularidad en este nodo.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
