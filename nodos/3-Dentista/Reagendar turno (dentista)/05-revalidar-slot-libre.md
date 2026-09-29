# Nodo 05: Revalidar slot libre

- **ID en n8n**: `481c359c-657c-4162-849b-3e249fc8c351`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Revalidar slot libre
- **Grupo funcional**: Validación final antes de mover el turno
- **Estado**: Productivo.

- **Descripción**:
  Chequea, justo antes de escribir el cambio, si ya existe otro turno
  confirmado del mismo dentista en la fecha/hora nueva pedida (excluyendo el
  propio turno que se está moviendo).

- **Rol en el sistema**:
  Es una segunda validación de disponibilidad, más estricta que la que ya
  hizo el `AI Agent` vía `Call 'Consultar disponibilidad'` — cubre el caso
  de que el horario se haya ocupado justo en el tiempo que duró la
  conversación (misma idea de "revalidar antes de escribir" que ya usa
  "Agendar turno").

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - `{ ..., dentista_id, tratamiento_id, google_event_id, google_calendar_id }` (de `Traer turno`, vía `If: ¿turno existe?` → `¿Turno es futuro?`).
  - Viene de: `¿Turno es futuro?` (rama true).

- **Parámetros técnicos**:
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
  - Query Replacement: `={{ [$('Traer turno').item.json.dentista_id, $('Reagendar turno').item.json.nueva_fecha, $('Reagendar turno').item.json.nueva_hora_inicio, $('Reagendar turno').item.json.turno_id] }}`.

- **Expresiones clave**:
  - `$('Traer turno').item.json.dentista_id` → el `dentista_id` real del
    turno (no el parámetro de autorización, aunque en la práctica coinciden).
  - `$('Reagendar turno').item.json...` → referencia directa al trigger para
    `nueva_fecha`/`nueva_hora_inicio`/`turno_id`, no al ítem actual.
  - `id <> $4` → excluye el propio turno de la búsqueda, para no chocar
    contra sí mismo si la fecha/hora nueva coincide con la vieja.
  - `t.dentista_id IN (...)` → cruza también contra turnos confirmados de
    otro dentista que comparta `consultorio_id` (hoy: Dentista A/Dentista B).

- **Comportamiento**: Devuelve `{ ocupado: true/false }`.

- **Salidas**: `{ ocupado: boolean }`. Va a: `If: ¿Slot libre?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Turno es futuro?` (rama true).
  - Nodo(s) siguiente(s): `If: ¿Slot libre?`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Nombre del campo de salida es `ocupado`, pero el `If` siguiente se llama
    "¿Slot libre?" — leer con cuidado: `ocupado = true` significa que el
    slot **no** está libre.

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original "Reagendar turno" (sin cambios de lógica).
  - 2026-08-23: agregado el cruce por `consultorio_id` compartido (Dentista A/
    Dentista B), mismo cambio aplicado al original "Reagendar turno". Ver
    `Archivo/Consultorios y calendarios/planes/consultorio-compartido-bloqueo-cruzado.md`.
  - 2026-09-24 (L6): nota revisada contra n8n (updatedAt
    2026-09-16T22:54:36.622Z); renumerada de 25 a 05; corregido el nodo
    anterior real (`¿Turno es futuro?`, no `If: ¿turno existe?` directo).
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
