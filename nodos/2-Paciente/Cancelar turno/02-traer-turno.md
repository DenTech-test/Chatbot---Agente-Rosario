# Nodo 02: Traer turno

- **ID en n8n**: `64c8a54b-1910-46ad-b2bb-0f6c3e2c285d`
- **Workflow / archivo**: `"Cancelar turno"` (`PG4C3sSwatVgIMjx`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Traer turno
- **Grupo funcional**: Validación de titularidad del turno
- **Estado**: Productivo

- **Descripción**:
  Busca el turno a cancelar, validando que exista, que esté `confirmado` y
  que pertenezca al cliente que pide la cancelación.

- **Rol en el sistema**:
  Es el filtro de seguridad/consistencia: evita que un cliente cancele un
  turno de otro cliente, o que se intente cancelar un turno que ya no está
  activo.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `turno_id`, `cliente_id`, `origen` — vienen de `When Executed by Another
    Workflow` (trigger).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: Execute Query
  - Query:
    ```sql
    SELECT t.id, t.dentista_id, t.google_event_id, c.google_calendar_id,
      to_char(t.fecha, 'YYYY-MM-DD') AS fecha,
      to_char(t.hora_inicio, 'HH24:MI') AS hora,
      (
        (t.fecha + t.hora_inicio) > (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')
        OR $3 = 'sistema'
        OR EXISTS (SELECT 1 FROM renegociaciones_activas r
                   WHERE r.turno_id = t.id AND r.estado = 'pendiente')
      ) AS puede_cancelar
    FROM turnos t JOIN clientes c ON c.id = t.dentista_id
    WHERE t.id = $1 AND t.cliente_id = $2 AND t.estado = 'confirmado'
    ```
  - Query Replacement: `={{ [ $json.turno_id, $json.cliente_id, $json.origen || '' ] }}`

- **Expresiones clave**:
  - `={{ [ $json.turno_id, $json.cliente_id, $json.origen || '' ] }}` → parámetros `$1` (turno_id), `$2` (cliente_id), `$3` (origen o cadena vacía).

- **Comportamiento**:
  Calcula `puede_cancelar`: inicio futuro en America/Argentina/Buenos_Aires, o `origen = sistema`, o una renegociación pendiente para ese turno. No filtra los turnos pasados fuera de la consulta: entrega el booleano al If posterior de elegibilidad.

  Hace join con `clientes` (usando `dentista_id`) y filtra por `t.id`,
  `t.cliente_id` y `estado = 'confirmado'` simultáneamente. Si el turno no
  existe, no pertenece a ese cliente, o ya no está confirmado, la query
  no devuelve filas. Este nodo **tiene `alwaysOutputData: true`**
  (confirmado contra n8n, modo `filtered`): con 0 filas emite igual **un
  ítem vacío** (`{}`), que el `If` evalúa como falso y manda a `Edit Fields`
  (mensaje "turno no encontrado" con `motivo: "turno_no_encontrado"`). Así el
  sub-workflow siempre responde. Ver "Notas / gotchas".

- **Salidas**:
  - `{ id, dentista_id, google_event_id, google_calendar_id, fecha, hora, puede_cancelar }`, o un ítem
    vacío `{}` si no matchea (por `alwaysOutputData`).
  - Va a `If` (siempre).

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow` (trigger)
  - Nodo(s) siguiente(s): `If`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  El filtro `t.cliente_id = $2` es el que garantiza que un cliente no
  pueda cancelar el turno de otro. La query agrega `t.id` a la selección
  respecto de la versión archivada (necesario para el mensaje de aviso de
  Telegram del nodo 08, que referencia `Traer turno`.`id`).
  - **Turno que ya no está vigente**: con `alwaysOutputData: true`, el caso
    "turno inexistente/ajeno/no confirmado" ya no deja al sub-workflow sin
    respuesta: el `If` (nodo 03) recibe el ítem vacío y va por su rama false
    a `Edit Fields` (nodo 09). Antes (hasta el 2026-10-02) el nodo no emitía
    ítem y el paciente escuchaba "error del sistema" (tema 1 de
    `today's plan/hallazgos-documentacion.md`, ejecución 10349).

  - **Por qué se permiten las excepciones (decisión 1)**: Vencer renegociaciones cancela precisamente turnos de renegociaciones de más de 72 h o con el horario ya pasado. Frenarlo dejaría confirmado un turno que no se atendió por un bloqueo del dentista y produciría un Telegram falso de “turno no vigente”. También debe poder cancelar el paciente que responde a la renegociación después de la hora del turno, antes del barrido horario. Un turno afectado por un bloqueo no se atendió: cancelarlo es el registro verdadero. Solo se rechaza la cancelación por cuenta propia de un turno pasado sin esas excepciones.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial (sin `t.id` en el `SELECT`).
  - Fecha no registrada: se agregó `t.id` al `SELECT`.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-15T23:20:09.302Z);
    movida a `nodos/2-Paciente/Cancelar turno/`.
  - 2026-09-24 (L5b, corrección post-auditoría): corregido el comportamiento
    con 0 filas (el nodo no emite ítem, no "ningún item" ambiguo) y
    agregado el gotcha de sub-workflow sin respuesta — ver
    `today's plan/hallazgos-documentacion.md`, tema 1.
  - 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): `alwaysOutputData: true` agregado al nodo. Con 0 filas ahora emite un ítem vacío y el `If` lo manda a `Edit Fields` (antes el sub-workflow se cortaba sin responder). Revisada contra n8n (updatedAt 2026-10-02T23:55:56.868Z); query sin cambios.

  - 2026-10-31: SQL con fecha, hora y puede_cancelar; queryReplacement incorpora origen (turnos-antes-de-salida, publicado 01/11).
  - 2026-11-10: contraste con versión publicada; Fuente: n8n-nativo.get_workflow_details; versión publicada `833959b6-5dbd-4195-a283-1fbc960082c7`; publicado = borrador; `updatedAt: 2026-10-31T23:49:47.689Z`; leído el 2026-11-10.
