# Nodo 10: Actualizar turno

- **ID en n8n**: `f6361692-5cbe-4f7e-91c2-a369b40a5ce4`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Actualizar turno
- **Grupo funcional**: Cálculo y persistencia del nuevo horario
- **Estado**: Productivo

- **Descripción**:
  Actualiza el turno existente en la tabla `turnos` con la nueva fecha y
  horario.

- **Rol en el sistema**:
  Persiste el reagendamiento en base de datos, manteniendo el mismo `id`
  de turno (no crea uno nuevo, a diferencia de "Agendar turno" que sí
  inserta).

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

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
  `tratamiento_id`, `google_event_id`.

- **Salidas**:
  - Confirmación del update.
  - Va a `Call 'Sincronizar turno con Calendar'`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Calcular nueva_hora_fin`
  - Nodo(s) siguiente(s): `Call 'Sincronizar turno con Calendar'`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n). **No completa `modificado_por`**
  (pendiente de `today's plan/historial-de-turnos.md`, paso 4 — el valor
  esperado para este workflow sería `paciente`).

- **Notas / gotchas**:
  El update sucede antes de confirmar que Google Calendar aceptó el
  cambio (`Call 'Sincronizar turno con Calendar'` corre después). Si la
  sincronización fallara, el flujo ahora sí compensa: `Revertir turno a
  horario anterior` (nodo 15) vuelve a poner `fecha`/`hora_inicio`/
  `hora_fin` originales — a diferencia de la versión archivada, que no
  tenía ese mecanismo de reversión.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial (conectaba directo a `Actualizar
    evento`, HTTP Request contra Google Calendar).
  - Fecha no registrada: reemplazado el HTTP Request directo por la
    llamada al sub-workflow "Sincronizar turno con Calendar", con
    reversión ante fallo.
  - 2026-09-24: Nota reescrita contra n8n (updatedAt 2026-08-16T21:06:56.442Z);
    movida a `nodos/2-Paciente/Reagendar turno/`.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios.
