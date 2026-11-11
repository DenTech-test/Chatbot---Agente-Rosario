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

  - Ítem de `¿Dentista compatible?` → `Revalidar slot libre` (`main`, output 0 → input 0). Desde la ronda 1 de obra social ya no viene directo del trigger; por eso los datos se leen por nombre de nodo (ver `queryReplacement`).

- **Parámetros técnicos**:

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Agendar turno').item.json.dentista_id, $('Agendar turno').item.json.fecha, $('Agendar turno').item.json.hora_inicio, $('Agendar turno').item.json.tratamiento_id] }}"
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
)
OR (($2::date + $3::time) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')) AS ocupado
```

- **Expresiones clave**:

```text
={{ [$('Agendar turno').item.json.dentista_id, $('Agendar turno').item.json.fecha, $('Agendar turno').item.json.hora_inicio, $('Agendar turno').item.json.tratamiento_id] }}
```

  - $1: dentista_id; $2: fecha; $3: hora_inicio; $4: tratamiento_id.

- **Comportamiento**:

  - Detecta turnos confirmados del dentista o de otro que comparte su consultorio, y bloqueos de agenda del propio dentista, por inicio coincidente o superposición del intervalo completo.
  - Si existe duración para el tratamiento (`$4`), exige que todo el intervalo esté cubierto por `horarios_atencion` del dentista y el día ISO de `$2::date`.
  - `range_agg(int4range(...))` une franjas contiguas o superpuestas; permite comenzar en apertura y terminar en cierre. Si cruza un corte entre franjas, excede el cierre o ese día no tiene franjas, devuelve `ocupado: true`.
  - Hora pasada: la última condición compara `$2::date + $3::time` con `now() AT TIME ZONE 'America/Argentina/Buenos_Aires'` y, si el inicio es igual o anterior al momento actual, devuelve `ocupado: true`. Cubre tanto fechas pasadas como "hoy" a una hora que ya pasó; una hora de hoy todavía futura no se rechaza.
  - Sin duración, omite la comprobación de horario; conserva las comprobaciones de turnos y bloqueos. En agendado, si no hay otro conflicto, puede llegar a `Responder tratamiento no encontrado`.

- **Salidas**:

  - Una fila `{ ocupado: boolean }`; `true` significa que no se puede reservar.
  - Sigue por `Revalidar slot libre` → `¿Slot libre?` (`main`, output 0 → input 0).

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Dentista compatible?` | `main` / 0 | `Revalidar slot libre` / 0 |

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
  - La comparación de hora pasada usa la zona fija `America/Argentina/Buenos_Aires` escrita en la consulta (no la zona de n8n ni la de Supabase); para otra clínica en otra zona hay que cambiarla a mano.
  - El cálculo de superposición con `time + interval` vuelve al inicio del día al cruzar medianoche; no modela correctamente esos intervalos.

- **Historial de cambios**:

  - 2026-08-07: Documentación inicial.
  - 2026-08-23: agregado el cruce por `consultorio_id` compartido
    (Dentista A/Dentista B).
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-23T17:03:30.179Z);
    movida a `nodos/2-Paciente/Agendar turno/`; sin cambios de contenido.
  - 2026-10-04: documentada la versión publicada (`6b7d0b29-d488-4b14-affa-fba0cdbe2172`; `updatedAt 2026-10-04T18:31:48.382Z`): superposición por duración del tratamiento, casts `date`/`time` y `queryReplacement` como lista (tema 22). Incluye bloqueos personales de agenda.
  - 2026-10-25: documentado W1 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:19.238Z`.
  - 2026-11-11: cotejado con n8n-nativo (versión `1a17130e-644e-4dce-b275-ae81dacc5f9c` "Obra social ronda 1: comprobar antes de agendar", `updatedAt` `2026-11-01T18:33:59.603Z`, publicado = borrador). Cambios: (1) 🟠 4 del plan `arreglos-auditoria-26-10`: la consulta termina en `OR (($2::date + $3::time) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')) AS ocupado` para rechazar horas ya pasadas (el cambio quedó en el borrador el 28/10 y salió publicado junto con la ronda 1 de obra social; probado el 09/11, casos 1, 1b y 2 a 2d); (2) `queryReplacement` pasó a leer `$('Agendar turno').item.json.<campo>` porque el nodo anterior ya no es el trigger; (3) su nodo anterior es ahora `¿Dentista compatible?`.
