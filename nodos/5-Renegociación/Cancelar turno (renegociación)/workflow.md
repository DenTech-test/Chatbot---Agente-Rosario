# Workflow: Cancelar turno (renegociación)

- **ID del workflow**: `D13joDImr3hO0bnL`
- **Grupo**: `5-Renegociación`
- **Estado**: Productivo
- **`updatedAt` documentado**: 2026-09-09T16:01:02.122Z

## Propósito

Wrapper delgado que cancela definitivamente el turno que el agente de "Renegociación de turno" está negociando, cuando el paciente pide cancelar en vez de reprogramar. Reutiliza "Cancelar turno" (`PG4C3sSwatVgIMjx`, la misma ruta de cancelación que usan el Cerebro y el lado dentista) y, además, cierra de forma determinística la fila de `renegociaciones_activas` a `cancelada` — sin este segundo paso, la fila seguiría `pendiente` y secuestraría los mensajes siguientes del paciente en "Renegociación de turno" (ver "Cerebro del agente" nota 12, `If: ¿tiene renegociación activa?`). Nació del bug del 2026-09-08 en el que el agente afirmaba "queda cancelado" sin ejecutar nada.

## Quién lo llama

| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|
| Renegociación de turno (`qaIjHARdOqVI2nIt`) | Call 'Cancelar turno (renegociación)' (nota 08) | toolWorkflow |

## Entrada (trigger)

- Inputs que espera: `turno_id` (Number), `cliente_id` (Number).
- Lo llama un AI Agent (vía `Call 'Cancelar turno (renegociación)'`, nota 08 de "Renegociación de turno"): los dos inputs van **fijos** desde el trigger de ese workflow, nunca en modo IA — el modelo no los decide ni los ve.
- Description de la tool que lo invoca (literal):
  ```
  Cancela definitivamente el turno que estás renegociando. Usala SOLO cuando el
  paciente dice claramente que quiere cancelarlo y NO reprogramarlo, después de
  confirmar con él una vez. Devuelve { cancelado: true } si salió bien. No la uses
  para reagendar.
  ```

## Nodos, en orden

### 1. When Executed by Another Workflow — `n8n-nodes-base.executeWorkflowTrigger` (v1.2) — ID `829df17f-8a93-43b1-86a5-bef54b3ce3ef`
- **Qué hace**: punto de entrada del wrapper. Recibe `turno_id` y `cliente_id` del `AI Agent` de "Renegociación de turno".
- **Parámetros / query / expresiones**: Workflow Inputs declarados: `turno_id` (Number), `cliente_id` (Number).
- **Credencial**: N/A.
- **Manejo de errores**: N/A.

### 2. Call 'Cancelar turno' — `n8n-nodes-base.executeWorkflow` (v1.3) — ID `60eb3cfd-29ac-413b-b268-22600b3dcebf`
- **Qué hace**: ejecuta la cancelación real, reutilizando el workflow "Cancelar turno" (`PG4C3sSwatVgIMjx`) sin tocarlo — ese workflow ya verifica que el turno esté `confirmado`, lo pasa a `cancelado`, borra el evento de Google Calendar vía "Sincronizar turno con Calendar" y avisa por Telegram si ese borrado falla.
- **Parámetros / query / expresiones**:
  - Source: Database → workflow "Cancelar turno" (`PG4C3sSwatVgIMjx`).
  - Workflow Inputs (`mappingMode: defineBelow`):
    - `turno_id`: `={{ $json.turno_id }}`
    - `cliente_id`: `={{ $json.cliente_id}}`
- **Credencial**: N/A directamente (las tiene el sub-workflow).
- **Manejo de errores**: N/A.

