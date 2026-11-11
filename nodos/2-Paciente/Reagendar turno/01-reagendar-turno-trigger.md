# Nodo 01: Reagendar turno (trigger)

- **ID en n8n**: `49ba2d38-37cf-4d08-a225-13b7657f321d`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: Reagendar turno
- **Grupo funcional**: Entrada del sub-workflow — invocado como tool desde "Cerebro del agente"
- **Estado**: Productivo

- **Descripción**:
  Punto de entrada del sub-workflow. Recibe `cliente_id`, `turno_id`,
  `nueva_fecha` y `nueva_hora_inicio` desde "Cerebro del agente" para mover
  un turno existente a un nuevo horario.

- **Rol en el sistema**:
  Permite que el agente reprograme un turno ya confirmado sin cancelar y
  volver a agendar — conserva el mismo `id` de turno y el mismo evento de
  Google Calendar, solo actualiza fecha/hora.

- **Credenciales**:
  N/A

- **Entradas**:
  - `cliente_id` (number)
  - `turno_id` (number)
  - `nueva_fecha` (sin tipo declarado)
  - `nueva_hora_inicio` (sin tipo declarado)

- **Parámetros técnicos**:
  - `workflowInputs.values`: `cliente_id` (number), `turno_id` (number),
    `nueva_fecha` (sin tipo), `nueva_hora_inicio` (sin tipo).

- **Expresiones clave**:
  N/A

- **Comportamiento**:
  Recibe los cuatro valores y dispara `Traer turno` para validar
  titularidad y existencia antes de tocar nada.

- **Salidas**:
  - Va a `Traer turno`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (trigger)
  - Nodo(s) siguiente(s): `Traer turno`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  Igual que en "Agendar turno", `nueva_fecha` y `nueva_hora_inicio` no
  tienen tipo declarado en el input del workflow. El workflow tiene
  `pinData` con un ejemplo de prueba (`cliente_id: 5, turno_id: 25,
  nueva_fecha: "2026-08-07", nueva_hora_inicio: "17:30"`).

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-16T21:06:56.442Z);
    movida a `nodos/2-Paciente/Reagendar turno/`, renombrada de
    `01-trigger.md` a `01-reagendar-turno-trigger.md`. Sin cambios de
    comportamiento.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios.
  - 2026-11-11: revisada contra n8n (`updatedAt` `2026-10-28T02:48:35.015Z`, versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador); sin cambios.
