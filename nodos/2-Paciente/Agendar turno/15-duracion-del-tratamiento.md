# Nodo 15: Duración del tratamiento

- **ID en n8n**: `3fee5b00-adda-433e-b66c-1de485fed44d`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Duración del tratamiento
- **Grupo funcional**: Cálculo de horario del turno
- **Estado**: Productivo

- **Descripción**:
  Trae la duración en minutos y el nombre del tratamiento solicitado.

- **Rol en el sistema**:
  La duración es necesaria para calcular `hora_fin` del turno.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `tratamiento_id` — viene de `Agendar turno` (trigger), llegando por la
    rama "no existe turno error previo" de `¿existe turno error previo?`.

- **Parámetros técnicos**:
  - Operation: Execute Query
  - Query: `SELECT duracion_minutos, nombre FROM tratamientos WHERE id = $1`
  - Query Replacement: `={{$('Agendar turno').item.json.tratamiento_id}}`

- **Expresiones clave**:
  - `{{$('Agendar turno').item.json.tratamiento_id}}` → id del tratamiento,
    tomado del trigger original.

- **Comportamiento**:
  Devuelve un solo registro con `duracion_minutos` y `nombre` del
  tratamiento.

- **Salidas**:
  - `{ duracion_minutos: number, nombre: string }`
  - Va a `Calcular hora_fin`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿existe turno error previo?` (rama false)
  - Nodo(s) siguiente(s): `Calcular hora_fin`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  Si `tratamiento_id` no existe en la tabla `tratamientos`, la query no
  devuelve filas y el nodo siguiente (`Calcular hora_fin`) fallaría al leer
  `duracion_minutos` de un item vacío.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial (bajo el bloque directo, previo al
    fix de duplicados).
  - 2026-08-23 (aprox.): su nodo anterior pasó a ser `¿existe turno error
    previo?` (antes era `¿Slot libre?` directo) por el fix de duplicados.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-23T17:03:30.179Z);
    movida a `nodos/2-Paciente/Agendar turno/`; actualizada la conexión de
    entrada.
