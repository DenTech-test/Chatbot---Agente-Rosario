# Nodo 05: Revalidar slot libre

- **ID en n8n**: `9c952e5d-a4f1-4a73-a700-e901c3e05cb5`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Revalidar slot libre
- **Grupo funcional**: Validación de disponibilidad del nuevo horario
- **Estado**: Productivo

- **Descripción**:
  Comprueba si el nuevo horario solicitado (`nueva_fecha`,
  `nueva_hora_inicio`) ya está ocupado por otro turno confirmado del mismo
  dentista. (No mira turnos de otros dentistas del mismo consultorio: ver
  "Notas / gotchas".)

- **Rol en el sistema**:
  Evita pisar otro turno al reagendar — el horario nuevo pudo haberse
  ocupado entre que el cliente lo consultó y confirmó el cambio.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `dentista_id` (de `Traer turno`), `nueva_fecha`, `nueva_hora_inicio`,
    `turno_id` (del trigger).

- **Parámetros técnicos**:
  - Operation: Execute Query
  - Query:
    ```sql
    SELECT EXISTS (
      SELECT 1
      FROM turnos
      WHERE dentista_id = $1
        AND fecha = $2
        AND estado = 'confirmado'
        AND hora_inicio = $3
        AND id <> $4
    ) AS ocupado
    ```
  - Query Replacement: `={{ [$('Traer turno').item.json.dentista_id, $('Reagendar turno').item.json.nueva_fecha, $('Reagendar turno').item.json.nueva_hora_inicio, $('Reagendar turno').item.json.turno_id] }}`

- **Expresiones clave**:
  - `$('Traer turno').item.json.dentista_id` → `$1`
  - `$('Reagendar turno').item.json.nueva_fecha` → `$2`
  - `$('Reagendar turno').item.json.nueva_hora_inicio` → `$3`
  - `$('Reagendar turno').item.json.turno_id` → `$4`

- **Comportamiento**:
  Excluye el propio turno de la comparación (`id <> $4`) — si no lo
  excluyera, el turno que se está reagendando siempre "chocaría consigo
  mismo".

- **Salidas**:
  - `{ ocupado: boolean }`.
  - Va a `If: ¿Slot libre?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Turno es futuro?` (rama true)
  - Nodo(s) siguiente(s): `If: ¿Slot libre?`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  El nombre de la variable de salida es `ocupado`, pero el nodo se llama
  "Revalidar slot libre" — la lectura correcta es "revalida si el slot
  sigue libre" y el resultado boolean indica lo contrario (ocupado).
  - **Cruce por consultorio ausente**: el 2026-08-23 se había agregado a esta
    query el cruce por `consultorio_id` compartido (ver Historial); la query
    real de hoy (`updatedAt` 2026-09-26) no lo tiene, y "Agendar turno" y
    "Reagendar turno (dentista)" se documentaron con él. ⚠️ a confirmar con
    Dueño si se perdió sin querer (ver "A confirmar" del node-list).
  - **Solo `hora_inicio` exacta, no superposición**: la query compara
    `hora_inicio = $3`, no rangos. Un turno confirmado a las 10:30 no bloquea
    mover otro turno a las 10:00 con un tratamiento de 60 min (se pisarían).
    Ver `today's plan/hallazgos-documentacion.md`, temas 20 y 22.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
  - 2026-08-23: agregado el cruce por `consultorio_id` compartido
    (Dentista A/Dentista B).
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-16T21:06:56.442Z);
    movida a `nodos/2-Paciente/Reagendar turno/`; actualizada la conexión
    de entrada (ahora viene de `¿Turno es futuro?`, antes de `If: ¿turno
    existe?` directo).
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); la
    query real es la simple (`WHERE dentista_id = $1 AND fecha = $2 ...`),
    sin el cruce por `consultorio_id`: nota reescrita a lo que hay en n8n y
    discrepancia anotada en el node-list.
  - 2026-09-28: corrección post-auditoría (L11b): sacada de "Comportamiento" la frase sobre el cruce por `consultorio_id` (la query real ya no lo tiene); sumado el gotcha de la comparación por `hora_inicio` exacta.
