# Nodo 03: Duración del tratamiento

- **ID en n8n**: `7cc4ffbb-413d-4788-bb16-e530f7ebbbdc`
- **Workflow / archivo**: `Consultar disponibilidad`
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Duración del tratamiento
- **Grupo funcional**: consulta de disponibilidad
- **Estado**: Productivo

- **Descripción**:
  Trae `duracion_minutos` del tratamiento solicitado, necesario para saber
  cuánto tiempo hay que reservar al calcular los slots libres.

- **Rol en el sistema**:
  Sin la duración no se puede calcular si un slot "entra" antes del cierre
  ni si se solapa con un turno ocupado — es un input obligatorio del cálculo
  en `Calcular slots libres`.

- **Credenciales**:
  - Postgres: `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `tratamiento_id` (desde el trigger).

- **Parámetros técnicos**:
  - Operation: Execute Query
  - Query: `SELECT duracion_minutos FROM tratamientos WHERE id = $1`
  - Query Replacement: `={{ $json.tratamiento_id }}`

- **Expresiones clave**:
  - `{{ $json.tratamiento_id }}` → parámetro posicional `$1`.

- **Comportamiento**:
  Corre en paralelo con `Turnos ocupados del día`, sobre el mismo item de
  entrada del trigger.

- **Salidas**:
  - Una fila con `duracion_minutos`.
  - Va a `Merge` (input 1).

- **Conexiones**:
  - Nodo(s) anterior(es): `Consultar disponibilidad` (trigger)
  - Nodo(s) siguiente(s): `Merge`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  Si `tratamiento_id` no existe en `tratamientos`, la query no devuelve
  filas y `Calcular slots libres` fallaría al leer `.first().json` (no hay
  manejo explícito de ese caso — asume que el agente siempre pasa un
  `tratamiento_id` válido).

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
