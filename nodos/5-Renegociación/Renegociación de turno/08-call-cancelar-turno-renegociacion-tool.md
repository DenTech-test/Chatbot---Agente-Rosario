# Nodo 08: Call 'Cancelar turno (renegociación)'

- **ID en n8n**: `e85d2ea4-3974-4d51-82ad-1bd8d9ef890b`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: Tool Workflow (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Cancelar turno (renegociación)'
- **Grupo funcional**: Agente de renegociación conversacional (Fase 3, doc 4 del plan maestro de mejora)
- **Estado**: Productivo, aplicado y probado el 2026-09-09/10.

- **Descripción**:
  Tool del `AI Agent` que cancela definitivamente el turno en negociación, cuando el paciente pide cancelar en vez de reprogramar — llama al workflow wrapper "Cancelar turno (renegociación)" (`D13joDImr3hO0bnL`, ver `index/5-Renegociación/Cancelar turno (renegociación).md`).

- **Rol en el sistema**:
  Antes de esta tool, el agente no tenía ninguna vía real de cancelación: el 2026-09-08 un paciente pidió cancelar y el bot contestó "queda cancelado" sin ejecutar nada (turnos 90/91 siguieron `confirmado`). Esta tool, sumada por `today's plan/plan maestro de mejora/4-cancelar-desde-renegociacion.md`, le da al agente una acción real y de bajo riesgo, reutilizando "Cancelar turno" (que ya verifica el estado, borra el evento de Calendar y avisa por Telegram si falla) más el cierre determinístico de la fila de renegociación.

- **Sub-workflow invocado**:
  - **Workflow invocado**: "Cancelar turno (renegociación)" (`D13joDImr3hO0bnL`), wrapper de 6 nodos con rama If, no clonado.
  - **Tools que expone**: N/A (es la tool en sí).
  - **Input que espera**: `turno_id` (Number), `cliente_id` (Number).
  - **Output que devuelve**: `{ cancelado: true, mensaje: string }` si se canceló y el cierre salió bien; `{ cancelado: false, motivo: string, mensaje: string }` si se rechazó, sin cerrar la renegociación.

- **Credenciales**: N/A directamente (las tiene el sub-workflow).

- **Parámetros técnicos**:
  - Workflow Inputs (`mappingMode: defineBelow`), ambos **fijos**, no en modo IA (mismo patrón que `Call 'Consultar disponibilidad'`/`Call 'Reagendar turno'`):
    - `turno_id`: `={{ $('When Executed by Another Workflow').item.json.turno_id }}`
    - `cliente_id`: `={{ $('When Executed by Another Workflow').item.json.cliente_id }}`
  - Description (la lee el modelo, literal):
    ```
    Cancela definitivamente el turno que estás renegociando. Usala SOLO cuando el
    paciente dice claramente que quiere cancelarlo y NO reprogramarlo, después de
    confirmar con él una vez. Devuelve { cancelado: true } si salió bien. No la uses
    para reagendar.
    ```

- **Expresiones clave**:
  - `turno_id`/`cliente_id` fijos desde el trigger → el modelo no decide ni ve estos datos, igual que en las otras dos tools de este agente — nunca los inventa ni los confunde con otro turno.

- **Comportamiento**: El modelo la llama recién después de confirmar una vez con el paciente ("¿te lo cancelo entonces?") y con la respuesta afirmativa — regla 8 del prompt (`prompt-renegociacion-turno.md`).

- **Salidas**: `{ cancelado: boolean, mensaje: string, motivo?: string }` (o error técnico propagado) → al `AI Agent`.

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, conexión `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_tool`).

- **Manejo de errores (configuración)**: N/A directamente en este nodo (el wrapper invocado sí tiene `alwaysOutputData` en su nodo de cierre — ver `index/5-Renegociación/Cancelar turno (renegociación).md`).

- **Notas / gotchas**:
  - El guardrail "nunca afirmes una acción sin herramienta" (prompt `## Seguridad`) es la otra mitad del fix del bug original: si esta tool falla, el modelo tiene instrucción explícita de no decir "quedó cancelado".
  - Único estado nuevo que produce el sub-workflow: `cancelada` en `renegociaciones_activas.estado` (distinto de `resuelta`, que usa el reagendo exitoso).

- **Historial de cambios**:
  - 2026-09-09 (`today's plan/plan maestro de mejora/4-cancelar-desde-renegociacion.md`): tool creada y conectada, inputs fijos.
  - 2026-09-10: retesteada end-to-end (cancelación explícita, guardrail de "no afirmar sin ejecutar" — ver `retest-renegociacion-pendientes.md`, bloque 2.C, pendiente de correrse formalmente pero con el camino feliz ya confirmado el 2026-09-10, ejecuciones `7833`/`7834`).
  - 2026-09-24: nota nueva — el nodo existía en n8n desde el 2026-09-09 pero nunca había tenido nota propia (no estaba entre las 26 notas originales de la Fase 3, movidas por el L0).

  - 2026-11-10: enlaces migrados al índice del wrapper y contrato actualizado; description e inputs contrastados con el nodo publicado, sin cambios.
