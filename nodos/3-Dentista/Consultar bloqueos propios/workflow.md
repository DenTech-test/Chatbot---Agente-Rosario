# Workflow: Consultar bloqueos propios

- **ID del workflow**: `939oGHOgnuYil45K`
- **Grupo**: `3-Dentista`
- **Estado**: Productivo
- **`updatedAt` documentado**: 2026-09-26T18:37:59.181Z

## Propósito

Lista los bloqueos de agenda vigentes (vacaciones, licencias, imprevistos)
de un dentista, desde hoy en adelante. Sin este workflow, "Asesor dentista"
no podría contestar "¿qué bloqueos tengo?" ni explicarle al dentista, antes
de decir "no hay disponibilidad", si la causa es un bloqueo propio.

## Quién lo llama

| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|
| Asesor dentista (`ATCmt3cnHKezcwZw`) | `Call 'Consultar bloqueos propios'` | toolWorkflow |

## Entrada (trigger)

- `dentista_id` (number) — id del dentista que pregunta.
- Lo llama un AI Agent (Asesor dentista) como tool; la descripción de la
  tool está documentada en
  `nodos/3-Dentista/Asesor dentista/12-call-consultar-bloqueos-propios.md`.

## Nodos, en orden

### 1. When Executed by Another Workflow — `Execute Workflow Trigger` (`n8n-nodes-base.executeWorkflowTrigger`, v1.2) — ID `60f23e0d-5acd-4aac-b61e-5b594877c0c3`
- **Qué hace**: punto de entrada. Recibe `dentista_id`.
- **Parámetros / query / expresiones**: `workflowInputs.values`:
  `dentista_id` (number).
- **Credencial**: N/A
- **Manejo de errores**: N/A

### 2. Bloqueos activos del dentista — `Postgres` (`n8n-nodes-base.postgres`, v2.6) — ID `c742a4ef-1810-4950-92fc-641c251f57d6`
- **Qué hace**: trae los bloqueos de `bloqueos_agenda` de ese dentista, desde
  hoy en adelante.
- **Parámetros / query / expresiones**:
- Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  ```sql
  SELECT id, to_char(fecha, 'YYYY-MM-DD') AS fecha, hora_inicio, hora_fin, motivo
  FROM bloqueos_agenda
  WHERE dentista_id = $1
    AND fecha >= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date
  ORDER BY fecha, hora_inicio
  ```
  Query Replacement: `={{ $json.dentista_id }}`.
- **Credencial**: `Postgres account` (id `BxgCJtUlvqAcshZQ`)
- **Manejo de errores**: `alwaysOutputData: true`.

### 3. Code in JavaScript — `Code` (`n8n-nodes-base.code`, v2, modo por defecto — todos los ítems juntos) — ID `af63af05-01d8-4836-9b9f-b63c9813c43e`
- **Qué hace**: si no hay ningún bloqueo real (filtra ítems sin `id`),
  devuelve `{ sin_bloqueos: true, mensaje }`. Si hay, devuelve los ítems tal
  cual.
- **Parámetros / query / expresiones** (código completo, 6 líneas):
  ```javascript
  const items = $input.all();
  const conDatos = items.filter(i => i.json && i.json.id);

  if (conDatos.length === 0) {
    return [{ json: { sin_bloqueos: true, mensaje: 'El dentista no tiene bloqueos activos a futuro.' } }];
  }
  return conDatos;
  ```
- **Credencial**: N/A
- **Manejo de errores**: N/A. Filtra explícitamente los ítems sin `id`
  (equivalente a la guarda `if (!$json.campo)` del patrón estándar del
  proyecto para `alwaysOutputData` + 0 filas).

## Conexiones

`When Executed by Another Workflow` → `Bloqueos activos del dentista` →
`Code in JavaScript`.

## Salida

- Con bloqueos: una fila por bloqueo, `{ id, fecha, hora_inicio, hora_fin,
  motivo }`.
- Sin bloqueos: `{ sin_bloqueos: true, mensaje: 'El dentista no tiene
  bloqueos activos a futuro.' }` — tratado como respuesta normal por la
  regla dura 6 del `systemMessage` de "Asesor dentista", reforzado además
  específicamente en los pipelines 2 (paso 2) y 3 (paso 4).

## Notas / gotchas

- **Zona horaria**: "hoy" es la fecha de {{CIUDAD}} (`AT TIME ZONE`), no
  `CURRENT_DATE`, porque Supabase corre en UTC: desde las 21:00 de
  {{CIUDAD}} la base ya cree que es mañana y los bloqueos de hoy
  desaparecían. Corregido el 2026-09-26; probado el 2026-09-28 a las 22:44
  (ejecución 9729: con la base ya en el 29/09, el bloqueo del 28/09
  apareció). Plan archivado en `Archivo/Reagendar turno/planes/2026-09-28.md`.
- **No calcula `dia_semana`**: a diferencia de "Consultar agenda propia" y
  "Consultar turnos afectados por bloqueo", este sub-workflow no agrega el
  día de la semana a cada fila — el `systemMessage` (pipeline 2, paso 3) no
  pide agruparlos por día de la semana, solo listarlos con fecha/horario/
  motivo (o resumirlos como rango si son consecutivos con el mismo motivo).
- Este mismo patrón de query (bloqueos que se solapan con un rango) se
  reimplementa, con más lógica, dentro de "Bloquear horario" (`Chequear
  bloqueo existente`) — no es una llamada a este workflow, es una query
  Postgres separada con un propósito distinto (chequear solapamiento antes
  de insertar, no listar para mostrar).

## Historial de cambios

- 2026-08-11: workflow creado, como parte de la extensión "bloqueos
  visibles en Google Calendar"/agenda del dentista.
- 2026-09-07: revisado sin cambios de contenido (`updatedAt` documentado).
- 2026-09-24 (L5): nota nueva (`workflow.md`, simple — 3 nodos, sin ramas),
  escrita contra n8n (updatedAt 2026-09-07T02:10:30.124Z). No tenía notas
  previas en `Archivo/` ni movidas por el L0.
- 2026-09-26: "hoy" pasa de `CURRENT_DATE` a la fecha de {{CIUDAD}} (`AT
  TIME ZONE`). Publicado; probado el 2026-09-28 después de las 21:00.
- 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:37:59.181Z); 3/3 nodos y 2/2 conexiones sin cambios; query y código del Code coinciden con lo escrito (el `AT TIME ZONE` ya estaba descrito arriba); solo se actualizó el `updatedAt` documentado.
