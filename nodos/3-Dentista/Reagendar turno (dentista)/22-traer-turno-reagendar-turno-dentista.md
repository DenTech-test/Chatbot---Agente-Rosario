# Nodo 22: Traer turno (Reagendar turno (dentista))

- **ID en n8n**: `839cd87f-2182-4ae3-9083-f4bcd76fcbaf`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`), clon de `Traer turno` en "Reagendar turno" (`ffX2QZ5G98mx0J4U`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Traer turno
- **Grupo funcional**: Validación de autorización antes de reagendar (lado dentista)
- **Estado**: Productivo.

- **Descripción**:
  Busca el turno por `id`, exigiendo que pertenezca al `dentista_id` que lo
  pide y esté `confirmado`, trayendo también el `tratamiento_id` (necesario
  más adelante para calcular la nueva duración).

- **Rol en el sistema**:
  Mismo rol que el nodo homónimo de "Cancelar turno (dentista)": punto único
  donde se aplica la autorización por `dentista_id`.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - `{ dentista_id, turno_id, nueva_fecha, nueva_hora_inicio }`.
  - Viene de: `Reagendar turno` (trigger).

- **Parámetros técnicos**:
  - Query:
    ```sql
    SELECT t.dentista_id, t.tratamiento_id, t.google_event_id, c.google_calendar_id
    FROM turnos t
    JOIN clientes c ON c.id = t.dentista_id
    WHERE t.id = $1 AND t.dentista_id = $2 AND t.estado = 'confirmado'
    ```
  - Query Replacement: `={{[ $json.turno_id, $json.dentista_id] }}`.

- **Expresiones clave**:
  - `$json.turno_id`, `$json.dentista_id` → del trigger.

- **Comportamiento**: Si hay match, devuelve `dentista_id`, `tratamiento_id`,
  `google_event_id`, `google_calendar_id`. Si no, 0 filas.

- **Salidas**: `{ dentista_id, tratamiento_id, google_event_id, google_calendar_id }` (0 o 1 fila). Va a: `If: ¿turno existe?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Reagendar turno` (trigger).
  - Nodo(s) siguiente(s): `If: ¿turno existe?`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Único cambio real respecto al original: `t.dentista_id = $2` en vez de
    `t.cliente_id = $2` (confirmado leyendo el workflow original vía
    `n8n_get_workflow`, id `ffX2QZ5G98mx0J4U`).
  - A diferencia del "Traer turno" de "Cancelar turno (dentista)", este
    también trae `tratamiento_id` — lo necesita `Duración del tratamiento`
    más adelante en el flujo para calcular `nueva_hora_fin`.

- **Historial de cambios**:
  - 2026-08-09: nodo clonado del original con el cambio de columna de autorización.
