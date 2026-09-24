# Nodo 01: Agendar turno (trigger)

- **ID en n8n**: `44d01a3d-910b-46a2-a380-8098c31a5d1e`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: Agendar turno
- **Grupo funcional**: Entrada del sub-workflow — invocado como tool desde "Cerebro del agente"
- **Estado**: Productivo

- **Descripción**:
  Punto de entrada del sub-workflow "Agendar turno". Define los inputs que
  el workflow espera recibir cuando "Cerebro del agente" lo invoca como
  tool.

- **Rol en el sistema**:
  Es la interfaz de este sub-workflow hacia el agente principal. El nombre
  y los tipos de los inputs definidos acá son el contrato que "Cerebro del
  agente" tiene que respetar al llamarlo.

- **Credenciales**:
  N/A

- **Entradas**:
  - `cliente_id` (number)
  - `dentista_id` (number)
  - `tratamiento_id` (number)
  - `fecha` (sin tipo forzado)
  - `hora_inicio` (sin tipo forzado)
  - De qué nodo(s) viene: `None` (nodo de inicio); en la práctica lo invoca
    "Cerebro del agente" (nodo `Call 'Agendar turno'`, toolWorkflow).

- **Parámetros técnicos**:
  - `workflowInputs.values`: `cliente_id` (number), `dentista_id` (number),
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
  - Nodo(s) anterior(es): `None` (trigger)
  - Nodo(s) siguiente(s): `Revalidar slot libre`

- **Manejo de errores (configuración)**:
  N/A. A nivel workflow, `settings.errorWorkflow` no está seteado en este
  sub-workflow (⚠️ a confirmar con Dueño — no viene en el JSON leído por
  MCP; ver "A confirmar con Dueño" del node-list).

- **Notas / gotchas**:
  Que `fecha` y `hora_inicio` no tengan tipo forzado en el trigger
  significa que la validación de formato queda enteramente del lado de
  quien llama (Cerebro del agente) — este nodo no rechaza un formato
  inválido.
  El workflow tiene `pinData` cargado con un ejemplo real de prueba:
  `cliente_id: 13, dentista_id: 9, tratamiento_id: 3, fecha: "2026-09-03",
  hora_inicio: "11:00"`.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial (nodo ya productivo, creado en n8n el
    2026-07-25).
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-23T17:03:30.179Z);
    movida a `nodos/2-Paciente/Agendar turno/`, renombrado el archivo de
    `01-trigger.md` a `01-agendar-turno-trigger.md`. Sin cambios de
    comportamiento del nodo.
