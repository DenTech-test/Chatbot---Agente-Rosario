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
  dentista, o de otro dentista que comparta su consultorio físico.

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
      FROM turnos t
      WHERE t.fecha = $2
        AND t.estado = 'confirmado'
        AND t.hora_inicio = $3
        AND t.id <> $4
        AND t.dentista_id IN (
          SELECT id FROM clientes c2
          WHERE c2.id = $1
             OR (c2.consultorio_id IS NOT NULL
                 AND c2.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1))
        )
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
  mismo". El cruce por `consultorio_id` hace que también choque contra un
  turno confirmado de un compañero de consultorio (hoy: Dentista A/
  Dentista B).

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

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
  - 2026-08-23: agregado el cruce por `consultorio_id` compartido
    (Dentista A/Dentista B).
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-16T21:06:56.442Z);
    movida a `nodos/2-Paciente/Reagendar turno/`; actualizada la conexión
    de entrada (ahora viene de `¿Turno es futuro?`, antes de `If: ¿turno
    existe?` directo).
