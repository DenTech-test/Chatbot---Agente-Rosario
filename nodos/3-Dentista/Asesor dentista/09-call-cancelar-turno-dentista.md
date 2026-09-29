# Nodo 09: Call 'Cancelar turno (dentista)'

- **ID en n8n**: `0fffd506-4434-4427-a696-4f427e805b9a`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Call n8n Sub-Workflow Tool (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Cancelar turno (dentista)'
- **Grupo funcional**: Tool del `AI Agent` — pipeline 4 (cancelar el turno de un paciente)
- **Estado**: Productivo, probado el 2026-08-10 (paso 6.8).

- **Descripción**:
  Le permite al `AI Agent` cancelar el turno de un paciente en nombre del
  dentista, autorizado por `dentista_id` (no `cliente_id`).

- **Rol en el sistema**:
  Es la acción "cancelar" del lado dentista — separada de `Call 'Cancelar
  turno'` (la de pacientes en "Cerebro del agente") a propósito, para que la
  autorización por `dentista_id` sea estructural y no dependa de una rama
  condicional dentro del mismo sub-workflow (decisión 4 de `asesor-dentista.md`).

- **Credenciales**: N/A directamente (las tiene el sub-workflow).

- **Entradas**: ítem actual (`dentista_id`) + `turno_id` decidido por el modelo.

- **Parámetros técnicos**:
  - `description`: "Cancela el turno de un paciente y borra el evento del
    calendario. Usar solo después de llamar a Consultar agenda propia y de
    que el dentista confirme cuál cancelar. Parámetro: turno_id, tomado de
    la respuesta de Consultar agenda propia, nunca inventado."
  - `workflowId`: `dOYqA4iAM1OVenKT` ("Cancelar turno (dentista)").
  - `workflowInputs` → `turno_id`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('turno_id', \`\`, 'number') }}`;
    `dentista_id`: `={{ $json.dentista_id }}` (fijo).

- **Expresiones clave**:
  - `{{ $json.dentista_id }}` → fijo, nunca decidido por el modelo.

- **Comportamiento**: Se dispara en el pipeline 4, recién después de que el
  dentista confirmó explícitamente cuál turno cancelar (nunca ante
  ambigüedad — reforzado en el `systemMessage`).

- **Salidas**: resultado del sub-workflow (turno cancelado y evento borrado
  de Google Calendar, o `mensaje: "Ese turno ya no está disponible para
  cancelar."` si no matcheó ningún turno).

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_tool`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Reforzado en los pipelines 4/5 del `systemMessage` (2026-08-10) que el
    agente nunca debe elegir un turno por su cuenta ante ambigüedad — ver
    `04-ai-agent-asesor-dentista.md`.

- **Historial de cambios**:
  - 2026-08-09/10: nodo creado (paso 6.5), apuntando al sub-workflow clonado.
  - 2026-09-24 (L5): nota revisada, renumerada de 07 a 09. Verificado contra
    n8n (updatedAt 2026-09-23T15:05:14.818Z): sin cambios de contenido.
  - 2026-09-24 (L5b, corrección post-auditoría): completado el `$fromAI(...)`
    literal de `turno_id` (antes abreviado), verificado contra n8n modo
    `filtered`.
  - 2026-09-25 (L9, corrección chica pendiente del L6): corregido el "Output
    que devuelve" de `{ success: true }` a `{ cancelado: boolean, mensaje:
    string }`, según lo documentado en el L6 para el sub-workflow real
    (`Cancelar turno (dentista)`, notas 07 y 09). Sin MCP: solo con las notas
    ya escritas.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-28T20:27:48.537Z); sin cambios.
  - 2026-09-28: corrección post-auditoría (L11b): la línea de revisión contra n8n estaba al final de "Sub-workflow invocado"; movida acá.

## Sub-workflow invocado

- **Workflow invocado**: `Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`), clon de `Cancelar turno` (`PG4C3sSwatVgIMjx`).
- **Tools que expone**: N/A — sub-workflow lineal, no un agente con tools propias.
- **Input que espera**: `{ turno_id: number, dentista_id: number }`.
- **Output que devuelve**: `{ cancelado: boolean, mensaje: string }` en las
  dos ramas — `{ cancelado: true, mensaje: " Listo, tu turno quedó
  cancelado." }` (nodo `Responder cancelación confirmada`, corre para las dos
  ramas de `¿Sync exitosa?`) o `{ cancelado: false, mensaje: "Ese turno ya no
  está disponible para cancelar." }` (nodo `Edit Fields`, rama `If` falsa —
  turno no encontrado/no autorizado). Corregido 2026-09-25 (L9): la nota
  decía `{ success: true }`, que no existe en el sub-workflow real — ver
  `nodos/3-Dentista/Cancelar turno (dentista)/07-responder-cancelacion-confirmada.md`
  y `09-edit-fields.md`.
