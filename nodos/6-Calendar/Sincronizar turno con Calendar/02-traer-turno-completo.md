# Nodo 02: Traer turno completo

- **ID en n8n**: `8d77a52f-b4d2-46ef-8f5e-a966a3a34d8f`
- **Workflow / archivo**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Traer turno completo
- **Grupo funcional**: sincronización con Google Calendar
- **Estado**: Productivo

- **Descripción**:
  Trae del turno pedido todo lo que hace falta para decidir qué operación
  de Calendar corresponde y para armar el evento: estado, fecha/horario,
  `google_event_id` actual (si tiene), y el `google_calendar_id` del
  dentista dueño del turno (vía `JOIN` a `clientes`).

- **Rol en el sistema**:
  Es la única lectura de la base que hace este sub-workflow — todos los
  nodos siguientes referencian sus datos por nombre de nodo
  (`$('Traer turno completo')...`) en vez de propagarlos por `main`.
  Volver a leer el turno acá (en vez de confiar en lo que mandó el
  llamador) evita que una condición de carrera entre el momento en que el
  llamador escribió el turno y el momento en que este sub-workflow corre
  deje desincronizado el evento de Calendar.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ turno_id }`. Viene de: `When Executed by Another
  Workflow`.

- **Parámetros técnicos**:
  - Operation: Execute Query.
  - Query:
    ```sql
    SELECT t.id, t.estado, to_char(t.fecha, 'YYYY-MM-DD') AS fecha, t.hora_inicio, t.hora_fin, t.google_event_id,
           t.tratamiento_id, t.cliente_id, c.google_calendar_id
    FROM turnos t
    JOIN clientes c ON c.id = t.dentista_id
    WHERE t.id = $1
    ```
  - Query Replacement: `={{ [$json.turno_id] }}`.

- **Expresiones clave**:
  - `$json.turno_id` → parámetro posicional `$1`.

- **Comportamiento**: devuelve una fila con el turno completo. Si
  `turno_id` no existe, no devuelve filas (sin manejo explícito de ese
  caso — ver "Notas / gotchas").

- **Salidas**: `{ id, estado, fecha, hora_inicio, hora_fin,
  google_event_id, tratamiento_id, cliente_id, google_calendar_id }`. Va a:
  `¿estado = 'cancelado'?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow`.
  - Nodo(s) siguiente(s): `¿estado = 'cancelado'?`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - `to_char(t.fecha, 'YYYY-MM-DD')` normaliza `fecha` a string antes de que
    los nodos siguientes hagan `.slice(0,10)` sobre ella (`Actualizar
    evento`, `Crear turno en Google Calendar1`) — evita depender del
    formato que devuelva el driver de Postgres para una columna `date`.
  - El `JOIN` a `clientes` asume que `dentista_id` siempre matchea una fila
    de `clientes` con `google_calendar_id` cargado — si un dentista no
    tiene calendario asignado, la fila del turno directamente no aparece
    (INNER JOIN, no LEFT JOIN).
  - Si `turno_id` no existe (0 filas), el nodo siguiente (`¿estado =
    'cancelado'?`) evalúa `{{ $json.estado }}` sobre un ítem vacío — no hay
    guarda explícita para ese caso (⚠️ a confirmar con Dueño, ver "A
    confirmar" del node-list).

- **Historial de cambios**:
  - Fecha exacta no registrada en el proyecto (workflow creado 2026-08-14):
    documentación inicial.
  - 2026-09-24: nota creada por primera vez en
    `nodos/6-Calendar/Sincronizar turno con Calendar/` (L4), verificada
    contra n8n (updatedAt 2026-09-06T20:49:08.954Z).
