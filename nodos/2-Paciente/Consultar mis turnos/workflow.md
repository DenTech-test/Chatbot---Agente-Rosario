# Workflow: Consultar mis turnos

- **ID del workflow**: `SuvpnwCy2yUryDpF`
- **Grupo**: `2-Paciente`
- **Estado**: Productivo
- **`updatedAt` documentado**: 2026-10-16T16:27:19.878Z

## Propósito

Lista los próximos turnos confirmados de un paciente. Es el sub-workflow
más simple de los cinco conectados al Cerebro: trigger + una query + un
nodo Code que agrega el día de la semana. Si
no existiera, el Cerebro tendría que armar la consulta SQL él mismo cada
vez que un paciente pregunta "¿qué turnos tengo?".

## Quién lo llama

| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|
| Cerebro del agente (`5ap95dap1xBGUVTw`) | `Call 'Consultar mis turnos'` | toolWorkflow |

## Entrada (trigger)

- `cliente_id` (number) — id del paciente que pregunta.
- Lo llama un AI Agent (Cerebro del agente) como tool; la descripción de
  la tool y el `$fromAI(...)` exacto están documentados en
  `nodos/2-Paciente/Cerebro del agente/19-call-consultar-mis-turnos.md`.

## Nodos, en orden

### 1. When Executed by Another Workflow — `Execute Workflow Trigger` (`n8n-nodes-base.executeWorkflowTrigger`, v1.2) — ID `b1f572bf-5d63-41a0-b04f-1cc7e42eeca2`
- **Qué hace**: punto de entrada del sub-workflow. Recibe `cliente_id`
  desde "Cerebro del agente".
- **Parámetros / query / expresiones**: `workflowInputs.values`:
  `cliente_id` (number).
- **Credencial**: N/A
- **Manejo de errores**: N/A

### 2. Turnos agendados del paciente — `Postgres` (`n8n-nodes-base.postgres`, v2.6) — ID `590a425e-da5d-46a5-9970-7d59e51230e8`
- **Qué hace**: trae todos los turnos confirmados y futuros del cliente,
  con los IDs numéricos del turno, dentista y tratamiento, además del nombre
  del tratamiento y del dentista.
- **Parámetros / query / expresiones**:
- Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  ```sql
  SELECT t.id::int AS id, t.fecha, t.hora_inicio, t.hora_fin, t.dentista_id::int AS dentista_id, t.tratamiento_id::int AS tratamiento_id, tr.nombre AS tratamiento, d.nombre AS dentista
  FROM turnos t
  JOIN tratamientos tr ON tr.id = t.tratamiento_id
  JOIN clientes d ON d.id = t.dentista_id
  WHERE t.cliente_id = $1
    AND t.estado = 'confirmado'
    AND (t.fecha + t.hora_inicio) > (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')
  ORDER BY t.fecha, t.hora_inicio
  ```
  Query Replacement: `={{ $json.cliente_id }}`
- **Credencial**: `Postgres account` (id `BxgCJtUlvqAcshZQ`)
- **Manejo de errores**: `alwaysOutputData: true` (si el cliente no tiene
  turnos, igual devuelve 1 item vacío en vez de cortar la ejecución; el nodo
  siguiente lo detecta, ver más abajo).

### 3. Calcular día de la semana — `Code` (`n8n-nodes-base.code`, v2) — ID `91659730-093c-4d6c-9032-8c0a11d4a500`
- **Qué hace**: agrega a cada turno el campo `dia_semana` (en español, p. ej.
  "jueves") para que el modelo no tenga que calcularlo. Si el paciente no
  tiene turnos, devuelve un item explícito `{ sin_turnos: true, mensaje }`.
- **Parámetros / query / expresiones**: `mode: runOnceForEachItem`,
  `language: javaScript`. Código (completo):
  ```javascript
  // Caso sin turnos: el nodo Postgres tiene alwaysOutputData, así que cuando el
  // paciente no tiene turnos igual llega 1 item pero sin ningún campo. Sin esta
  // guarda, new Date(undefined) tira "RangeError: Invalid time value" (mismo
  // crash que "Consultar agenda propia" el 26/08).
  if (!$json.fecha) {
    return {
      json: {
        sin_turnos: true,
        mensaje: 'No tenés turnos confirmados a futuro.'
      }
    };
  }

  const fecha = new Date($json.fecha);
  const dia_semana = new Intl.DateTimeFormat('es-AR', { weekday: 'long', timeZone: 'UTC' }).format(fecha);

  return {
    json: {
      ...$json,
      dia_semana
    }
  };
  ```
- **Credencial**: N/A
- **Manejo de errores**: `onError: stopWorkflow`, `alwaysOutputData: false`.

## Conexiones

