# Nodo 04: Call 'Consultar turnos pendientes de cierre'

- **ID en n8n**: `330d2fe2-7723-43ff-9eb6-7cd6ec01c7b3`
- **Workflow / archivo**: "Enviar cierre de día" (`1nqFcnLYryrgBMPw`).
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3) — ejecución directa, no una tool de un AI Agent
- **Nombre visible**: Call 'Consultar turnos pendientes de cierre'
- **Grupo funcional**: Cron del cierre de día (20:00): pregunta al dentista por los turnos sin marcar
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Le pide a "Consultar turnos pendientes de cierre" la lista de turnos terminados y sin marcar del dentista.

- **Rol en el sistema**:
  Reutiliza la misma consulta que usa el agente Stock, así el cron y la conversación ven exactamente los mismos turnos pendientes.

- **Credenciales**: N/A (las tiene el sub-workflow).

- **Entradas**: El dentista actual de `Loop Over Items` (Output 1): `{ dentista_id, dentista_nombre, telefono, conversation_id }`.

- **Parámetros técnicos**:
  - `workflowId`: `JJPA73cGR1wTesUs` (`mode: list`, "Consultar turnos pendientes de cierre").
  - `workflowInputs`: `mappingMode: defineBelow`, `matchingColumns: ["dentista_id"]`, `attemptToConvertTypes: false`, `convertFieldsToString: true`; un campo, `dentista_id` (number): `={{Number($json.dentista_id) }}`.
  - `options`: `{}`.

- **Expresiones clave**: `={{Number($json.dentista_id) }}` → convierte el id a número (el sub-workflow lo declara `number`).

- **Comportamiento**: Ejecuta el sub-workflow y espera su respuesta. No manda `conversationId` (el segundo input del sub-workflow queda vacío).

- **Salidas**: `{ cantidad, esperando_cierre, turnos_preguntados, pendientes: [...] }`; con 0 turnos, `{ cantidad: 0, esperando_cierre: false, turnos_preguntados: [], pendientes: [] }` (ítem explícito) a `¿Tiene pendientes?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Loop Over Items` (Output 1).
  - Nodo(s) siguiente(s): `¿Tiene pendientes?` (Output 0).

- **Manejo de errores (configuración)**: Sin `onError`, sin `retryOnFail`, sin `alwaysOutputData`. Si el sub-workflow falla, la corrida se corta y los dentistas siguientes no se procesan (ver "A confirmar").

- **Notas / gotchas**:
  - El sub-workflow devuelve siempre un ítem, también con 0 filas: acá no hay riesgo de "sub-workflow sin respuesta".
  - **Sub-workflow invocado**: "Consultar turnos pendientes de cierre" (`JJPA73cGR1wTesUs`); ver `nodos/7-Stock/Consultar turnos pendientes de cierre/workflow.md`.
  - **Input que espera**: `dentista_id` (number). **Output que devuelve**: el de la fila "Salidas".

- **Historial de cambios**:
  - 2026-09-20 (`today's plan/control-de-stock.md`, paso 34): workflow creado.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T14:06:17.569Z).
