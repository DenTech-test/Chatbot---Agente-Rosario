# Nodo 05: Revalidar slot libre

- **ID en n8n**: `9c952e5d-a4f1-4a73-a700-e901c3e05cb5`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Revalidar slot libre
- **Grupo funcional**: Validación de disponibilidad del nuevo horario
- **Estado**: Productivo

- **Descripción**:
  Comprueba si el intervalo del nuevo horario sigue libre antes de escribir el turno. Incluye turnos confirmados del dentista y de quienes comparten su consultorio. También revisa los bloqueos de agenda del dentista del turno.

- **Rol en el sistema**:
  Revalida la disponibilidad por si se ocupó durante la conversación, antes de escribir el turno. La consulta y la escritura son operaciones separadas; esta barrera no garantiza una reserva atómica.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - De `Traer turno`: `dentista_id`, `tratamiento_id`.
  - Del trigger `Reagendar turno`: `nueva_fecha`, `nueva_hora_inicio`, `turno_id`.
  - Recibe el ítem desde `¿Turno es futuro?` (output 0, rama true).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: `executeQuery` (Execute Query).
  - Query:
    ```sql
    SELECT EXISTS (
      SELECT 1
      FROM turnos t
      WHERE t.fecha = $2::date
        AND t.estado = 'confirmado'
        AND t.id <> $4
        AND (
          t.hora_inicio = $3::time
          OR (
            t.hora_inicio < $3::time + make_interval(mins => (SELECT duracion_minutos FROM tratamientos WHERE id = $5))
            AND t.hora_fin > $3::time
          )
        )
        AND t.dentista_id IN (
          SELECT id FROM clientes c2
          WHERE c2.id = $1
             OR (c2.consultorio_id IS NOT NULL
                 AND c2.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1))
        )
    )
    OR EXISTS (
      SELECT 1
      FROM bloqueos_agenda b
      WHERE b.dentista_id = $1
        AND b.fecha = $2::date
        AND (
          (b.hora_inicio <= $3::time AND b.hora_fin > $3::time)
          OR (
            b.hora_inicio < $3::time + make_interval(mins => (SELECT duracion_minutos FROM tratamientos WHERE id = $5))
            AND b.hora_fin > $3::time
          )
        )
    ) AS ocupado
    ```
  - `options.queryReplacement`:
    ```javascript
    ={{ [$('Traer turno').item.json.dentista_id, $('Reagendar turno').item.json.nueva_fecha, $('Reagendar turno').item.json.nueva_hora_inicio, $('Reagendar turno').item.json.turno_id, $('Traer turno').item.json.tratamiento_id] }}
    ```

- **Expresiones clave**:
  - El `queryReplacement` literal de arriba entrega una lista de parámetros posicionales.
  - $1 = dentista_id de `Traer turno`; $2 = nueva_fecha; $3 = nueva_hora_inicio; $4 = turno_id (los tres del trigger `Reagendar turno`); $5 = tratamiento_id de `Traer turno`.

- **Comportamiento**:
  - Calcula el fin solicitado como `$3::time + make_interval(mins => (SELECT duracion_minutos FROM tratamientos WHERE id = $5))`.
  - Busca turnos `confirmado` en `$2::date`, del dentista o de otro con el mismo `consultorio_id` no nulo. Hay conflicto si comienzan a la misma hora o si `t.hora_inicio < fin_nuevo AND t.hora_fin > $3::time`.
  - Excluye el turno que se mueve con `t.id <> $4`, para no compararlo consigo mismo.
  - También busca en `bloqueos_agenda` del propio dentista y la fecha solicitada. Ocupa si `b.hora_inicio <= $3::time AND b.hora_fin > $3::time` o si el bloqueo se superpone con el intervalo completo. No cruza bloqueos de otros dentistas del consultorio.
  - Devuelve `ocupado: true` si alguna búsqueda encuentra conflicto; `false` si no.

- **Salidas**:
  - Una fila `{ ocupado: boolean }`.
  - Va a `If: ¿Slot libre?` (output 0).

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Turno es futuro?` (output 0, rama true).
  - Nodo(s) siguiente(s): `If: ¿Slot libre?` (output 0).

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto: un error detiene el workflow; sin reintentos ni continuación configurados).

- **Notas / gotchas**:
  - Las comparaciones estrictas permiten intervalos pegados: terminar justo al inicio del otro no cuenta como superposición.
  - Si no existe el tratamiento o su duración es `NULL`, el cálculo de superposición no detecta cruces parciales. Se conserva la igualdad de hora de inicio como red. Para bloqueos, también se conserva la detección de un inicio dentro del bloqueo aunque falte la duración.
  - `time + interval` vuelve al inicio del día al cruzar medianoche; la consulta no modela correctamente esos intervalos.
  - `ocupado = true` significa que el slot no está libre.
  - `alwaysOutputData` no está configurado. Esta query con `SELECT EXISTS (...) AS ocupado` devuelve siempre una fila, aun sin coincidencias; el If siguiente recibe `ocupado: false`.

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
  - 2026-10-04: documentada la versión publicada (`7aa264b1-ee4a-4ce8-a2dd-4bdec5b639a7`; `updatedAt 2026-10-04T18:31:58.782Z`): superposición por duración del tratamiento, casts `date`/`time` y `queryReplacement` como lista (tema 22). Incluye bloqueos personales de agenda. Recuperado el cruce por consultorio compartido (tema 20).