1. `When Executed by Another Workflow` → `Turnos agendados del paciente`.
2. `Turnos agendados del paciente` → `Calcular día de la semana`.

## Salida

Una fila por turno futuro confirmado, con `id`, `fecha`, `hora_inicio`,
`hora_fin`, `dentista_id`, `tratamiento_id`, `tratamiento`, `dentista` y
`dia_semana`. Los tres IDs (`id`, `dentista_id`, `tratamiento_id`) salen
como números gracias a `::int`. Si el cliente no tiene
turnos futuros confirmados, devuelve un único item
`{ sin_turnos: true, mensaje: "No tenés turnos confirmados a futuro." }`
(ya no un item vacío). El Cerebro usa ambos campos (pipeline 9 y pipeline 3
paso 2 de su prompt v38). Para reagendar, el pipeline 4 paso 4 toma
`dentista_id`, `tratamiento_id` y `excluir_turno_id = id` del resultado
de esta consulta en el mismo mensaje, sin depender de la memoria del chat.

## Notas / gotchas

- **IDs para reagendar (tema 48)**: un turno puede haberse creado fuera de
  esta conversación. La consulta devuelve sus IDs desde la base para que
  el Cerebro pueda comprobar disponibilidad sin adivinarlos; ver `Archivo/cerebro del agente/planes/2026-10-16-reagendar-sin-ids.md` (tema 48).

- **Zona horaria**: Supabase corre en UTC (3 horas adelante de
  {{CIUDAD}}), por eso "ahora" va con `AT TIME ZONE
  'America/Argentina/Buenos_Aires'`. Con `now()` solo, un turno de hoy
  dejaba de aparecer hasta 3 horas antes de su horario real (corregido el
  2026-09-26, plan archivado en `Archivo/Reagendar turno/planes/2026-09-28.md`).
- **`dia_semana` viene calculado** desde el 2026-10-03 (nodo 3), igual que
  en "Consultar agenda propia" (dentista). Se calcula con `timeZone: 'UTC'`
  sobre la `fecha` que devuelve Postgres para evitar que un corrimiento de
  zona horaria cambie el día.
- **Guarda de lista vacía**: con 0 filas, `alwaysOutputData` entrega 1 item
  sin campos; el `if (!$json.fecha)` del nodo 3 evita el
  `new Date(undefined)` → "Invalid time value" (bug de "Consultar agenda
  propia" del 26/08) y lo convierte en `sin_turnos`.

## Historial de cambios

- 2026-08-07: Documentación inicial (por nodo, `Archivo/Consultar mis
  turnos/nodes/`).
- 2026-09-24: Nota reescrita como `workflow.md` (workflow simple: 2 nodos,
  sin ramas), siguiendo `guías de escritura/1. nodes/readme-workflow-simple.md`.
  Verificado contra n8n (updatedAt sin cambios, 2026-08-07T15:52:41.519Z).
  Antes tenía notas por nodo en `Archivo/Consultar mis turnos/nodes/`
  (`01-trigger.md`, `02-turnos-agendados-del-paciente.md`); según la
  sección 2, punto 4 de `today's plan/documentacion-flujos.md`, pasar de
  notas por nodo a `workflow.md` es válido cuando el workflow archivado
  **no** tenía ya notas en `nodos/` (estas vivían solo en `Archivo/`, no
  fueron movidas por el L0).
- 2026-09-26: el filtro de "turno futuro" compara contra la hora de
  {{CIUDAD}} (`AT TIME ZONE`). Publicado y probado por WhatsApp.
- 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:37:12.413Z); 2/2 nodos y 1/1 conexión sin cambios; la query ya traía el `AT TIME ZONE 'America/Argentina/Buenos_Aires'` (cambio del 2026-09-26, ya descrito arriba); `alwaysOutputData` sigue en `true`; el nodo Code de día de la semana sigue sin existir.
- 2026-10-03: nodo nuevo `Calcular día de la semana` (Code) después de la query y conexión nueva (3 nodos, 2 conexiones); la salida suma `dia_semana` por turno o `{ sin_turnos: true, mensaje }` si no hay turnos. Plan `Archivo/cerebro del agente/planes/2026-10-03-consultar-mis-turnos.md` (tema 7 de `hallazgos-documentacion.md`; ejecuta el paso 3 de `fix-fechas-dia-semana.md`). Leído de n8n (updatedAt 2026-10-03T04:05:50.527Z).
- 2026-10-16: `Archivo/cerebro del agente/planes/2026-10-16-reagendar-sin-ids.md` (tema 48); query publicada con `dentista_id` y `tratamiento_id`, y los tres IDs con `::int`; salida numérica para el pipeline 4. Verificado contra n8n-nativo (publicado = borrador, `updatedAt` 2026-10-16T16:27:19.878Z); 3 nodos y 2 conexiones sin cambios.
