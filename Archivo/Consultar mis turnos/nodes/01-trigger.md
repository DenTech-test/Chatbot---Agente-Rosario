# Nodo 01: When Executed by Another Workflow

- **ID en n8n**: `b1f572bf-5d63-41a0-b04f-1cc7e42eeca2`
- **Workflow / archivo**: `Consultar mis turnos`
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: entrada del sub-workflow, invocado como tool por "Cerebro del agente"
- **Estado**: Productivo

- **Descripción**:
  Punto de entrada del sub-workflow. Recibe `cliente_id` desde "Cerebro del
  agente" para traer los próximos turnos confirmados de ese cliente.

- **Rol en el sistema**:
  Permite que el agente conteste "¿cuáles son mis próximos turnos?" sin
  tener que armar la query manualmente — delega la consulta a este
  sub-workflow.

- **Credenciales**:
  N/A

- **Entradas**:
  - `cliente_id` (number)

- **Parámetros técnicos**:
  - `workflowInputs.values`: `cliente_id` (number).

- **Expresiones clave**:
  N/A

- **Comportamiento**:
  Recibe el `cliente_id` y dispara directamente la consulta de turnos.

- **Salidas**:
  - Va a `Turnos agendados del paciente`.

- **Conexiones**:
  - Nodo(s) anterior(es): None (trigger)
  - Nodo(s) siguiente(s): `Turnos agendados del paciente`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  A diferencia de "Agendar turno"/"Consultar disponibilidad" (que renombran
  el nodo trigger con el nombre del workflow), acá quedó con el nombre
  genérico por defecto de n8n ("When Executed by Another Workflow"). No
  afecta el funcionamiento, solo es una diferencia de convención de nombres
  entre sub-workflows.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
