# Nodo 01: When Executed by Another Workflow

- **ID en n8n**: `44507e7f-b462-4124-bc5b-c2ca9d3d2015`
- **Workflow / archivo**: "Stock" (`p3z8kXAtFMURi26C`).
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: Entrada del agente de Stock
- **Estado**: Productivo

- **Descripción**:
  Punto de entrada del workflow "Stock". Recibe 5 campos de "Asesor
  dentista" (`Call 'Stock'2` o `Call 'Stock'`) y los pasa al `AI Agent`,
  incluida la fecha y hora de la conversación.

- **Rol en el sistema**:
  "Stock" es un agente separado (prompt y tools propias) al que "Asesor
  dentista" deriva cuando el dentista habla de insumos o avisa asistencia
  de un paciente (pipeline 7 del Asesor). Sin este trigger nadie podría
  invocarlo desde otro workflow.

- **Credenciales**: N/A.

- **Entradas**:
  - Los 5 inputs declarados (`workflowInputs`, orden real):
    - `dentista_id` — tipo `number`.
    - `nombre` — sin tipo declarado (texto).
    - `chatInput` — sin tipo declarado (texto).
    - `conversationId` — sin tipo declarado (texto).
    - `contextoTemporal` — sin tipo declarado (texto).
  - Lo llaman `Call 'Stock'` y `Call 'Stock'2` de "Asesor dentista"
    (`ATCmt3cnHKezcwZw`), notas 17 y 23 de esa carpeta. Ambos pasan
    `contextoTemporal` desde el trigger original del Asesor; no recibe `rol`.

- **Parámetros técnicos**:
  - `workflowInputs.values`: los 5 campos de arriba. No hay `inputSource`
    explícito (modo por defecto: campos definidos).

- **Expresiones clave**: N/A.

- **Comportamiento**:
  Solo recibe y reenvía el ítem. No valida nada: si `dentista_id` llegara
  vacío, el `AI Agent` arrancaría igual y las tools fallarían más abajo.

- **Salidas**:
  - El ítem con los 5 campos, a `AI Agent` (main).

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (trigger de sub-workflow).
  - Nodo(s) siguiente(s): `AI Agent` (Output 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Los cuatro campos de texto no declaran tipo; solo `dentista_id` es `number`.
  - No calcula la fecha: el prompt v13 usa `contextoTemporal` para identificar
    el día del uso y evitar asociarlo a pendientes de otra fecha.

- **Historial de cambios**:
  - 2026-10-03 (Ronda 1 de `Archivo/Stock/planes/2026-10-03-stock-uso-suelto.md`): input nuevo
    `contextoTemporal`. Leído en la versión publicada
    `f6d90694-de7a-4860-8e5b-b02c04d9ea6b`, igual al borrador;
    `updatedAt: 2026-10-03T21:16:53.065Z`. Conexión main sin cambios.
  - 2026-09-16 (`today's plan/control-de-stock.md`, paso 16): workflow
    creado junto con el enganche desde "Asesor dentista".
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:57:36.800Z).
