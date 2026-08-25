# Nodo 01: Agendar turno (trigger)

- **ID en n8n**: `44d01a3d-910b-46a2-a380-8098c31a5d1e`
- **Workflow / archivo**: `Agendar turno.json`
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: Agendar turno
- **Grupo funcional**: forma parte del flujo Calendario — sub-workflow invocado como tool desde "Cerebro del agente"
- **Estado**: Productivo

- **Descripción**:
  Punto de entrada del sub-workflow "Agendar turno". Define los inputs que el
  workflow espera recibir cuando "Cerebro del agente" lo invoca como tool.

- **Rol en el sistema**:
  Es la interfaz de este sub-workflow hacia el agente principal. El nombre y
  los tipos de los inputs definidos acá son el contrato que "Cerebro del
  agente" tiene que respetar al llamarlo.

- **Credenciales**:
  N/A

- **Entradas**:
  - `cliente_id` (number)
  - `dentista_id` (number)
  - `tratamiento_id` (number)
  - `fecha` (string, sin tipo forzado)
  - `hora_inicio` (string, sin tipo forzado)
  - Viene de: "Cerebro del agente" (nodo Tool Workflow que invoca este sub-flujo).

- **Parámetros técnicos**:
  - Workflow Inputs definidos: `cliente_id` (number), `dentista_id` (number),
    `tratamiento_id` (number), `fecha` (sin tipo), `hora_inicio` (sin tipo).

- **Expresiones clave**:
  N/A

- **Comportamiento**:
  No aplica lógica propia — solo recibe y expone los 5 campos de entrada al
  resto del workflow. El resto de los nodos referencian estos valores vía
  `$('Agendar turno').item.json.<campo>`.

- **Salidas**:
  - Los 5 campos de entrada, sin transformar.
  - Va a `Revalidar slot libre`.

- **Conexiones**:
  - Nodo(s) anterior(es): None (trigger)
  - Nodo(s) siguiente(s): `Revalidar slot libre`

- **Manejo de errores (configuración)**:
  N/A

- **Notas / gotchas**:
  Que `fecha` y `hora_inicio` no tengan tipo forzado en el trigger significa
  que la validación de formato queda enteramente del lado de quien llama
  (Cerebro del agente) — este nodo no rechaza un formato inválido.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial (nodo ya productivo, sin fecha de
    creación registrada en el proyecto — creado en n8n el 2026-07-25).
