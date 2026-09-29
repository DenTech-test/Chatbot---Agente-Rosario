# Workflow: Consultar mis turnos

- **ID del workflow**: `SuvpnwCy2yUryDpF`
- **Grupo**: `2-Paciente`
- **Estado**: Productivo
- **`updatedAt` documentado**: 2026-09-26T18:37:12.413Z

## Propósito

Lista los próximos turnos confirmados de un paciente. Es el sub-workflow
más simple de los cinco conectados al Cerebro: solo trigger + una query. Si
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
  con el nombre del tratamiento y del dentista.
- **Parámetros / query / expresiones**:
  ```sql
  SELECT t.id, t.fecha, t.hora_inicio, t.hora_fin, tr.nombre AS tratamiento, d.nombre AS dentista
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
  turnos, igual devuelve 1 item vacío en vez de cortar la ejecución).

## Conexiones

`When Executed by Another Workflow` → `Turnos agendados del paciente`.

## Salida

Una fila por turno futuro confirmado, con `id`, `fecha`, `hora_inicio`,
`hora_fin`, `tratamiento`, `dentista`. Si el cliente no tiene turnos
futuros confirmados, la query devuelve cero filas — no hay un nodo de "no
tenés turnos" explícito; esa respuesta queda a cargo del agente al
interpretar un resultado vacío (o, si se aplica el paso 3 pendiente de
abajo, un envelope `{ sin_turnos, mensaje }`).

## Notas / gotchas

- **Zona horaria**: Supabase corre en UTC (3 horas adelante de
  {{CIUDAD}}), por eso "ahora" va con `AT TIME ZONE
  'America/Argentina/Buenos_Aires'`. Con `now()` solo, un turno de hoy
  dejaba de aparecer hasta 3 horas antes de su horario real (corregido el
  2026-09-26, plan archivado en `Archivo/Reagendar turno/planes/2026-09-28.md`).
- **`dia_semana` no viene calculado**: a diferencia de "Consultar agenda
  propia" (dentista), este workflow no tiene ningún nodo Code después de
  la query — el modelo tiene que calcular mentalmente el día de la semana
  de cada turno al listarlo. Ver `today's plan/fix-fechas-dia-semana.md`,
  paso 3: está diseñado (nodo Code nuevo `Calcular día de la semana`, con
  guarda `if (!$json.fecha)` para el caso de lista vacía) pero confirmado
  **sin aplicar** al 2026-09-06, y el workflow real (`updatedAt`
  2026-09-26) sigue con solo estos 2 nodos (verificado el 2026-09-28).
- Si el `SELECT` no devuelve filas, `alwaysOutputData` igual entrega 1
  item — pero como no hay ningún nodo después que dependa de un campo
  específico (a diferencia del bug de `new Date(undefined)` que sí afectó
  a "Consultar agenda propia" el 26/08), hoy no genera ningún crash.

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
