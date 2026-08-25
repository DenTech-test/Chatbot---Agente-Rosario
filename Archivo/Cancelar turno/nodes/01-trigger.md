# Nodo 01: When Executed by Another Workflow (trigger)

- **ID en n8n**: `7bec420b-e8ef-43e0-9ba9-89014182c3b7`
- **Workflow / archivo**: `Cancelar turno.json`
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: forma parte del flujo Calendario — sub-workflow invocado como tool desde "Cerebro del agente"
- **Estado**: Productivo

- **Descripción**:
  Punto de entrada del sub-workflow "Cancelar turno". Define los inputs que
  espera recibir al ser invocado como tool.

- **Rol en el sistema**:
  Es la interfaz de este sub-workflow hacia el agente principal — el
  contrato de datos que "Cerebro del agente" tiene que respetar al llamarlo.

- **Credenciales**:
  N/A

- **Entradas**:
  - `turno_id` (number)
  - `cliente_id` (number)
  - Viene de: "Cerebro del agente" (nodo Tool Workflow que invoca este sub-flujo).

- **Parámetros técnicos**:
  - Workflow Inputs definidos: `turno_id` (number), `cliente_id` (number).

- **Expresiones clave**:
  N/A

- **Comportamiento**:
  No aplica lógica propia — expone los 2 campos de entrada al resto del
  workflow.

- **Salidas**:
  - `{ turno_id: number, cliente_id: number }`
  - Va a `Traer turno`.

- **Conexiones**:
  - Nodo(s) anterior(es): None (trigger)
  - Nodo(s) siguiente(s): `Traer turno`

- **Manejo de errores (configuración)**:
  N/A

- **Notas / gotchas**:
  A diferencia del trigger de "Agendar turno" (nombrado igual que el
  workflow), este mantiene el nombre por defecto de n8n ("When Executed by
  Another Workflow") — no fue renombrado.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial (nodo creado en n8n el 2026-07-26).
