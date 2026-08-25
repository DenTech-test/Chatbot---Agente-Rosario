# Nodo 10: Actualizar turno

- **ID en n8n**: `f6361692-5cbe-4f7e-91c2-a369b40a5ce4`
- **Workflow / archivo**: `Reagendar turno`
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Actualizar turno
- **Grupo funcional**: cálculo y persistencia del nuevo horario
- **Estado**: Productivo

- **Descripción**:
  Actualiza el turno existente en la tabla `turnos` con la nueva fecha y
  horario.

- **Rol en el sistema**:
  Persiste el reagendamiento en base de datos, manteniendo el mismo `id` de
  turno (no crea uno nuevo, a diferencia de "Agendar turno" que sí inserta).

- **Credenciales**:
  - Postgres: `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `turno_id` (del trigger), `nueva_fecha` (del trigger),
    `nueva_hora_inicio`/`nueva_hora_fin` (de `Calcular nueva_hora_fin`).

- **Parámetros técnicos**:
  - Operation: Update
  - Table: `turnos` (schema `public`)
  - Matching column: `id`
  - Columnas a actualizar:
    - `id` = `{{ $('Reagendar turno').item.json.turno_id }}`
    - `hora_inicio` = `{{ $json.nueva_hora_inicio }}`
    - `fecha` = `{{ $('Reagendar turno').item.json.nueva_fecha }}`
    - `hora_fin` = `{{ $json.nueva_hora_fin }}`

- **Expresiones clave**:
  - `{{ $('Reagendar turno').item.json.turno_id }}` → matching column `id`.
  - `{{ $json.nueva_hora_inicio }}` / `{{ $json.nueva_hora_fin }}` → de
    `Calcular nueva_hora_fin`.
  - `{{ $('Reagendar turno').item.json.nueva_fecha }}` → del trigger.

- **Comportamiento**:
  Update sobre la fila con `id = turno_id`, tocando solo `fecha`,
  `hora_inicio`, `hora_fin`. No toca `estado`, `cliente_id`, `dentista_id`,
  `tratamiento_id`, `google_event_id` — quedan igual que antes.

- **Salidas**:
  - Confirmación del update.
  - Va a `Actualizar evento`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Calcular nueva_hora_fin`
  - Nodo(s) siguiente(s): `Actualizar evento`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  El update sucede antes de confirmar que Google Calendar aceptó el cambio
  (`Actualizar evento` corre después). Si el PATCH a Google Calendar
  fallara, el turno ya habría quedado actualizado en la base de datos pero
  desincronizado del evento real — no hay rollback ni compensación
  explícita para ese caso.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
