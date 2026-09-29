# Nodo 11: Call 'Sincronizar turno con Calendar' (Reagendar turno (dentista))

- **ID en n8n**: `a7d77a3f-b1a1-46ea-9554-674ee9c53236`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3)
- **Nombre visible**: Call 'Sincronizar turno con Calendar'
- **Grupo funcional**: Sincronización con Google Calendar
- **Estado**: Productivo.

- **Descripción**:
  Invoca al sub-workflow compartido para actualizar el evento del turno
  reagendado en el Google Calendar del dentista.

- **Rol en el sistema**:
  Reemplazó el `HTTP Request` directo (`Actualizar evento`, PATCH, ver
  `_eliminados/`) por el sub-workflow compartido.

- **Credenciales**: N/A directamente (las tiene el sub-workflow).

- **Entradas**: `{ success: true }` (de `Actualizar turno`).

- **Parámetros técnicos**:
  - `workflowId`: `EiYAShjmkhLNSSpj` ("Sincronizar turno con Calendar").
  - `workflowInputs` → `turno_id`: `={{$('Reagendar turno').item.json.turno_id}}`.

- **Expresiones clave**:
  - `$('Reagendar turno').item.json.turno_id` → referencia directa al trigger.

- **Comportamiento**: Ejecuta el sub-workflow, que actualiza el evento con
  la fecha/hora nueva ya guardada en `turnos`.

- **Salidas**: `{ sync_exitosa: boolean, ... }`. Va a: `¿Sync exitosa?`.

## Sub-workflow invocado

- **Workflow invocado**: `Sincronizar turno con Calendar` (`EiYAShjmkhLNSSpj`).
- **Tools que expone**: N/A — sub-workflow lineal.
- **Input que espera**: `{ turno_id: number }`.
- **Output que devuelve**: `{ sync_exitosa: boolean, ... }`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Actualizar turno`.
  - Nodo(s) siguiente(s): `¿Sync exitosa?`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: Mismo patrón que el nodo homónimo de "Agendar turno
  (dentista)"/"Cancelar turno (dentista)".

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado, reemplazando el `HTTP Request`
    directo original (`Actualizar evento`).
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
