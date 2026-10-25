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

  - Ítem de `Agendar turno` → `Revalidar slot libre` (`main`, output 0 → input 0).

- **Parámetros técnicos**:

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$json.dentista_id, $json.fecha, $json.hora_inicio, $json.tratamiento_id] }}"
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
)
OR (
  (SELECT duracion_minutos FROM tratamientos WHERE id = $4) IS NOT NULL
  AND NOT COALESCE((
    SELECT range_agg(int4range((extract(epoch FROM ha.hora_inicio)/60)::int,
                               (extract(epoch FROM ha.hora_fin)/60)::int))
    FROM horarios_atencion ha
    WHERE ha.dentista_id = $1
      AND ha.dia_semana = extract(isodow FROM $2::date)
  ) @> int4range(
    (extract(epoch FROM $3::time)/60)::int,
    (extract(epoch FROM $3::time)/60)::int
      + (SELECT duracion_minutos FROM tratamientos WHERE id = $4)
  ), false)
) AS ocupado
```

- **Expresiones clave**:

```text
={{ [$json.dentista_id, $json.fecha, $json.hora_inicio, $json.tratamiento_id] }}
```

  - $1: dentista_id; $2: fecha; $3: hora_inicio; $4: tratamiento_id.

- **Comportamiento**:

  - Detecta turnos confirmados del dentista o de otro que comparte su consultorio, y bloqueos de agenda del propio dentista, por inicio coincidente o superposición del intervalo completo.
  - Si existe duración para el tratamiento (`$4`), exige que todo el intervalo esté cubierto por `horarios_atencion` del dentista y el día ISO de `$2::date`.
  - `range_agg(int4range(...))` une franjas contiguas o superpuestas; permite comenzar en apertura y terminar en cierre. Si cruza un corte entre franjas, excede el cierre o ese día no tiene franjas, devuelve `ocupado: true`.
  - Sin duración, omite la comprobación de horario; conserva las comprobaciones de turnos y bloqueos. En agendado, si no hay otro conflicto, puede llegar a `Responder tratamiento no encontrado`.

- **Salidas**:

  - Una fila `{ ocupado: boolean }`; `true` significa que no se puede reservar.
  - Sigue por `Revalidar slot libre` → `¿Slot libre?` (`main`, output 0 → input 0).

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Agendar turno` | `main` / 0 | `Revalidar slot libre` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Revalidar slot libre` | `main` / 0 | `¿Slot libre?` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: no configurado; un error detiene el workflow.
  - `retryOnFail`: `true`; `maxTries: 3`, `waitBetweenTries: 3000` ms.
  - `alwaysOutputData`: no configurado.

- **Notas / gotchas**:

  - El SELECT siempre devuelve una fila: el If siguiente corre aunque no haya coincidencias. Sin conflictos, `ocupado` solo es `false` si el horario está cubierto (o falta duración y se omite esa comprobación).
  - Consulta y escritura son operaciones separadas: no garantizan una reserva atómica.
  - El cálculo de superposición con `time + interval` vuelve al inicio del día al cruzar medianoche; no modela correctamente esos intervalos.

- **Historial de cambios**:

  - 2026-08-07: Documentación inicial.
  - 2026-08-23: agregado el cruce por `consultorio_id` compartido
    (Dentista A/Dentista B).
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-23T17:03:30.179Z);
    movida a `nodos/2-Paciente/Agendar turno/`; sin cambios de contenido.
  - 2026-10-04: documentada la versión publicada (`6b7d0b29-d488-4b14-affa-fba0cdbe2172`; `updatedAt 2026-10-04T18:31:48.382Z`): superposición por duración del tratamiento, casts `date`/`time` y `queryReplacement` como lista (tema 22). Incluye bloqueos personales de agenda.
  - 2026-10-25: documentado W1 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:19.238Z`.
