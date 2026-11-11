# Nodo 05: Call 'Sincronizar turno con Calendar' (Cancelar turno (dentista))

- **ID en n8n**: `c113a265-13b6-4171-9a7c-e402c000a861`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3)
- **Nombre visible**: Call 'Sincronizar turno con Calendar'
- **Grupo funcional**: Sincronización con Google Calendar
- **Estado**: Productivo.

- **Descripción**:
  Invoca al sub-workflow compartido para borrar el evento del turno
  cancelado en el Google Calendar del dentista.

- **Rol en el sistema**:
  Reemplazó el `HTTP Request` directo (`Borrar turno en Google Calendar`, ver
  `_eliminados/`) por el sub-workflow compartido que también usan "Agendar
  turno"/"Reagendar turno" (paciente y dentista) — centraliza la integración
  con Calendar en un único lugar.

- **Credenciales**: N/A directamente (las tiene el sub-workflow).

- **Entradas**: Recibe el resultado de `Cerrar renegociación (cancelar dentista)`, después de cancelar en `Update rows in a table`. El `turno_id` se lee del trigger; no usa el `$json` del cierre. Corre en serie: después del cierre y antes de `¿Sync exitosa?`; el aviso al paciente viene después.

- **Parámetros técnicos**:
  - `workflowId`: `EiYAShjmkhLNSSpj` ("Sincronizar turno con Calendar").
  - `workflowInputs` → `turno_id`: `={{ $('When Executed by Another Workflow').item.json.turno_id }}`.

- **Expresiones clave**:
  - `$('When Executed by Another Workflow').item.json.turno_id` → referencia
    directa al trigger, no al ítem actual.

- **Comportamiento**: Ejecuta el sub-workflow, que detecta que el turno está
  `cancelado` y borra el evento de Calendar correspondiente.

- **Salidas**: `{ sync_exitosa: boolean, ... }`. Va a: `¿Sync exitosa?`.

## Sub-workflow invocado

- **Workflow invocado**: `Sincronizar turno con Calendar` (`EiYAShjmkhLNSSpj`).
- **Tools que expone**: N/A — sub-workflow lineal.
- **Input que espera**: `{ turno_id: number }`.
- **Output que devuelve**: `{ sync_exitosa: boolean, ... }`.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Cerrar renegociación (cancelar dentista)` | `main` / 0 | `Call 'Sincronizar turno con Calendar'` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Call 'Sincronizar turno con Calendar'` | `main` / 0 | `¿Sync exitosa?` / 0 |


- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: Desde el recableado en serie del
  2026-10-21 (W6), la sincronización corre **antes** del aviso al paciente (ya no en paralelo):
  si falla, `¿Sync exitosa?` sale por la rama false, avisa por Telegram a Dueño y de todos
  modos se prepara el aviso, así que el paciente igual se entera de la cancelación
  (decisión 3 de `notificacion-acciones-dentista.md`).

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado, reemplazando el `HTTP Request`
    directo original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.

- 2026-10-12: conexiones de la tanda-renegociacion verificadas contra publicado (`updatedAt` 2026-10-11T22:30:41.586Z). Decisión 2b: cerrar la renegociación evita seguir desviando al paciente al agente de renegociación por un turno cancelado. Va en serie antes de Calendar y del aviso; los sucesores leen el trigger y Traer turno.
  - 2026-11-09: corregido el texto sobre paralelismo (desde W6, 2026-10-21, todo va en serie). Parámetros y conexiones sin cambios; cotejado con n8n-nativo, `updatedAt` `2026-11-09T19:32:34.722Z`.
