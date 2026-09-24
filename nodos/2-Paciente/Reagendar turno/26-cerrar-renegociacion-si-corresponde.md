# Nodo 26: Cerrar renegociación si corresponde

- **ID en n8n**: `5a3ce20a-8300-4f6b-b496-edb0cbd8ca12`
- **Workflow / archivo**: "Reagendar turno" (`ffX2QZ5G98mx0J4U`, patient-facing).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, `executeQuery`)
- **Nombre visible**: Cerrar renegociación si corresponde
- **Grupo funcional**: Auto-resolución de renegociación (Fase 3)
- **Estado**: Productivo, probado en producción el 2026-08-11 (fila `renegociaciones_activas.id=12` confirmada en `resuelta`).

- **Descripción**:
  Marca como `resuelta` cualquier renegociación `pendiente` del turno que se acaba de reagendar — nodo final nuevo de "Reagendar turno", después de `Actualizar evento`.

- **Rol en el sistema**:
  Cierra el círculo de la Fase 3 (decisión 6 del plan) de forma determinística, sin depender de que el `AI Agent` de "Renegociación de turno" se acuerde de llamar una tool aparte para cerrar la negociación. De paso, cubre gratis el caso de que el paciente reagende ese turno por su cuenta (fuera de la negociación) antes de que esta se cierre del otro lado.

- **Credenciales**: `Postgres account` (Postgres).

- **Entradas**: ítem de `Actualizar evento` (turno ya actualizado en Supabase y Google Calendar).

- **Parámetros técnicos**:
  - Operation: `executeQuery`.
  - Query:
    ```sql
    UPDATE renegociaciones_activas
    SET estado = 'resuelta', updated_at = now()
    WHERE turno_id = $1 AND estado = 'pendiente'
    ```
  - Query Replacement: `={{ [$('Reagendar turno').item.json.turno_id] }}`

- **Expresiones clave**:
  - `$('Reagendar turno').item.json.turno_id` → toma el `turno_id` directo del trigger de este mismo workflow, no del resultado de `Actualizar turno`.

- **Comportamiento**: Si no hay ninguna fila `pendiente` para ese `turno_id` (caso normal: paciente reagendando por su cuenta sin ninguna renegociación en curso), el `UPDATE` no afecta ninguna fila y no pasa nada más — condición incluida en el propio `WHERE`, sin necesidad de un `If` previo.

- **Salidas**: N/A (no se consume, nodo final del workflow).

- **Conexiones**:
  - Nodo(s) anterior(es): `Actualizar evento`.
  - Nodo(s) siguiente(s): ninguno — nodo final de "Reagendar turno".

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Corre **siempre** que se reagenda un turno por este workflow, sin importar si vino de un paciente reagendando directo o del `AI Agent` de "Renegociación de turno" (vía `Call 'Reagendar turno'`, nodo 15) — el `WHERE estado = 'pendiente'` es lo que hace que el efecto sea nulo cuando no corresponde.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 6 del plan), `n8n_validate_workflow`: 0 errores, 0 warnings.
  - 2026-08-11: confirmado en producción — `renegociaciones_activas.id=12` pasó a `estado='resuelta'` tras el reagendo real del turno `38` (verificado por SQL directo en Supabase).
