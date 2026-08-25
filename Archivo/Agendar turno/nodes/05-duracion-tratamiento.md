# Nodo 05: Duración del tratamiento

- **ID en n8n**: `3fee5b00-adda-433e-b66c-1de485fed44d`
- **Workflow / archivo**: `Agendar turno.json`
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Duración del tratamiento
- **Grupo funcional**: forma parte del flujo Calendario — cálculo de horario del turno
- **Estado**: Productivo

- **Descripción**:
  Trae la duración en minutos y el nombre del tratamiento solicitado.

- **Rol en el sistema**:
  La duración es necesaria para calcular `hora_fin` del turno; el nombre se
  usa después para el título del evento de Google Calendar.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `tratamiento_id` — viene de `Agendar turno` (trigger), vía `¿Slot libre?` (rama false).

- **Parámetros técnicos**:
  - Operation: Execute Query
  - Query: `SELECT duracion_minutos, nombre FROM tratamientos WHERE id = $1`
  - Query Replacement: `{{$('Agendar turno').item.json.tratamiento_id}}`

- **Expresiones clave**:
  - `{{$('Agendar turno').item.json.tratamiento_id}}` → id del tratamiento, tomado del trigger original (no del item actual, que en este punto ya viene de `¿Slot libre?`).

- **Comportamiento**:
  Devuelve un solo registro con `duracion_minutos` y `nombre` del tratamiento.

- **Salidas**:
  - `{ duracion_minutos: number, nombre: string }`
  - Va a `Calcular hora_fin`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Slot libre?` (rama false)
  - Nodo(s) siguiente(s): `Calcular hora_fin`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  Si `tratamiento_id` no existe en la tabla `tratamientos`, la query no
  devuelve filas y el nodo siguiente (`Calcular hora_fin`) fallaría al leer
  `duracion_minutos` de un item vacío.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
