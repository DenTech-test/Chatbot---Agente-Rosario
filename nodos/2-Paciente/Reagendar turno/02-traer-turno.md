# Nodo 02: Traer turno

- **ID en n8n**: `af16a2ed-83f0-4a35-bb77-ba8c78c33a9c`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Traer turno
- **Grupo funcional**: Validación de titularidad del turno
- **Estado**: Productivo

- **Descripción**:
  Busca el turno a reagendar, validando que exista, esté confirmado y
  pertenezca al cliente que pide el cambio. Trae también los datos
  necesarios para revalidar el nuevo horario, calcular si el turno ya pasó
  y, si hace falta revertir, volver al horario anterior.

- **Rol en el sistema**:
  Es el filtro de seguridad y de datos: sin esta validación, cualquier
  cliente podría reagendar el turno de otro pasando cualquier `turno_id`.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `turno_id`, `cliente_id` (desde el trigger).

- **Parámetros técnicos**:
  - Operation: Execute Query
  - Query:
    ```sql
    SELECT t.id, t.fecha, t.hora_inicio, t.hora_fin, t.dentista_id, t.tratamiento_id, t.google_event_id, c.google_calendar_id,
      (t.fecha + t.hora_inicio) > (now() AT TIME ZONE 'America/Argentina/Buenos_Aires') AS es_futuro
    FROM turnos t JOIN clientes c ON c.id = t.dentista_id
    WHERE t.id = $1 AND t.cliente_id = $2 AND t.estado = 'confirmado'
    ```
  - Query Replacement: `={{[ $json.turno_id, $json.cliente_id] }}`

- **Expresiones clave**:
  - `{{[ $json.turno_id, $json.cliente_id] }}` → parámetros posicionales
    `$1`/`$2`.

- **Comportamiento**:
  Filtra por `id`, `cliente_id` (titularidad) y `estado = 'confirmado'`. El
  join contra `clientes c ON c.id = t.dentista_id` trae el
  `google_calendar_id` del dentista dueño del turno. También calcula
  `es_futuro` comparando `fecha + hora_inicio` contra la hora actual de
  {{CIUDAD}}. Este nodo
  **no tiene `alwaysOutputData`** (confirmado contra n8n, modo `filtered`):
  si el turno no existe, es de otro cliente o no está confirmado, la query
  no devuelve ninguna fila y **el nodo no emite ningún ítem** — no es que
  `If: ¿turno existe?` reciba un ítem con `dentista_id` vacío para evaluar,
  directamente no corre, y el sub-workflow entero se corta acá sin devolver
  nada. Ver "Notas / gotchas".

- **Salidas**:
  - Una fila con `id`, `fecha`, `hora_inicio`, `hora_fin`, `dentista_id`,
    `tratamiento_id`, `google_event_id`, `google_calendar_id`, `es_futuro`
    — o **ningún ítem** si no matcheó nada (sin `alwaysOutputData`, 0 filas
    de Postgres = 0 ítems de salida, no un ítem vacío).
  - Va a `If: ¿turno existe?` (cuando hay ítem).

- **Conexiones**:
  - Nodo(s) anterior(es): `Reagendar turno` (trigger)
  - Nodo(s) siguiente(s): `If: ¿turno existe?`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  - `t.cliente_id = $2` es el filtro que garantiza que un cliente no pueda
    reagendar el turno de otro.
  - **Patrón de "sub-workflow sin respuesta" (turno inexistente/ajeno/no
    confirmado)**: sin `alwaysOutputData`, cuando la query no matchea, el
    workflow se corta acá — `If: ¿turno existe?` no llega a correr — y
    "Reagendar turno" no devuelve nada al que lo llamó. Si quien invoca es
    el `AI Agent` del Cerebro, recibe "The workflow did not return a
    response" y el paciente termina escuchando "error del sistema" en vez
    de "no encontré ese turno". Mismo patrón ya conocido en el proyecto
    (ver `Cancelar turno/02-traer-turno.md`, mismo bug). Fix pendiente
    (patrón estándar: `alwaysOutputData` + rama explícita de "turno no
    encontrado") — ver `today's plan/hallazgos-documentacion.md`, tema 1.
  - **Zona horaria**: Supabase corre en UTC (3 horas adelante de
    {{CIUDAD}}), por eso "ahora" va con `AT TIME ZONE
    'America/Argentina/Buenos_Aires'`. Con `now()` solo, un turno de hoy
    que todavía no pasó aparecía como "ya pasó" hasta 3 horas antes de su
    horario real (corregido el 2026-09-26, plan archivado en
    `Archivo/Reagendar turno/planes/2026-09-28.md`).
  - La query trae más campos que los que usaba la versión archivada
    (`Archivo/Reagendar turno/nodes/02-traer-turno.md`): antes no traía
    `id`, `fecha`, `hora_inicio` ni `hora_fin` del propio turno — estos se
    agregaron para poder calcular `es_futuro` y para poder revertir el
    turno a su horario anterior si falla la sincronización (nodos 15-16).

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial (query sin `id`/`fecha`/`hora_inicio`/`hora_fin`/`es_futuro`).
  - Fecha no registrada (antes de 2026-08-16): se agregaron esos campos
    para soportar la validación "¿turno es futuro?" y la reversión ante
    fallo de sync.
  - 2026-09-24: Nota reescrita contra n8n (updatedAt 2026-08-16T21:06:56.442Z);
    movida a `nodos/2-Paciente/Reagendar turno/`.
  - 2026-09-26: `es_futuro` compara contra la hora de {{CIUDAD}} (`AT TIME
    ZONE`), no contra `now()` en UTC. Publicado y probado por WhatsApp.
  - 2026-09-24 (L5b, corrección post-auditoría): corregido el comportamiento
    con 0 filas (el nodo no emite ítem, no "emite uno con `dentista_id`
    vacío") y agregado el gotcha de sub-workflow sin respuesta — ver
    `today's plan/hallazgos-documentacion.md`, tema 1.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios; la query ya traía el `AT TIME ZONE` (cambio del 2026-09-26, ya descrito arriba).
