# Nodo 14: Call 'Agendar turno (dentista)'

- **ID en n8n**: `9540d0dd-433c-4bfb-bb97-4ba1bd7a1420`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Call n8n Sub-Workflow Tool (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Agendar turno (dentista)'
- **Grupo funcional**: Tool del `AI Agent` — pipeline 6 (agendar un turno nuevo), paso final
- **Estado**: Productivo

- **Descripción**:
  Le permite al `AI Agent` agendar un turno nuevo en nombre del dentista
  para un paciente ya identificado, invocando el sub-workflow "Agendar turno
  (dentista)" (`3-Dentista`, documentado en el L6).

- **Rol en el sistema**:
  Cierra el pipeline 6: sin esta tool, un dentista que quiere cargar un
  turno para un paciente (algo que hoy hace "directo, como siempre") no
  tendría forma de que el bot lo haga por él.

- **Credenciales**: N/A directamente (las tiene el sub-workflow).

- **Entradas**: ítem actual (`dentista_id`) + `cliente_id`, `tratamiento_id`,
  `fecha`, `hora_inicio` decididos por el modelo (a partir de "Buscar
  paciente por nombre" y "Consultar disponibilidad").

- **Parámetros técnicos**:
  - `description`: N/A — este nodo **no tiene** el campo `description`
    seteado explícitamente (a diferencia de las demás tools de este
    workflow). `⚠️ a confirmar con Dueño` si es un descuido o intencional
    (ver "A confirmar con Dueño").
  - `workflowId`: `2LPXRyLlHfLdU4lH` ("Agendar turno (dentista)").
  - `workflowInputs` → `dentista_id`: `={{ $json.dentista_id }}` (fijo); los
    otros 4, en modo IA, literales:
    - `cliente_id`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('cliente_id', \`\`, 'number') }}`
    - `tratamiento_id`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('tratamiento_id', \`\`, 'number') }}`
    - `fecha`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('fecha', \`\`, 'string') }}`
    - `hora_inicio`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('hora_inicio', \`\`, 'string') }}`

- **Expresiones clave**:
  - `{{ $json.dentista_id }}` → fijo, nunca decidido por el modelo.

- **Comportamiento**: Se dispara en el pipeline 6, paso 8, recién después de
  que el dentista confirma los datos (paciente, tratamiento, fecha/hora).

- **Salidas**: resultado del sub-workflow "Agendar turno (dentista)" (turno
  creado + evento sincronizado con Google Calendar, documentado en el L6).

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_tool`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Sin `description` propia, el modelo se guía solo por el pipeline 6 del
    `systemMessage` para saber cuándo y cómo llamar a esta tool — a
    diferencia de las demás tools de este workflow, que sí repiten la
    instrucción en su propia `description` como refuerzo redundante.

- **Historial de cambios**:
  - 2026-09-16 (fecha exacta no registrada en ningún plan del repo
    consultado en este lote; el sub-workflow invocado `2LPXRyLlHfLdU4lH`
    tiene `createdAt` 2026-09-12): nodo creado, como parte del pipeline 6
    nuevo ("Agendar un turno nuevo").
  - 2026-09-24 (L5): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T15:05:14.818Z).
  - 2026-09-24 (L5b, corrección post-auditoría): completados los 4
    `$fromAI(...)` literales (antes abreviados), verificado contra n8n modo
    `filtered`.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-28T20:27:48.537Z); `$fromAI(...)` y mapeo sin cambios; "Sub-workflow invocado" apunta a la documentación de "Agendar turno (dentista)" en vez de "diferida al L6".
  - 2026-09-28: corrección post-auditoría (L11b): la línea de revisión contra n8n estaba al final de "Sub-workflow invocado"; movida acá.

## Sub-workflow invocado

- **Workflow invocado**: `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`),
  23 nodos — documentado en `nodos/3-Dentista/Agendar turno (dentista)/` e
  `index/3-Dentista/Agendar turno (dentista).md`.
- **Tools que expone**: N/A — sub-workflow lineal, no un agente con tools propias.
- **Input que espera**: `{ dentista_id: number, cliente_id: number, tratamiento_id: number, fecha: string, hora_inicio: string }`.
- **Output que devuelve**: ver `nodos/3-Dentista/Agendar turno (dentista)/11-responder-exito.md` (rama de éxito, `{ disponible: true, mensaje: string }`) y las notas de las otras ramas de respuesta de ese workflow.
