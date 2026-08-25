# Nodo 08: Buscar calendario del dentista

- **ID en n8n**: `d1917e9e-e938-4120-9e2b-b111c55be29b`
- **Workflow / archivo**: `Agendar turno.json`
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Buscar calendario del dentista
- **Grupo funcional**: forma parte del flujo Calendario — integración con Google Calendar
- **Estado**: Productivo

- **Descripción**:
  Trae el `google_calendar_id` del dentista para saber en qué calendario de
  Google crear el evento.

- **Rol en el sistema**:
  Cada dentista tiene su propio Google Calendar; este nodo resuelve cuál
  usar antes de llamar a la API de Google Calendar.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `dentista_id` — viene de `Agendar turno` (trigger).

- **Parámetros técnicos**:
  - Operation: Execute Query
  - Query: `SELECT google_calendar_id FROM clientes WHERE id = $1`
  - Query Replacement: `{{$('Agendar turno').item.json.dentista_id}}`

- **Expresiones clave**:
  - `{{$('Agendar turno').item.json.dentista_id}}` → id del dentista, tomado del trigger original.

- **Comportamiento**:
  Devuelve un solo registro con `google_calendar_id`.

- **Salidas**:
  - `{ google_calendar_id: string }`
  - Va a `Buscar nombre del paciente`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Insertar turno`
  - Nodo(s) siguiente(s): `Buscar nombre del paciente`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  La query consulta la tabla `clientes` (no una tabla `dentistas`) filtrando
  por `id = dentista_id` — el modelo de datos del proyecto usa `clientes`
  como tabla única para dentistas y pacientes, distinguidos por algún campo
  de rol no visible en esta query puntual.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
