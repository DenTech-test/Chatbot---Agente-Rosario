# Nodo 02: Revalidar slot libre

- **ID en n8n**: `b41c177d-b459-40e8-84ff-b92521e82041`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Revalidar slot libre
- **Grupo funcional**: Validación de disponibilidad
- **Estado**: Productivo.

- **Descripción**:
  Comprueba si el intervalo solicitado sigue libre antes de escribir el turno. Incluye turnos confirmados del dentista y de quienes comparten su consultorio.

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
    OR (($2::date + $3::time) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')) AS ocupado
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
  - No consulta `bloqueos_agenda`: esta diferencia respecto de los flujos del paciente es intencional.
  - Además rechaza horas ya pasadas: `OR (($2::date + $3::time) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires'))` compara fecha y hora pedidas contra la hora actual de Argentina; si el inicio es igual o anterior a "ahora", `ocupado` sale `true` aunque no haya ningún turno.
  - Devuelve `ocupado: true` si alguna búsqueda encuentra conflicto o si la hora ya pasó; `false` si no.

- **Salidas**:
  - Una fila `{ ocupado: boolean }`.
  - Va a `¿Slot libre?` (output 0).

- **Conexiones**:
  - Nodo(s) anterior(es): `Agendar turno` (trigger, output 0).
  - Nodo(s) siguiente(s): `¿Slot libre?` (output 0).

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: `true`.
  - `maxTries`: `3`.
  - `waitBetweenTries`: `3000`.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**:
  - Las comparaciones estrictas permiten intervalos pegados: terminar justo al inicio del otro no cuenta como superposición.
  - Si no existe el tratamiento o su duración es `NULL`, el cálculo de superposición no detecta cruces parciales. Se conserva la igualdad de hora de inicio como red.
  - `time + interval` vuelve al inicio del día al cruzar medianoche; la consulta no modela correctamente esos intervalos.
  - `ocupado = true` significa que el slot no está libre (turno superpuesto u hora ya pasada). Para quien llama, ambos casos son el mismo rechazo: `Responder no dispobible` ("Ese horario ya no está disponible").
  - La zona horaria de la comparación está fija en el SQL (`America/Argentina/Buenos_Aires`), no sale de un parámetro ni de la clínica. `now() AT TIME ZONE ...` da la hora local de Argentina sin zona, y `$2::date + $3::time` también es hora local sin zona.
  - `alwaysOutputData` no está configurado. Esta query con `SELECT EXISTS (...) AS ocupado` devuelve siempre una fila, aun sin coincidencias; el If siguiente recibe `ocupado: false` solo si no hay conflicto y la hora no pasó (con hora ya pasada recibe `ocupado: true`).

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original "Agendar turno".
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-04: documentada la versión publicada (`c859501a-cf2c-415d-baa1-de091fd7e57c`; `updatedAt 2026-10-04T18:31:58.434Z`): superposición por duración del tratamiento, casts `date`/`time` y `queryReplacement` como lista (tema 22).
  - 2026-10-26: cotejado con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-26T23:27:52.226Z`.
  - 2026-11-09: arreglo "hora pasada" (🟠 3 y 4 de `today's plan/arreglos-auditoria-26-10.md`, decisión 3, OK de Dueño): la query termina en `OR (($2::date + $3::time) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')) AS ocupado` para rechazar horas ya pasadas. Documentado contra n8n-nativo; publicado = borrador; versión `1df35715-1a30-4dc1-86bf-2c4855506673`, `updatedAt` `2026-11-09T19:32:33.724Z`.
