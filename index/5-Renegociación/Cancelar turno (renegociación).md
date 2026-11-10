# Índice del flujo: Cancelar turno (renegociación)

## Visión global

Wrapper delgado que cancela definitivamente el turno que el agente de "Renegociación de turno" está negociando, cuando el paciente pide cancelar en vez de reprogramar. Reutiliza "Cancelar turno" (`PG4C3sSwatVgIMjx`, la misma ruta de cancelación que usan el Cerebro y el lado dentista) y, además, cierra de forma determinística la fila de `renegociaciones_activas` a `cancelada` — sin este segundo paso, la fila seguiría `pendiente` y secuestraría los mensajes siguientes del paciente en "Renegociación de turno" (ver "Cerebro del agente" nota 12, `If: ¿tiene renegociación activa?`). Nació del bug del 2026-09-08 en el que el agente afirmaba "queda cancelado" sin ejecutar nada.


Ahora solo cierra la renegociación si la cancelación real devuelve `cancelado: true`; un rechazo conserva la fila pendiente y devuelve motivo y mensaje.

Fuente: n8n-nativo.get_workflow_details; versión publicada `c1759c01-4465-4d65-83a1-73146f9ea6bc`; publicado = borrador; `updatedAt: 2026-10-31T23:49:36.387Z`; leído el 2026-11-10.

## Quién lo llama

| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|
| Renegociación de turno (`qaIjHARdOqVI2nIt`) | Call 'Cancelar turno (renegociación)' (nota 08) | toolWorkflow |


## Nodos principales

- `nodos/5-Renegociación/Cancelar turno (renegociación)/01-when-executed-by-another-workflow.md` → When Executed by Another Workflow.
- `nodos/5-Renegociación/Cancelar turno (renegociación)/02-call-cancelar-turno.md` → Call 'Cancelar turno'.
- `nodos/5-Renegociación/Cancelar turno (renegociación)/03-se-cancelo.md` → ¿Se canceló?.
- `nodos/5-Renegociación/Cancelar turno (renegociación)/04-cerrar-renegociacion-cancelada.md` → Cerrar renegociación (cancelada).
- `nodos/5-Renegociación/Cancelar turno (renegociación)/05-respuesta-ok.md` → Respuesta OK.
- `nodos/5-Renegociación/Cancelar turno (renegociación)/06-respuesta-no-cancelado.md` → Respuesta no cancelado.

## Conexiones y lógica

### Cancelación y comprobación

- **`When Executed by Another Workflow` → `Call 'Cancelar turno'`** (main, output 0 → input 0).
  - **Razón / lógica**: Pasa los dos IDs a la cancelación compartida.

- **`Call 'Cancelar turno'` → `¿Se canceló?`** (main, output 0 → input 0).
  - **Razón / lógica**: Lee el resultado real antes de cerrar la fila.

- **`¿Se canceló?` → `Cerrar renegociación (cancelada)`** (main, output 0 → input 0).
  - **Razón / lógica**: Solo si cancelado === true; evita registrar un cierre falso.

- **`¿Se canceló?` → `Respuesta no cancelado`** (main, output 1 → input 0).
  - **Razón / lógica**: Si no se canceló, conserva pendiente y devuelve el rechazo.

- **`Cerrar renegociación (cancelada)` → `Respuesta OK`** (main, output 0 → input 0).
  - **Razón / lógica**: Después del cierre, devuelve éxito y mensaje; alwaysOutputData cubre 0 filas.

## Llamadas a otros workflows

`Call 'Cancelar turno'` → Cancelar turno (`PG4C3sSwatVgIMjx`), Execute Workflow; reutiliza la cancelación del Cerebro y del lado dentista.

## Estado actual del flujo

- **Implementados**: 6 nodos y 5 conexiones, productivo, publicado el 01/11.
- **En desarrollo**: N/A.
- **Pendientes**: el guardrail de no afirmar sin ejecutar se conservaba pendiente de prueba formal en `retest-renegociacion-pendientes.md`, bloque 2.C (registro histórico del 10/09); no se ejecutó en esta documentación.

## Historial de cambios

- 2026-09-09 (`today's plan/plan maestro de mejora/4-cancelar-desde-renegociacion.md`): workflow nuevo creado (4 nodos), aplicado y validado (`n8n_validate_workflow` en verde).
- 2026-09-10: retesteado end-to-end — cancelación explícita confirmada (ejecuciones `7833`/`7834`: turno `91` pasó a `cancelado`, fila de renegociación a `cancelada`); el guardrail de "no afirma sin ejecutar" (forzar el fallo del nodo 3) sigue en `retest-renegociacion-pendientes.md`, bloque 2.C, como pendiente de correr formalmente.
- 2026-09-24: primera documentación (L7) — workflow nunca tuvo notas hasta ahora, se escribió `workflow.md` directo (4 nodos, sin ramas → workflow simple).
- 2026-10-31: control del resultado, rama de rechazo, reintento del cierre y mensaje de éxito (turnos-antes-de-salida); publicado el 2026-11-01.
- 2026-11-10: migración de workflow.md a seis notas por nodo y este índice, conservando propósito, rol, historia y advertencias vigentes.
