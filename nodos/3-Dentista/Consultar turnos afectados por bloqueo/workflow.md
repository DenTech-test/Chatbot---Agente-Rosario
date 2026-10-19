# Workflow: Consultar turnos afectados por bloqueo

- **ID del workflow**: `PNAjDFEmBDfemoZP`
- **Grupo**: `3-Dentista`
- **Estado**: Productivo
- **`updatedAt` documentado**: 2026-09-16T15:35:45.971Z

## Propósito

Dado un rango de bloqueo (fecha(s) + hora(s) opcional en las puntas),
devuelve exactamente qué turnos confirmados quedan dentro de ese rango —
para que "Asesor dentista" le muestre al dentista, antes de confirmar un
bloqueo, a quién va a afectar. Si no existiera, el dentista bloquearía a
ciegas sin saber cuántos turnos mueve la cascada de renegociación.

## Quién lo llama

| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|
| Asesor dentista (`ATCmt3cnHKezcwZw`) | `Call 'Consultar turnos afectados por bloqueo'` | toolWorkflow |

## Entrada (trigger)

- `dentista_id` (number), `fecha_inicio` (string), `fecha_fin` (string),
  `hora_inicio` (string, opcional), `hora_fin` (string, opcional).
- Lo llama un AI Agent (Asesor dentista) como tool; el `$fromAI` y la
  descripción están documentados en
  `nodos/3-Dentista/Asesor dentista/15-call-consultar-turnos-afectados-por-bloqueo.md`.

## Nodos, en orden

### 1. When Executed by Another Workflow — `Execute Workflow Trigger` (`n8n-nodes-base.executeWorkflowTrigger`, v1.2) — ID `8eba73ae-c851-495f-8a33-bc4541b5e7a1`
- **Qué hace**: punto de entrada. Recibe los 5 campos del rango.
- **Parámetros / query / expresiones**: `workflowInputs.values`:
  `dentista_id` (number), `fecha_inicio`, `fecha_fin`, `hora_inicio`,
  `hora_fin` (string).
- **Credencial**: N/A
- **Manejo de errores**: N/A

### 2. Turnos afectados en el rango — `Postgres` (`n8n-nodes-base.postgres`, v2.7) — ID `2863e2ce-92b8-4c32-970d-29c3697e5dfd`
- **Qué hace**: trae los turnos confirmados de ese dentista cuyo horario se
  solapa con la ventana pedida, día por día (mismo patrón `generate_series`
  + `CASE WHEN` por primer/último día que usa "Chequear bloqueo existente"
  en "Bloquear horario").
- **Parámetros / query / expresiones**:
- Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  ```sql
  SELECT t.id AS turno_id,
         to_char(t.fecha, 'YYYY-MM-DD') AS fecha,
         t.hora_inicio, t.hora_fin,
         tr.nombre AS tratamiento,
         c.nombre  AS paciente
  FROM turnos t
  JOIN clientes c      ON c.id = t.cliente_id
  JOIN tratamientos tr ON tr.id = t.tratamiento_id
  JOIN (
    SELECT dia::date AS fecha,
           CASE WHEN dia::date = $2::date THEN COALESCE($4::time,'00:00:00') ELSE '00:00:00' END AS hora_inicio,
           CASE WHEN dia::date = $3::date THEN COALESCE($5::time,'23:59:59') ELSE '23:59:59' END AS hora_fin
    FROM generate_series($2::date, $3::date, interval '1 day') AS dia
  ) win ON win.fecha = t.fecha
  WHERE t.dentista_id = $1
    AND t.estado = 'confirmado'
    AND t.hora_inicio < win.hora_fin
    AND t.hora_fin   > win.hora_inicio
  ORDER BY t.fecha, t.hora_inicio
  ```
  Query Replacement: `={{ [$json.dentista_id, $json.fecha_inicio, $json.fecha_fin, $json.hora_inicio || null, $json.hora_fin || null] }}`.
- **Credencial**: `Postgres account` (id `BxgCJtUlvqAcshZQ`)
- **Manejo de errores**: `alwaysOutputData: true`.

### 3. Armar respuesta — `Code` (`n8n-nodes-base.code`, v2, modo por defecto) — ID `504415c7-339d-40a8-9e60-027286b99296`
- **Qué hace**: filtra ítems sin `turno_id` (caso 0 filas de
  `alwaysOutputData`), agrega `dia_semana` a cada turno afectado, y arma
  `{ cantidad, afectados }`.
- **Parámetros / query / expresiones** (código completo, 8 líneas):
  ```javascript
  const filas = $input.all().filter(i => i.json.turno_id);
  const afectados = filas.map(i => {
    const d = new Date(i.json.fecha + 'T00:00:00Z');
    return {
      ...i.json,
      dia_semana: new Intl.DateTimeFormat('es-AR', { weekday: 'long', timeZone: 'UTC' }).format(d)
    };
  });
  return [{ json: { cantidad: afectados.length, afectados } }];
  ```
- **Credencial**: N/A
- **Manejo de errores**: N/A. `filter(i => i.json.turno_id)` es la guarda
  contra el caso `alwaysOutputData` + 0 filas.

## Conexiones

`When Executed by Another Workflow` → `Turnos afectados en el rango` →
`Armar respuesta`.

## Salida

`{ cantidad: number, afectados: [{ turno_id, fecha, hora_inicio, hora_fin,
tratamiento, paciente, dia_semana }, ...] }` — `cantidad: 0` es la respuesta
normal cuando el bloqueo no pisa ningún turno, reforzado explícitamente en
la `description` de la tool y en el `systemMessage` (pipeline 3, paso 2).

## Notas / gotchas

- Mismo patrón `generate_series` + `CASE WHEN` de ventana por día que usa
  "Chequear bloqueo existente" en "Bloquear horario" — las dos queries
  resuelven el mismo problema (ventana con hora de corte en las puntas del
  rango) para propósitos distintos (turnos afectados vs. bloqueos
  existentes que se solapan).
- Nace directamente del retest de `today's plan/agenda-dentista-y-preview-afectados.md`,
  que a su vez nació de un bug del pipeline 3 detectado el 2026-09-07: antes
  de este sub-workflow, el `AI Agent` no tenía ninguna forma de saber a
  quién afectaba un bloqueo antes de confirmarlo.

## Historial de cambios

- 2026-09-16 (`today's plan/agenda-dentista-y-preview-afectados.md`, paso
  3): workflow creado, carpeta n8n "Bloqueo de horarios", verificado por
  MCP 1:1 contra el spec del plan.
- 2026-09-24 (L5): nota nueva (`workflow.md`, simple — 3 nodos, sin ramas),
  escrita contra n8n (updatedAt 2026-09-16T15:35:45.971Z). No tenía notas
  previas en `Archivo/` ni movidas por el L0.
