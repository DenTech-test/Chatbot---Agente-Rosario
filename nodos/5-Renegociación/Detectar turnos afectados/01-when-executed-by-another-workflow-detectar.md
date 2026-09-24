# Nodo 01: When Executed by Another Workflow

- **ID en n8n**: `d8089e03-abe4-4014-9272-8d324fd0bf30`
- **Workflow / archivo**: "Detectar turnos afectados" (`QQNHlE4sFH5Lt74l`, workflow nuevo).
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: Punto de entrada de la cascada de renegociación (Fase 3)
- **Estado**: Productivo, probado en producción el 2026-08-11.

- **Descripción**:
  Trigger del workflow "Detectar turnos afectados" — recibe los datos del bloqueo recién creado desde `Call 'Detectar turnos afectados'` (Bloquear horario).

- **Rol en el sistema**:
  Punto de entrada único de este workflow, que existe como sub-agente separado (decisión 3 del plan) para no mezclar "escribir un bloqueo" con "mensajería a pacientes".

- **Credenciales**: N/A.

- **Entradas**: los 6 Workflow Inputs mapeados por `Call 'Detectar turnos afectados'` (Bloquear horario).

- **Parámetros técnicos**:
  - Workflow Inputs declarados: `dentista_id` (Number), `fecha` (String), `hora_inicio` (String), `hora_fin` (String), `motivo` (String), `account_id` (Number).

- **Expresiones clave**: N/A.

- **Comportamiento**: Recibe el ítem y lo pasa directo a `Turnos afectados`, sin transformación.

- **Salidas**: `{ dentista_id, fecha, hora_inicio, hora_fin, motivo, account_id }`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (nodo de inicio).
  - Nodo(s) siguiente(s): `Turnos afectados`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-08-11: workflow y nodo creados (paso 3 del plan), `n8n_validate_workflow`: 0 errores.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-08T13:19:57.372Z); renumerada de 02 a 01, sin cambios de contenido.