### 3. Cerrar renegociación (cancelada) — `n8n-nodes-base.postgres` (v2.7) — ID `a9f4a792-c0cd-4abe-b4f1-63dc7f926148`
- **Qué hace**: cierra de forma determinística la fila de `renegociaciones_activas` del turno cancelado, pasándola a `cancelada`. La guarda `AND estado = 'pendiente'` evita pisar una fila que otro camino ya cerró (ej. si el paciente reagendó por otra vía casi al mismo tiempo).
- **Parámetros / query / expresiones**:
  ```sql
  UPDATE renegociaciones_activas
  SET estado = 'cancelada', updated_at = now()
  WHERE turno_id = $1 AND estado = 'pendiente'
  RETURNING id
  ```
  Query Replacement: `={{ [$('When Executed by Another Workflow').item.json.turno_id] }}`
- **Credencial**: `Postgres account` (`BxgCJtUlvqAcshZQ`).
- **Manejo de errores**: `alwaysOutputData: true` — si el `UPDATE` no matchea ninguna fila (0 filas), el nodo igual emite un ítem, para que `Respuesta OK` (nodo 4) no se quede sin ítem de entrada. `onError`: por defecto de n8n (N/A).

### 4. Respuesta OK — `n8n-nodes-base.set` (v3.5) — ID `daca2ebe-4a67-43da-8a40-e568d5841dc7`
- **Qué hace**: garantiza un ítem de salida explícito con `{ cancelado: true }`, aunque el `UPDATE` anterior haya afectado 0 filas — sin esto, el `toolWorkflow` que invoca este wrapper leería la salida vacía como "The workflow did not return a response" y el agente lo tomaría como error del sistema (patrón ya visto varias veces en el proyecto, ver `today's plan/hallazgos-documentacion.md`).
- **Parámetros / query / expresiones**: assignment `cancelado` (Boolean) = `true`.
- **Credencial**: N/A.
- **Manejo de errores**: N/A.

## Conexiones

`When Executed by Another Workflow` → `Call 'Cancelar turno'` → `Cerrar renegociación (cancelada)` → `Respuesta OK`.

## Salida

`{ cancelado: true }` al `AI Agent` de "Renegociación de turno" (vía la tool `Call 'Cancelar turno (renegociación)'`), siempre — incluso si el `UPDATE` de cierre no encontró la fila (gracias a `alwaysOutputData` + el `Set` fijo). Si `Call 'Cancelar turno'` (nodo 2) falla (ej. el turno ya no estaba `confirmado`), el error se propaga hacia arriba y el `AI Agent` no debería afirmar la cancelación (guardrail `## Seguridad` del prompt de "Renegociación de turno").

## Notas / gotchas

- Índice único parcial `renegociaciones_activas_turno_pendiente_uk` (`WHERE estado = 'pendiente'`): al pasar la fila a `cancelada`, el turno queda libre de ese índice — comportamiento esperado, no se toca.
- Este wrapper es el único lugar del sistema que pasa una fila de `renegociaciones_activas` a `cancelada` (el barrido "Vencer renegociaciones" usa `vencida`, y "Reagendar turno" usa `resuelta`).
- No completa `modificado_por` en `turnos` (lo hace, indirectamente, "Cancelar turno" al que llama) — no aplica a este wrapper, que no escribe en `turnos` directamente.

## Historial de cambios

- 2026-09-09 (`today's plan/plan maestro de mejora/4-cancelar-desde-renegociacion.md`): workflow nuevo creado (4 nodos), aplicado y validado (`n8n_validate_workflow` en verde).
- 2026-09-10: retesteado end-to-end — cancelación explícita confirmada (ejecuciones `7833`/`7834`: turno `91` pasó a `cancelado`, fila de renegociación a `cancelada`); el guardrail de "no afirma sin ejecutar" (forzar el fallo del nodo 3) sigue en `retest-renegociacion-pendientes.md`, bloque 2.C, como pendiente de correr formalmente.
- 2026-09-24: primera documentación (L7) — workflow nunca tuvo notas hasta ahora, se escribió `workflow.md` directo (4 nodos, sin ramas → workflow simple).
