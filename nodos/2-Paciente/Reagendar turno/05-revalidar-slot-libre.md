# Nodo 05: Revalidar slot libre

- **ID en n8n**: `9c952e5d-a4f1-4a73-a700-e901c3e05cb5`

- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)

- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)

- **Nombre visible**: Revalidar slot libre

- **Grupo funcional**: Validación de disponibilidad del nuevo horario

- **Estado**: Productivo

- **Descripción**:

  Comprueba si el intervalo del nuevo horario sigue libre antes de escribir el turno. Incluye turnos confirmados del dentista y de quienes comparten su consultorio. También revisa los bloqueos de agenda del dentista del turno y rechaza horarios que ya pasaron.

- **Rol en el sistema**:

  Revalida la disponibilidad por si se ocupó durante la conversación, antes de escribir el turno. La consulta y la escritura son operaciones separadas; esta barrera no garantiza una reserva atómica.

- **Credenciales**:

  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:

  - Ítem de `¿Turno es futuro?` → `Revalidar slot libre` (`main`, output 0 → input 0).

- **Parámetros técnicos**:

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Traer turno').item.json.dentista_id, $('Reagendar turno').item.json.nueva_fecha, $('Reagendar turno').item.json.nueva_hora_inicio, $('Reagendar turno').item.json.turno_id, $('Traer turno').item.json.tratamiento_id] }}"
  }
}
```

`query` completa:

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
)
OR (
  (SELECT duracion_minutos FROM tratamientos WHERE id = $5) IS NOT NULL
  AND NOT COALESCE((
    SELECT range_agg(int4range((extract(epoch FROM ha.hora_inicio)/60)::int,
                               (extract(epoch FROM ha.hora_fin)/60)::int))
    FROM horarios_atencion ha
    WHERE ha.dentista_id = $1
      AND ha.dia_semana = extract(isodow FROM $2::date)
  ) @> int4range(
    (extract(epoch FROM $3::time)/60)::int,
    (extract(epoch FROM $3::time)/60)::int
      + (SELECT duracion_minutos FROM tratamientos WHERE id = $5)
  ), false)
)
OR (($2::date + $3::time) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')) AS ocupado
```

- **Expresiones clave**:

```text
={{ [$('Traer turno').item.json.dentista_id, $('Reagendar turno').item.json.nueva_fecha, $('Reagendar turno').item.json.nueva_hora_inicio, $('Reagendar turno').item.json.turno_id, $('Traer turno').item.json.tratamiento_id] }}
```

  - $1: dentista_id; $2: fecha; $3: hora_inicio; $4: turno_id que se excluye; $5: tratamiento_id.

- **Comportamiento**:

  - Detecta turnos confirmados del dentista o de otro que comparte su consultorio, y bloqueos de agenda del propio dentista, por inicio coincidente o superposición del intervalo completo. Excluye el turno que se está moviendo (`t.id <> $4`).
  - Si existe duración para el tratamiento (`$5`), exige que todo el intervalo esté cubierto por `horarios_atencion` del dentista y el día ISO de `$2::date`.
  - `range_agg(int4range(...))` une franjas contiguas o superpuestas; permite comenzar en apertura y terminar en cierre. Si cruza un corte entre franjas, excede el cierre o ese día no tiene franjas, devuelve `ocupado: true`.
  - Hora pasada (agregado el 2026-11-09, 🟠 4): el último `OR` compara `$2::date + $3::time` contra la hora actual de {{CIUDAD}} (`now() AT TIME ZONE 'America/Argentina/Buenos_Aires'`); si el nuevo horario es igual o anterior a "ahora" devuelve `ocupado: true`. Se evalúa siempre, también cuando falta la duración del tratamiento.
  - Sin duración, omite la comprobación de horario; conserva las comprobaciones de turnos y bloqueos. En agendado, si no hay otro conflicto, puede llegar a `Responder tratamiento no encontrado`.

- **Salidas**:

  - Una fila `{ ocupado: boolean }`; `true` significa que no se puede reservar.
  - Sigue por `Revalidar slot libre` → `If: ¿Slot libre?` (`main`, output 0 → input 0).

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Turno es futuro?` | `main` / 0 | `Revalidar slot libre` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Revalidar slot libre` | `main` / 0 | `If: ¿Slot libre?` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: no configurado; un error detiene el workflow.
  - `retryOnFail`: `true`; `maxTries: 3`, `waitBetweenTries: 3000` ms.
  - `alwaysOutputData`: no configurado.

- **Notas / gotchas**:

  - El SELECT siempre devuelve una fila: el If siguiente corre aunque no haya coincidencias. Sin conflictos, `ocupado` solo es `false` si el horario está cubierto (o falta duración y se omite esa comprobación) y el horario nuevo es posterior a la hora actual.
  - Una hora pasada se informa con el mismo mensaje que un horario ocupado (`horario no disponible`): "Ese horario ya no está disponible".
  - Consulta y escritura son operaciones separadas: no garantizan una reserva atómica.
  - El cálculo de superposición con `time + interval` vuelve al inicio del día al cruzar medianoche; no modela correctamente esos intervalos.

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
  - 2026-10-25: documentado W3 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:36.977Z`.
  - 2026-11-11: documentado el arreglo "hora pasada" (🟠 4 de `today's plan/arreglos-auditoria-26-10.md`, publicado el 2026-11-09; versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c`, anterior `02ebaa87`; n8n `updatedAt` `2026-10-28T02:48:35.015Z`, publicado = borrador): la query termina en un `OR` nuevo (`($2::date + $3::time) <= now() AT TIME ZONE 'America/Argentina/Buenos_Aires'`) que marca `ocupado` si el horario ya pasó. El resto de la query, el `queryReplacement` y los settings, sin cambios (verificados contra n8n).
