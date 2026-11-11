# Nodo 05: Revalidar slot libre

- **ID en n8n**: `481c359c-657c-4162-849b-3e249fc8c351`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Revalidar slot libre
- **Grupo funcional**: Validación final antes de mover el turno
- **Estado**: Productivo.

- **Descripción**:
  Comprueba si el intervalo del nuevo horario sigue libre antes de escribir el turno. Incluye turnos confirmados del dentista y de quienes comparten su consultorio. Desde el 2026-11-09 también rechaza un horario nuevo que ya pasó.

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
    OR (($2::date + $3::time) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')) AS ocupado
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
  - No consulta `bloqueos_agenda`: esta diferencia respecto de los flujos del paciente es intencional.
  - Además, `OR (($2::date + $3::time) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires'))` marca `ocupado: true` si la nueva fecha y hora ya pasaron (o son justo ahora) en hora de {{CIUDAD}} (🟠 4, decisión 3 de `today's plan/arreglos-auditoria-26-10.md`). El `OR` va fuera del `EXISTS`: no depende de que haya turnos en esa franja.
  - Devuelve `ocupado: true` si alguna búsqueda encuentra conflicto o si la nueva hora ya pasó; `false` si no.

- **Salidas**:
  - Una fila `{ ocupado: boolean }`.
  - Va a `If: ¿Slot libre?` (output 0).

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Turno es futuro?` (output 0, rama true).
  - Nodo(s) siguiente(s): `If: ¿Slot libre?` (output 0).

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
  - `ocupado = true` significa que el slot no está libre. Desde el 2026-11-09 también significa "la hora nueva ya pasó": `If: ¿Slot libre?` lo manda a `horario no disponible` con el mismo mensaje ("Ese horario ya no está disponible"), sin distinguir el motivo.
  - La comparación contra la hora actual usa `<=` y la zona `America/Argentina/Buenos_Aires` literal en la query (Supabase corre en UTC; sin `AT TIME ZONE` un horario de hoy se juzgaría mal). Es independiente de `es_futuro`, que solo valida el turno original en `Traer turno`.
  - `alwaysOutputData` no está configurado. Esta query con `SELECT EXISTS (...) AS ocupado` devuelve siempre una fila, aun sin coincidencias; el If siguiente recibe `ocupado: false` solo si no hay conflicto y la hora no pasó (con hora ya pasada recibe `ocupado: true`).

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original "Reagendar turno" (sin cambios de lógica).
  - 2026-08-23: agregado el cruce por `consultorio_id` compartido (Dentista A/
    Dentista B), mismo cambio aplicado al original "Reagendar turno". Ver
    `Archivo/Consultorios y calendarios/planes/consultorio-compartido-bloqueo-cruzado.md`.
  - 2026-09-24 (L6): nota revisada contra n8n (updatedAt
    2026-09-16T22:54:36.622Z); renumerada de 25 a 05; corregido el nodo
    anterior real (`¿Turno es futuro?`, no `If: ¿turno existe?` directo).
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
  - 2026-10-04: documentada la versión publicada (`30b18c98-6e1c-44ea-b627-efa1131a8f07`; `updatedAt 2026-10-04T18:31:59.151Z`): superposición por duración del tratamiento, casts `date`/`time` y `queryReplacement` como lista (tema 22).
  - 2026-10-26: cotejado con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T22:53:39.593Z`.
  - 2026-11-09 (🟠 4, decisión 3 de `today's plan/arreglos-auditoria-26-10.md`): la query termina en `OR (($2::date + $3::time) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')) AS ocupado` para rechazar horas ya pasadas. Publicado el 09/11 con OK de Dueño (según el plan, versión `d2041147`); la versión publicada que lee n8n hoy es `593334e9-65c7-473a-abd6-5d3a9007091d` (única en su historial) y ya trae este cambio; cotejado con n8n-nativo, publicado = borrador, `updatedAt` `2026-11-09T19:32:34.996Z`. Resto del nodo sin cambios.
