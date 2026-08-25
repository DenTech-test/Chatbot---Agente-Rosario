# Nodo 01: Consultar disponibilidad (trigger)

- **ID en n8n**: `887bad67-f1a0-466d-9ea9-412bd39cef7e`
- **Workflow / archivo**: `Consultar disponibilidad`
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: Consultar disponibilidad
- **Grupo funcional**: entrada del sub-workflow, invocado como tool por "Cerebro del agente"
- **Estado**: Productivo

- **Descripción**:
  Punto de entrada del sub-workflow. Recibe `dentista_id`, `tratamiento_id` y
  `fecha` desde "Cerebro del agente" para calcular qué horarios están libres
  ese día.

- **Rol en el sistema**:
  Permite que el agente conteste "¿qué horarios tenés libres el [fecha]?"
  sin tener que razonar manualmente sobre turnos ocupados ni duración de
  tratamientos — delega ese cálculo a este sub-workflow.

- **Credenciales**:
  N/A

- **Entradas**:
  - `dentista_id` (number)
  - `tratamiento_id` (number)
  - `fecha` (string, sin tipo declarado en el input del workflow)

- **Parámetros técnicos**:
  - `workflowInputs.values`: `dentista_id` (number), `tratamiento_id`
    (number), `fecha` (sin tipo).

- **Expresiones clave**:
  N/A

- **Comportamiento**:
  Simplemente recibe los tres valores y dispara en paralelo las dos consultas
  siguientes (`Turnos ocupados del día` y `Duración del tratamiento`).

- **Salidas**:
  - Va a `Turnos ocupados del día` y a `Duración del tratamiento` (ambas
    ramas en paralelo desde el mismo output).

- **Conexiones**:
  - Nodo(s) anterior(es): None (trigger)
  - Nodo(s) siguiente(s): `Turnos ocupados del día`, `Duración del tratamiento`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  El campo `fecha` no tiene tipo declarado en el input del workflow (a
  diferencia de `dentista_id`/`tratamiento_id`, que son `number`). No genera
  problema porque se usa como string en las queries y en el cálculo de día
  de la semana, pero conviene tenerlo presente si en algún momento se valida
  el tipo de entrada.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
