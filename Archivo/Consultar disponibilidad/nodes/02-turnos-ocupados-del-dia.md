# Nodo 02: Turnos ocupados del día

- **ID en n8n**: `4327d7b0-5b0b-4687-989e-0c82beb69f05`
- **Workflow / archivo**: `Consultar disponibilidad`
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Turnos ocupados del día
- **Grupo funcional**: consulta de disponibilidad
- **Estado**: Productivo

- **Descripción**:
  Trae todos los turnos ya confirmados para esa fecha del dentista pedido
  **y de cualquier otro dentista que comparta su mismo consultorio físico**,
  con `hora_inicio` y `hora_fin`, para poder calcular después qué huecos
  quedan libres.

- **Rol en el sistema**:
  Es la base de datos "ocupada" contra la que se compara el horario de
  atención completo, para descartar los slots que se superponen con turnos
  existentes — propios o de un compañero de consultorio.

- **Credenciales**:
  - Postgres: `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `dentista_id`, `fecha`, `excluir_turno_id` (opcional, `null` si no aplica) — desde el trigger.

- **Parámetros técnicos**:
  - Operation: Execute Query
  - Query:
    ```sql
    SELECT hora_inicio, hora_fin
    FROM turnos t
    WHERE t.fecha = $2
      AND t.estado = 'confirmado'
      AND ($3::int IS NULL OR t.id <> $3)
      AND t.dentista_id IN (
        SELECT id FROM clientes c2
        WHERE c2.id = $1
           OR (c2.consultorio_id IS NOT NULL
               AND c2.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1))
      )
    UNION ALL
    SELECT hora_inicio, hora_fin
    FROM bloqueos_agenda
    WHERE dentista_id = $1
      AND fecha = $2
    ORDER BY hora_inicio
    ```
  - Query Replacement: `={{ [$json.dentista_id, $json.fecha, $json.excluir_turno_id ?? null] }}`

- **Expresiones clave**:
  - `$json.dentista_id`, `$json.fecha`, `$json.excluir_turno_id` → parámetros
    posicionales `$1`/`$2`/`$3` de la query.

- **Comportamiento**:
  Filtra solo turnos `confirmado` — turnos cancelados no bloquean horarios.
  El cruce por `consultorio_id` (subquery contra `clientes`) hace que un
  turno de un dentista bloquee también la agenda de quien comparte su
  consultorio (hoy: Dentista A/Dentista B, `consultorio_id = 1`); un dentista sin
  `consultorio_id` asignado (`NULL`, ej. Dentista C) solo se ve a sí mismo.
  El `UNION ALL` con `bloqueos_agenda` sigue siendo solo por el propio
  dentista — un bloqueo propio no reserva la sala para el compañero.
  Devuelve tantas filas como turnos/bloqueos ocupados haya ese día (puede
  ser cero).

- **Salidas**:
  - Una fila por turno ocupado (`hora_inicio`, `hora_fin`).
  - Va a `Merge` (input 0).

- **Conexiones**:
  - Nodo(s) anterior(es): `Consultar disponibilidad` (trigger)
  - Nodo(s) siguiente(s): `Merge`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  Corre en paralelo con `Duración del tratamiento` — ambas consultas son
  independientes entre sí, por eso se unen después con `Merge`.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
  - 2026-08-23: agregado el cruce por `consultorio_id` compartido (Dentista A/
    Dentista B) — un turno confirmado de uno bloquea la agenda del otro,
    porque comparten consultorio y camilla físicos. Columna
    `clientes.consultorio_id` agregada como parte del mismo cambio. Ver
    `Archivo/Consultorios y calendarios/planes/consultorio-compartido-bloqueo-cruzado.md`.
