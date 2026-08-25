# Nodo 02: Traer turno

- **ID en n8n**: `64c8a54b-1910-46ad-b2bb-0f6c3e2c285d`
- **Workflow / archivo**: `Cancelar turno.json`
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Traer turno
- **Grupo funcional**: forma parte del flujo Calendario — validación de titularidad del turno
- **Estado**: Productivo

- **Descripción**:
  Busca el turno a cancelar, validando que exista, que esté `confirmado` y
  que pertenezca al cliente que pide la cancelación.

- **Rol en el sistema**:
  Es el filtro de seguridad/consistencia: evita que un cliente cancele un
  turno de otro cliente, o que se intente cancelar un turno que ya no está
  activo (ya cancelado o ya pasado).

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `turno_id`, `cliente_id` — vienen de `When Executed by Another Workflow` (trigger).

- **Parámetros técnicos**:
  - Operation: Execute Query
  - Query:
    ```sql
    SELECT t.dentista_id, t.google_event_id, c.google_calendar_id
    FROM turnos t
    JOIN clientes c ON c.id = t.dentista_id
    WHERE t.id = $1 AND t.cliente_id = $2 AND t.estado = 'confirmado'
    ```
  - Query Replacement: `{{[ $json.turno_id, $json.cliente_id] }}`

- **Expresiones clave**:
  - `{{[ $json.turno_id, $json.cliente_id] }}` → arma el array de parámetros posicionales `$1` (turno_id) y `$2` (cliente_id) para la query.

- **Comportamiento**:
  Hace join con `clientes` (usando `dentista_id` para resolver el
  `google_calendar_id` del dentista dueño del turno) y filtra por
  `t.id`, `t.cliente_id` y `estado = 'confirmado'` simultáneamente. Si el
  turno no existe, no pertenece a ese cliente, o ya no está confirmado, la
  query no devuelve filas.

- **Salidas**:
  - `{ dentista_id, google_event_id, google_calendar_id }` (o ningún item si no matchea).
  - Va a `If`.

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow` (trigger)
  - Nodo(s) siguiente(s): `If`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  El filtro `t.cliente_id = $2` es el que garantiza que un cliente no pueda
  cancelar el turno de otro — confirmar que `cliente_id` llega
  correctamente resuelto desde "Cerebro del agente" (había una duda abierta
  en el handoff del 2026-08-06 sobre este mapeo; el `updatedAt` de este
  workflow es del mismo día de esta documentación, 2026-08-07, lo que sugiere
  que se tocó recientemente — posible fix ya aplicado, pendiente de
  confirmar con Dueño).

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
