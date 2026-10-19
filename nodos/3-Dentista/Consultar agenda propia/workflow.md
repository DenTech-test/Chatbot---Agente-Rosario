# Workflow: Consultar agenda propia

- **ID del workflow**: `OiYh8KSPIoyxcnIX`
- **Grupo**: `3-Dentista`
- **Estado**: Productivo
- **`updatedAt` documentado**: 2026-09-26T18:37:21.947Z

## Propósito

Lista los próximos turnos confirmados de un dentista, con el nombre del día
de la semana ya calculado. Es la tool más usada del "Asesor dentista": la
llaman directo (pipeline 1) y como paso previo obligatorio de cancelar
(pipeline 4) y reagendar (pipeline 5), para no inventar ni asumir un
`turno_id`.

## Quién lo llama

| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|
| Asesor dentista (`ATCmt3cnHKezcwZw`) | `Call 'Consultar agenda propia'` | toolWorkflow |

## Entrada (trigger)

- `dentista_id` (number) — id del dentista que pregunta.
- Lo llama un AI Agent (Asesor dentista) como tool; la descripción de la
  tool y el `$fromAI` (en este caso, `dentista_id` va fijo, no por IA) están
  documentados en
  `nodos/3-Dentista/Asesor dentista/07-call-consultar-agenda-propia.md`.

## Nodos, en orden

### 1. When Executed by Another Workflow — `Execute Workflow Trigger` (`n8n-nodes-base.executeWorkflowTrigger`, v1.2) — ID `f4da1e36-e5b7-43d0-b41e-6be4feb173cd`
- **Qué hace**: punto de entrada. Recibe `dentista_id` desde "Asesor
  dentista".
- **Parámetros / query / expresiones**: `workflowInputs.values`:
  `dentista_id` (number).
- **Credencial**: N/A
- **Manejo de errores**: N/A

### 2. Turnos agendados del dentista — `Postgres` (`n8n-nodes-base.postgres`, v2.6) — ID `c37dce55-ad1e-4a8d-b3df-b6ce3f529502`
- **Qué hace**: trae todos los turnos confirmados y futuros del dentista,
  con el nombre del tratamiento y del paciente.
- **Parámetros / query / expresiones**:
- Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  ```sql
  SELECT t.id, t.fecha, t.hora_inicio, t.hora_fin, tr.nombre AS tratamiento, p.nombre AS paciente
  FROM turnos t
  JOIN tratamientos tr ON tr.id = t.tratamiento_id
  JOIN clientes p ON p.id = t.cliente_id
  WHERE t.dentista_id = $1
    AND t.estado = 'confirmado'
    AND (t.fecha + t.hora_inicio) > (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')
  ORDER BY t.fecha, t.hora_inicio
  ```
  Query Replacement: `={{ $json.dentista_id }}`.
- **Credencial**: `Postgres account` (id `BxgCJtUlvqAcshZQ`)
- **Manejo de errores**: `alwaysOutputData: true` (si el dentista no tiene
  turnos, igual devuelve 1 ítem vacío en vez de cortar la ejecución).

### 3. Code in JavaScript — `Code` (`n8n-nodes-base.code`, v2, `runOnceForEachItem`) — ID `7d781b3b-5c6b-49b8-a491-d85eda68e762`
- **Qué hace**: si no hay `fecha` (ítem vacío de `alwaysOutputData`),
  devuelve `{ sin_turnos: true, mensaje }`. Si hay, calcula `dia_semana` con
  `Intl.DateTimeFormat('es-AR', { weekday: 'long', timeZone: 'UTC' })` y lo
  agrega al ítem.
- **Parámetros / query / expresiones** (código completo, 13 líneas):
  ```javascript
  if (!$json.fecha) {
    return {
      json: {
        sin_turnos: true,
        mensaje: 'El dentista no tiene turnos confirmados a futuro.'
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
- **Manejo de errores**: N/A. Guarda explícita `if (!$json.fecha)` — evita
  el bug conocido del proyecto de `new Date(undefined)` con `alwaysOutputData`
  y 0 filas.

## Conexiones

`When Executed by Another Workflow` → `Turnos agendados del dentista` →
`Code in JavaScript`.

## Salida

- Con turnos: una fila por turno futuro confirmado, con `id`, `fecha`,
  `hora_inicio`, `hora_fin`, `tratamiento`, `paciente`, `dia_semana`.
- Sin turnos: `{ sin_turnos: true, mensaje: 'El dentista no tiene turnos
  confirmados a futuro.' }` — el `systemMessage` del `AI Agent` (regla dura
  6) trata esto explícitamente como respuesta normal, no como error.

## Notas / gotchas

- **`dia_semana` calculado acá, no por el modelo**: a diferencia de
  "Consultar mis turnos" (lado paciente, sin este cálculo — ver
  `today's plan/fix-fechas-dia-semana.md`, paso 3, sin aplicar todavía), este
  sub-workflow sí calcula el día de la semana en el nodo, y el
  `systemMessage` de "Asesor dentista" (regla dura 3) instruye
  explícitamente usar siempre este campo, nunca calcularlo el modelo.
- **Zona horaria**: el filtro compara contra la hora de {{CIUDAD}} (`AT
  TIME ZONE`), porque Supabase corre en UTC. Con `now()` solo, un turno de
  hoy dejaba de aparecer hasta 3 horas antes (corregido el 2026-09-26, plan
  archivado en `Archivo/Reagendar turno/planes/2026-09-28.md`).
- Bug histórico del proyecto (`alwaysOutputData` + 0 filas → `new
  Date(undefined)`, crash de Dentista B 26/08): este sub-workflow **sí**
  tiene la guarda (`if (!$json.fecha)`), a diferencia de otros que la
  sumaron después del incidente.

## Historial de cambios

- 2026-08-07: workflow creado, ya con la guarda de `sin_turnos` y el
  cálculo de `dia_semana`.
- 2026-09-06: revisado sin cambios de contenido (`updatedAt` documentado).
- 2026-09-24 (L5): nota nueva (`workflow.md`, simple — 3 nodos, sin ramas),
  escrita contra n8n (updatedAt 2026-09-06T20:12:26.034Z). No tenía notas
  previas en `Archivo/` ni movidas por el L0.
- 2026-09-26: el filtro de "turno futuro" compara contra la hora de
  {{CIUDAD}} (`AT TIME ZONE`). Publicado y probado por WhatsApp.
- 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:37:21.947Z); 3/3 nodos y 2/2 conexiones sin cambios; query y código del Code coinciden con lo escrito (el `AT TIME ZONE` ya estaba descrito arriba); solo se actualizó el `updatedAt` documentado.
