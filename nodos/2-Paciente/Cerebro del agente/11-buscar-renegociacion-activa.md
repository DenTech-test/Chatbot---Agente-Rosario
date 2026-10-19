# Nodo 11: Buscar renegociación activa

- **ID en n8n**: `f7927d5c-5e4e-4b97-a64b-2206d5dd55dd`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, `executeQuery`)
- **Nombre visible**: Buscar renegociación activa
- **Grupo funcional**: Enrutamiento cliente/renegociación (Fase 3)
- **Estado**: Productivo, probado en producción el 2026-08-11.

- **Descripción**:
  Chequea si el paciente que acaba de escribir tiene una renegociación de turno pendiente, para desviar el mensaje a "Renegociación de turno" en vez del `AI Agent` normal de pacientes.

- **Rol en el sistema**:
  Es la consulta que reemplaza confiar en la memoria del LLM (decisión 2 del
  plan original de Fase 3) — se ejecuta antes de rutear cada mensaje entrante
  de un paciente, insertada en la rama `FALSE` de `If: ¿es dentista?`, antes
  de `If: ¿tiene renegociación activa?`. Desde
  `today's plan/renegociacion-vencida.md` (Parte B) trae también las filas
  `vencida` recientes, para que el Cerebro pueda avisarle al paciente que su
  reprogramación venció.

- **Credenciales**: `Postgres account` (`BxgCJtUlvqAcshZQ`).

- **Entradas**: ítem de `If: ¿es dentista?` (rama false); lee `clienteId` de `Preparar entrada`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: `executeQuery`.
  - `alwaysOutputData: true` — para que el `If` siguiente siempre reciba un ítem, aunque la query no devuelva filas (mismo patrón que `Buscar cliente por telefono`).
  - Query:
    ```sql
    SELECT r.id, r.turno_id, r.dentista_id, t.tratamiento_id,
           r.estado, r.motivo,
           t.fecha, t.hora_inicio,
           to_char(t.fecha, 'YYYY-MM-DD') AS turno_fecha,
           t.hora_inicio                  AS turno_hora,
           den.nombre                     AS dentista_nombre
    FROM renegociaciones_activas r
    JOIN turnos   t   ON t.id  = r.turno_id
    JOIN clientes den ON den.id = r.dentista_id
    WHERE r.cliente_id = $1
      AND (
            r.estado = 'pendiente'
         OR (r.estado = 'vencida' AND r.updated_at > now() - interval '7 days')
      )
    ORDER BY r.created_at DESC
    LIMIT 1
    ```
  - Query Replacement: `={{ [$('Preparar entrada').item.json.clienteId] }}`

- **Expresiones clave**:
  - `$('Preparar entrada').item.json.clienteId` → mismo campo que ya usan el resto de las tools de pacientes para identificar al cliente.

- **Comportamiento**: Devuelve 0 o 1 fila — si el paciente tiene más de una
  renegociación `pendiente` (no debería pasar, hay un índice único parcial
  que lo evita), toma la más reciente. También puede devolver una fila
  `vencida` de los últimos 7 días (para el aviso de reprogramación vencida),
  o ninguna fila si no hay nada relevante.

- **Salidas**: `{ id, turno_id, dentista_id, tratamiento_id, estado, motivo,
  fecha, hora_inicio, turno_fecha, turno_hora, dentista_nombre }` si hay
  renegociación `pendiente` o `vencida` reciente, o ítem vacío `{}` (por
  `alwaysOutputData`) si no.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿es dentista?` (rama false).
  - Nodo(s) siguiente(s): `If: ¿tiene renegociación activa?`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - El JOIN contra `turnos` (para traer `tratamiento_id`) se agregó porque
    "Renegociación de turno" necesita ese dato para poder llamar a
    "Consultar disponibilidad" sin inventarlo.
  - La condición `r.estado = 'pendiente' OR (r.estado = 'vencida' AND
    r.updated_at > now() - interval '7 days')` no está pasada por hora de
    {{CIUDAD}} (usa `now()` de Postgres, UTC) — ver
    `Archivo/Reagendar turno/planes/2026-09-28.md`. Con una ventana de 7 días el corrimiento
    de huso horario (unas horas) no cambia el resultado en la práctica, pero
    queda anotado por el patrón general del proyecto.
  - `en_espera_primera_respuesta` ya no se selecciona en esta query (se
    quitó en `ruteo-renegociacion-multiturno.md`, 2026-09-10) — la columna
    sigue existiendo en la tabla pero quedó vestigial, sin lectores.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 5 del plan de Fase 3), `n8n_validate_workflow`: 0 errores.
  - 2026-09-08 (`today's plan/renegociacion-vencida.md` Parte B +
    `today's plan/fix-enrutamiento-renegociacion.md`): query combinada —
    trae también `estado`, `motivo`, alias `turno_fecha`/`turno_hora`,
    `dentista_nombre`, y el `WHERE` se amplía a filas `vencida` recientes.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-10T02:21:58.090Z);
    query y salidas actualizadas a la versión real (la nota anterior solo
    reflejaba la versión de 2026-08-11), renumerada de 23 a 11 según el
    orden real del flujo.
