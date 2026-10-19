# Workflow: Guardar nombre completo

- **ID del workflow**: `2aHYnB21hGXWIoKQ`
- **Grupo**: `2-Paciente`
- **Estado**: Productivo
- **`updatedAt` documentado**: 2026-09-06T20:00:54.283Z

## Propósito

Guarda el nombre completo y el nombre corto de un paciente en la tabla
`clientes`, cuando el Cerebro lo obtiene por primera vez en la
conversación (o lo corrige). Si no existiera, el nombre del paciente
quedaría sin completar en base de datos, afectando cualquier lugar que lo
muestre (ej. el título de eventos de Google Calendar en "Agendar turno").

## Quién lo llama

| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|
| Cerebro del agente (`5ap95dap1xBGUVTw`) | `Call 'Guardar nombre completo'` | toolWorkflow |

## Entrada (trigger)

- `cliente_id` (number)
- `nombre_completo` (sin tipo declarado)
- `nombre_corto` (sin tipo declarado)
- Lo llama un AI Agent (Cerebro del agente) como tool; la descripción de
  la tool y el `$fromAI(...)` exacto están documentados en
  `nodos/2-Paciente/Cerebro del agente/24-call-guardar-nombre-completo.md`.

## Nodos, en orden

### 1. When Executed by Another Workflow — `Execute Workflow Trigger` (`n8n-nodes-base.executeWorkflowTrigger`, v1.2) — ID `7304fec2-b223-4523-9697-29a2eb913a19`
- **Qué hace**: punto de entrada del sub-workflow. Recibe `cliente_id`,
  `nombre_completo` y `nombre_corto` desde "Cerebro del agente".
- **Parámetros / query / expresiones**: `workflowInputs.values`:
  `cliente_id` (number), `nombre_completo` (sin tipo), `nombre_corto` (sin
  tipo).
- **Credencial**: N/A
- **Manejo de errores**: N/A

### 2. Execute a SQL query — `Postgres` (`n8n-nodes-base.postgres`, v2.6) — ID `d4428f0a-027b-48a8-9e03-296dcf65c2d2`
- **Qué hace**: actualiza `nombre_completo` y `nombre` (el nombre corto)
  del cliente.
- **Parámetros / query / expresiones**:
- Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  ```sql
  UPDATE clientes
  SET nombre_completo = $1, nombre = $2
  WHERE id = $3
  RETURNING id, nombre, nombre_completo
  ```
  Query Replacement: `={{ [$json.nombre_completo, $json.nombre_corto, $json.cliente_id] }}`
- **Credencial**: `Postgres account` (id `BxgCJtUlvqAcshZQ`)
- **Manejo de errores**: N/A (comportamiento por defecto de n8n).

## Conexiones

`When Executed by Another Workflow` → `Execute a SQL query`.

## Salida

`{ id, nombre, nombre_completo }` de la fila actualizada (vía `RETURNING`).
Si `cliente_id` no existe en `clientes`, el `UPDATE` no afecta ninguna
fila y no devuelve resultados — no hay manejo explícito de ese caso en el
workflow.

## Notas / gotchas

- El nombre de columna en base de datos para el "nombre corto" es
  `nombre` (no `nombre_corto`) — el input del trigger se llama
  `nombre_corto` para que sea claro desde el lado del agente, pero la
  columna real de `clientes` sigue el esquema original del proyecto.
- No valida que `nombre_completo`/`nombre_corto` no vengan vacíos antes de
  actualizar — si el agente los pasara vacíos, sobrescribiría el nombre
  existente con una cadena vacía.

## Historial de cambios

- 2026-08-07: Documentación inicial (por nodo, `Archivo/` — no se encontró
  una carpeta `Archivo/Guardar nombre completo/`; el workflow no estaba
  documentado en la estructura vieja).
- 2026-09-24: Nota creada por primera vez como `workflow.md` (workflow
  simple: 2 nodos, sin ramas), verificada contra n8n (updatedAt
  2026-09-06T20:00:54.283Z).
