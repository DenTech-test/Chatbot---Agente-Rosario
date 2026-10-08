# Nodo 01: When Executed by Another Workflow

- **ID en n8n**: `7bec420b-e8ef-43e0-9ba9-89014182c3b7`
- **Workflow / archivo**: `"Cancelar turno"` (`PG4C3sSwatVgIMjx`)
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: Entrada del sub-workflow — invocado como tool desde "Cerebro del agente"
- **Estado**: Productivo

- **Descripción**:
  Punto de entrada del sub-workflow "Cancelar turno". Define los inputs
  que espera recibir al ser invocado como tool.

- **Rol en el sistema**:
  Es la interfaz de este sub-workflow hacia el agente principal.

- **Credenciales**:
  N/A

- **Entradas**:
  - `turno_id` (number).
  - `cliente_id` (number).
  - `origen` (string): si falta o está vacío, `Update rows in a table` usa `paciente`. Solo `Vencer renegociaciones` lo envía como `sistema`.

- **Parámetros técnicos**:
  - `workflowInputs.values` completo:

```json
[
  {
    "name": "turno_id",
    "type": "number"
  },
  {
    "name": "cliente_id",
    "type": "number"
  },
  {
    "name": "origen",
    "type": "string"
  }
]
```

- **Expresiones clave**:
  N/A

- **Comportamiento**:
  Expone los 3 campos al resto del workflow. El valor por defecto de `origen` se aplica en la escritura Postgres, no en el trigger; conserva la atribución al paciente para el Cerebro y Cancelar turno (renegociación).

- **Salidas**:
  - `{ turno_id: number, cliente_id: number, origen: string }`
  - Va a `Traer turno`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (trigger)
  - Nodo(s) siguiente(s): `Traer turno`

- **Manejo de errores (configuración)**:
  N/A

- **Notas / gotchas**:
  A diferencia del trigger de "Agendar turno"/"Reagendar turno" (nombrados
  igual que el workflow), este mantiene el nombre por defecto de n8n —
  no fue renombrado.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial (nodo creado en n8n el 2026-07-26).
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-15T23:20:09.302Z);
    movida a `nodos/2-Paciente/Cancelar turno/`, renombrada de
    `01-trigger.md` a `01-when-executed-by-another-workflow.md`. Sin
    cambios de comportamiento.
  - 2026-10-08: publicada la entrada `origen` (string); vacía = `paciente` en la escritura, cron = `sistema`.
