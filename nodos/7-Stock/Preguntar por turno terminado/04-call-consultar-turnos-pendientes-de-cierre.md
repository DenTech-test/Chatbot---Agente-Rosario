# Nodo 04: Call 'Consultar turnos pendientes de cierre'

- **ID en n8n**: `f060efc9-b4e9-4131-9232-aa3fa6c1c3a7`
- **Workflow / archivo**: "Preguntar por turno terminado" (`anwvewnEPNwMX41E`).
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3) — ejecución directa, no una tool de un AI Agent
- **Nombre visible**: Call 'Consultar turnos pendientes de cierre'
- **Grupo funcional**: Cron de la pregunta por turno terminado (cada 15 min): pregunta al dentista 15 minutos después de que termina un turno
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Le pide a "Consultar turnos pendientes de cierre" la lista de turnos terminados y sin marcar del dentista.

- **Rol en el sistema**:
  Trae todos los pendientes (no solo el que terminó ahora) y marca cuáles ya se preguntaron; así la pregunta lista los turnos acumulados y el agente Stock sabe cuáles cerrar cuando el dentista contesta.

- **Credenciales**: N/A (las tiene el sub-workflow).

- **Entradas**: El dentista actual de `Loop Over Items` (Output 1).

- **Parámetros técnicos**:
  - `workflowId`: `JJPA73cGR1wTesUs` (`mode: list`, "Consultar turnos pendientes de cierre").
  - `workflowInputs`: `mappingMode: defineBelow`, `matchingColumns: ["dentista_id"]`, `attemptToConvertTypes: false`, `convertFieldsToString: true`; un campo, `dentista_id` (number): `={{Number($json.dentista_id) }}`.
  - `options`: `{}`.

- **Expresiones clave**: `={{Number($json.dentista_id) }}` → convierte el id a número.

- **Comportamiento**: Ejecuta el sub-workflow y espera su respuesta. No manda `conversationId`.

- **Salidas**: `{ cantidad, esperando_cierre, turnos_preguntados, pendientes: [...] }`; con 0 turnos, `{ cantidad: 0, ... }` (ítem explícito) a `¿Tiene pendientes?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Loop Over Items` (Output 1).
  - Nodo(s) siguiente(s): `¿Tiene pendientes?` (Output 0).

- **Manejo de errores (configuración)**: Sin `onError`, sin `retryOnFail`, sin `alwaysOutputData`. Si el sub-workflow falla, la corrida se corta.

- **Notas / gotchas**:
  - El sub-workflow devuelve siempre un ítem, también con 0 filas.
  - **Sub-workflow invocado**: "Consultar turnos pendientes de cierre" (`JJPA73cGR1wTesUs`); ver `nodos/7-Stock/Consultar turnos pendientes de cierre/workflow.md`. La columna `preguntado` que ese sub-workflow devuelve la agregó el paso 34c justamente para este cron.

- **Historial de cambios**:
  - 2026-09-23 (`today's plan/control-de-stock.md`, paso 34c, decisión 32): workflow creado como duplicado de `Enviar cierre de día`.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T15:12:59.142Z).
