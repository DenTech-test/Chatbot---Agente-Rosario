# Nodo 02: Revalidar slot libre

- **ID en n8n**: `b77f82a7-fd5f-4f53-a095-2c1f3a3d028a`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Revalidar slot libre
- **Grupo funcional**: Validación de disponibilidad
- **Estado**: Productivo

- **Descripción**:
  Comprueba si el intervalo solicitado sigue libre antes de escribir el turno. Incluye turnos confirmados del dentista y de quienes comparten su consultorio. También revisa los bloqueos de agenda del dentista del turno.

- **Rol en el sistema**:
  Revalida la disponibilidad por si se ocupó durante la conversación, antes de escribir el turno. La consulta y la escritura son operaciones separadas; esta barrera no garantiza una reserva atómica.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - `dentista_id`, `fecha`, `hora_inicio`, `tratamiento_id`, del trigger `Agendar turno`.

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
        AND (
          t.hora_inicio = $3::time
          OR (
            t.hora_inicio < $3::time + make_interval(mins => (SELECT duracion_minutos FROM tratamientos WHERE id = $4))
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
            b.hora_inicio < $3::time + make_interval(mins => (SELECT duracion_minutos FROM tratamientos WHERE id = $4))
            AND b.hora_fin > $3::time
          )
        )
    ) AS ocupado
    ```
  - `options.queryReplacement`:
    ```javascript
    ={{ [$json.dentista_id, $json.fecha, $json.hora_inicio, $json.tratamiento_id] }}
    ```

- **Expresiones clave**:
  - El `queryReplacement` literal de arriba entrega una lista de parámetros posicionales.
  - $1 = dentista_id; $2 = fecha; $3 = hora_inicio; $4 = tratamiento_id (del ítem actual).

- **Comportamiento**:
  - Calcula el fin solicitado como `$3::time + make_interval(mins => (SELECT duracion_minutos FROM tratamientos WHERE id = $4))`.
  - Busca turnos `confirmado` en `$2::date`, del dentista o de otro con el mismo `consultorio_id` no nulo. Hay conflicto si comienzan a la misma hora o si `t.hora_inicio < fin_nuevo AND t.hora_fin > $3::time`.
  - También busca en `bloqueos_agenda` del propio dentista y la fecha solicitada. Ocupa si `b.hora_inicio <= $3::time AND b.hora_fin > $3::time` o si el bloqueo se superpone con el intervalo completo. No cruza bloqueos de otros dentistas del consultorio.
  - Devuelve `ocupado: true` si alguna búsqueda encuentra conflicto; `false` si no.

- **Salidas**:
  - Una fila `{ ocupado: boolean }`.
  - Va a `¿Slot libre?` (output 0).

- **Conexiones**:
  - Nodo(s) anterior(es): `Agendar turno` (trigger, output 0).
  - Nodo(s) siguiente(s): `¿Slot libre?` (output 0).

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
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-23T17:03:30.179Z);
    movida a `nodos/2-Paciente/Agendar turno/`; sin cambios de contenido.
  - 2026-10-04: documentada la versión publicada (`6b7d0b29-d488-4b14-affa-fba0cdbe2172`; `updatedAt 2026-10-04T18:31:48.382Z`): superposición por duración del tratamiento, casts `date`/`time` y `queryReplacement` como lista (tema 22). Incluye bloqueos personales de agenda.
