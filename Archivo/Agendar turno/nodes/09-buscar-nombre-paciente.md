# Nodo 09: Buscar nombre del paciente

- **ID en n8n**: `b051e9c3-8060-45d6-b053-ab1b79c5288a`
- **Workflow / archivo**: `Agendar turno.json`
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Buscar nombre del paciente
- **Grupo funcional**: forma parte del flujo Calendario — integración con Google Calendar
- **Estado**: Productivo

- **Descripción**:
  Trae el nombre del cliente/paciente para usarlo en el título del evento de
  Google Calendar.

- **Rol en el sistema**:
  El evento de Google Calendar necesita un `summary` legible para el
  dentista ("Nombre paciente - Nombre tratamiento"); este nodo aporta la
  parte del nombre.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `cliente_id` — viene de `Agendar turno` (trigger).

- **Parámetros técnicos**:
  - Operation: Execute Query
  - Query: `SELECT nombre FROM clientes WHERE id = $1`
  - Query Replacement: `{{$('Agendar turno').item.json.cliente_id}}`

- **Expresiones clave**:
  - `{{$('Agendar turno').item.json.cliente_id}}` → id del cliente, tomado del trigger original.

- **Comportamiento**:
  Devuelve un solo registro con `nombre`.

- **Salidas**:
  - `{ nombre: string }`
  - Va a `Crear turno en Google Calendar`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar calendario del dentista`
  - Nodo(s) siguiente(s): `Crear turno en Google Calendar`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  N/A

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
