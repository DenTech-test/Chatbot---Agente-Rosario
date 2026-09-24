# Nodo 24: Call 'Guardar nombre completo'

- **ID en n8n**: `4cddae95-2e65-4a72-9698-eba36b2d1643`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Call n8n Sub-Workflow Tool (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Guardar nombre completo'
- **Grupo funcional**: Tool del `AI Agent` de pacientes — completar identidad de un paciente nuevo
- **Estado**: Productivo

- **Descripción**:
  Guarda el nombre completo real de un paciente nuevo la primera vez que
  lo da, y actualiza el nombre corto (primer nombre) que se usa para
  dirigirse a él en la conversación.

- **Rol en el sistema**:
  `Preparar entrada` expone `tieneNombreCompleto` (boolean) justamente para
  que el prompt sepa cuándo pedir este dato — esta tool es la que persiste
  la respuesta.

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**: `cliente_id` fijo + `nombre_completo`/`nombre_corto`
  decididos por el modelo (a partir de lo que contestó el paciente).

- **Parámetros técnicos**:
  - `description`: "Guarda el nombre completo real de un paciente nuevo la
    primera vez que lo da, y actualiza el nombre corto (primer nombre) que
    se usa para dirigirse a él en la conversación. Parámetros:
    nombre_completo (el texto completo que contestó el paciente),
    nombre_corto (solo el primer nombre). El cliente_id se completa
    solo."
  - `workflowId`: `2aHYnB21hGXWIoKQ` ("Guardar nombre completo").
  - `workflowInputs` (`mappingMode: defineBelow`):
    - `cliente_id`: `={{ $('Preparar entrada').item.json.clienteId }}` (fijo).
    - `nombre_completo`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('nombre_completo', ``, 'string') }}`.
    - `nombre_corto`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('nombre_corto', ``, 'string') }}`.
  - `matchingColumns`: `[]`.

- **Expresiones clave**:
  - `{{ $('Preparar entrada').item.json.clienteId }}` → único campo fijo.

- **Comportamiento**: Se dispara cuando el paciente responde con su nombre
  completo (pipeline "1. Primer contacto" del prompt).

- **Salidas**: confirmación de guardado (shape del sub-workflow "Guardar
  nombre completo").

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` **y** `AI Agent(reintento)` (vía
    `ai_tool`, a los dos).

- **Manejo de errores (configuración)**: N/A (default de n8n).

- **Notas / gotchas**: ninguna encontrada al documentar.

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).

---

## Sub-workflow invocado

- **Workflow invocado**: `Guardar nombre completo` (`2aHYnB21hGXWIoKQ`).
- **Tools que expone**: N/A — workflow simple (se documenta en el L3).
- **Input que espera**: `{ cliente_id, nombre_completo, nombre_corto }`.
- **Output que devuelve**: confirmación de guardado — detalle en la doc del L3.
