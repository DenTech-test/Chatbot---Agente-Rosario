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
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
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

- **Comportamiento**: Devuelve una fila con el turno completo. Con 0 filas, `alwaysOutputData: true`
  emite `{}`; `¿Turno encontrado?` deriva a `Marcar turno no encontrado`.

- **Salidas**: `{ id, estado, fecha, hora_inicio, hora_fin, google_event_id,
  tratamiento_id, cliente_id, google_calendar_id }`, o `{}` si no hay coincidencia.
  Va a `¿Turno encontrado?` (Output 0).

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow` (Output 0).
  - Nodo(s) siguiente(s): `¿Turno encontrado?` (Output 0).

- **Manejo de errores (configuración)**: `alwaysOutputData: true`; sin `onError` ni reintentos.
  Un error SQL detiene el workflow; 0 filas activa la respuesta de turno no encontrado.

- **Notas / gotchas**:
  - `to_char(t.fecha, 'YYYY-MM-DD')` entrega la fecha como string para los nodos de Calendar.
  - El INNER JOIN exige que exista la fila del dentista en `clientes`.
    No filtra por `google_calendar_id`: un calendario NULL no elimina la fila.
  - Con 0 filas no se llama a Google Calendar; la respuesta es
    `{ sync_exitosa: false, motivo: "turno_no_encontrado" }`.

- **Historial de cambios**:
  - Fecha exacta no registrada en el proyecto (workflow creado 2026-08-14):
    documentación inicial.
  - 2026-09-24: nota creada por primera vez en
    `nodos/6-Calendar/Sincronizar turno con Calendar/` (L4), verificada
    contra n8n (updatedAt 2026-09-06T20:49:08.954Z).
  - 2026-10-06 (tanda 1): Salida vacía protegida con `alwaysOutputData` y guarda `¿Turno encontrado?`. Verificado contra la versión publicada
    `34736c88-4847-4c4e-8d81-5c52860ab4d7` (updatedAt 2026-10-06T22:18:22.282Z).
