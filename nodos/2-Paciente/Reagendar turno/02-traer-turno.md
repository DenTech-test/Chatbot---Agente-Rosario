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
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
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
  **tiene `alwaysOutputData: true`** (confirmado contra n8n, modo
  `filtered`): si el turno no existe, es de otro cliente o no está
  confirmado, la query no devuelve filas y el nodo emite igual **un ítem
  vacío** (`{}`); `If: ¿turno existe?` lo evalúa como falso y lo manda a
  `Edit Fields`. Ver "Notas / gotchas".

- **Salidas**:
  - Una fila con `id`, `fecha`, `hora_inicio`, `hora_fin`, `dentista_id`,
    `tratamiento_id`, `google_event_id`, `google_calendar_id`, `es_futuro`
    — o un ítem vacío `{}` si no matcheó nada.
  - Va a `If: ¿turno existe?` (siempre).

- **Conexiones**:
  - Nodo(s) anterior(es): `Reagendar turno` (trigger)
  - Nodo(s) siguiente(s): `If: ¿turno existe?`

- **Manejo de errores (configuración)**:
  - `retryOnFail`: `true`; `maxTries: 3`, `waitBetweenTries: 3000` ms.
  - `alwaysOutputData`: `true`.
  - `onError`: no configurado.

- **Notas / gotchas**:
  - `t.cliente_id = $2` es el filtro que garantiza que un cliente no pueda
    reagendar el turno de otro.
  - **Turno que ya no está vigente**: con `alwaysOutputData: true`, el caso
    "turno inexistente/ajeno/no confirmado" ya no deja al sub-workflow sin
    respuesta: `If: ¿turno existe?` recibe el ítem vacío y va por su rama
    false a `Edit Fields` (nodo 18). Antes (hasta el 2026-10-02) el nodo no
    emitía ítem y el paciente escuchaba "error del sistema" (tema 1 de
    `today's plan/hallazgos-documentacion.md`, ejecución 10349). Mismo
    cambio en `Cancelar turno/02-traer-turno.md`.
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
  - 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): `alwaysOutputData: true` agregado al nodo (antes: sin respuesta con 0 filas). Revisada contra n8n (updatedAt 2026-10-02T23:55:58.008Z); query sin cambios.
  - 2026-11-11: revisada contra n8n (`updatedAt` `2026-10-28T02:48:35.015Z`, versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador); query y settings sin cambios; completado el bloque de manejo de errores (reintento y `alwaysOutputData`, que ya estaban en n8n).
