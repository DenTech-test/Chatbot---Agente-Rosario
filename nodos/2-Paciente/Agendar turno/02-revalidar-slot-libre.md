# Nodo 02: Revalidar slot libre

- **ID en n8n**: `b77f82a7-fd5f-4f53-a095-2c1f3a3d028a`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Revalidar slot libre
- **Grupo funcional**: Validación de disponibilidad
- **Estado**: Productivo

- **Descripción**:
  Vuelve a chequear en base de datos si el horario solicitado sigue libre,
  justo antes de confirmar el turno.

- **Rol en el sistema**:
  Evita condiciones de carrera: el cliente pudo haber consultado
  disponibilidad minutos antes (vía "Consultar disponibilidad"), pero otro
  turno pudo haberse confirmado en el medio. Sin esta revalidación se
  podría doble-reservar el mismo horario.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `dentista_id`, `fecha`, `hora_inicio` — vienen de `Agendar turno`
    (trigger).

- **Parámetros técnicos**:
  - Operation: Execute Query
  - Query:
    ```sql
    SELECT EXISTS (
      SELECT 1
      FROM turnos t
      WHERE t.fecha = $2
        AND t.estado = 'confirmado'
        AND t.hora_inicio = $3
        AND t.dentista_id IN (
          SELECT id FROM clientes c2
          WHERE c2.id = $1
             OR (c2.consultorio_id IS NOT NULL
                 AND c2.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1))
        )
    ) AS ocupado
    ```
  - Query Replacement: `={{ $json.dentista_id }},{{ $json.fecha }},{{ $json.hora_inicio }}`

- **Expresiones clave**:
  - `{{ $json.dentista_id }}`, `{{ $json.fecha }}`, `{{ $json.hora_inicio }}` → parámetros posicionales `$1`, `$2`, `$3` de la query.

- **Comportamiento**:
  Devuelve un booleano `ocupado`: `true` si ya existe un turno confirmado
  para ese dentista, fecha y hora exacta, o para otro dentista que
  comparta su `consultorio_id` (hoy: Dentista A/Dentista B); `false` si el
  slot sigue libre.

- **Salidas**:
  - `{ ocupado: boolean }`
  - Va a `¿Slot libre?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Agendar turno` (trigger)
  - Nodo(s) siguiente(s): `¿Slot libre?`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  La condición compara `hora_inicio` exacta, no rangos — si en el futuro
  se permiten turnos que empiecen en horarios no alineados a la grilla de
  slots, esta query dejaría de detectar solapamientos parciales.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
  - 2026-08-23: agregado el cruce por `consultorio_id` compartido
    (Dentista A/Dentista B).
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-23T17:03:30.179Z);
    movida a `nodos/2-Paciente/Agendar turno/`; sin cambios de contenido.
