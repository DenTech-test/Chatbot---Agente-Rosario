# Índice del flujo: Cancelar turno (dentista)

## Visión global

Cancela el turno del dentista en la base y cierra su renegociación pendiente como cancelada. Luego sincroniza Calendar y avisa al paciente; los fallos de Calendar conservan la cancelación confirmada y generan aviso interno.

ID `dOYqA4iAM1OVenKT` · `updatedAt` `2026-10-11T22:30:41.586Z` · versión publicada = borrador, verificado con n8n-nativo.

## Nodos principales

- [01-when-executed-by-another-workflow.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/01-when-executed-by-another-workflow.md>) → When Executed by Another Workflow.
- [02-traer-turno.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/02-traer-turno.md>) → Traer turno.
- [03-if.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/03-if.md>) → If.
- [04-update-rows-in-a-table.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/04-update-rows-in-a-table.md>) → Update rows in a table.
- [05-call-sincronizar-turno-con-calendar.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/05-call-sincronizar-turno-con-calendar.md>) → Call 'Sincronizar turno con Calendar'.
- [06-sync-exitosa-if.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/06-sync-exitosa-if.md>) → ¿Sync exitosa?.
- [07-responder-cancelacion-confirmada.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/07-responder-cancelacion-confirmada.md>) → Responder cancelación confirmada.
- [08-send-a-text-message.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/08-send-a-text-message.md>) → Send a text message.
- [09-edit-fields.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/09-edit-fields.md>) → Edit Fields.
- [10-buscar-contacto-en-chatwoot-cancelar-dentista.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/10-buscar-contacto-en-chatwoot-cancelar-dentista.md>) → Buscar contacto en Chatwoot (cancelar dentista).
- [11-buscar-conversacion-vigente-cancelar-dentista.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/11-buscar-conversacion-vigente-cancelar-dentista.md>) → Buscar conversación vigente (cancelar dentista).
- [12-preparar-mensaje-de-cancelacion.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/12-preparar-mensaje-de-cancelacion.md>) → Preparar mensaje de cancelación.
- [13-avisar-al-paciente-cancelar-dentista.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/13-avisar-al-paciente-cancelar-dentista.md>) → Avisar al paciente (cancelar dentista).
- [14-guardar-aviso-en-historial-cancelar-dentista.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/14-guardar-aviso-en-historial-cancelar-dentista.md>) → Guardar aviso en historial (cancelar dentista).
- [15-cerrar-renegociacion-cancelar-dentista.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/15-cerrar-renegociacion-cancelar-dentista.md>) → Cerrar renegociación (cancelar dentista).

## Conexiones y lógica

### When Executed by Another Workflow

- **`When Executed by Another Workflow` → `Traer turno`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Traer turno

- **`Traer turno` → `If`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### If

- **`If` → `Update rows in a table`** (`main`, output 0 → input 0).
  - **Razón**: Sigue la rama verdadera de las condiciones literales de la nota de `If`.
  - **Lógica**: Output 0: true; combinador `and`. Condiciones: `={{ $json.dentista_id }}` / `string.notEmpty` / ``.
- **`If` → `Edit Fields`** (`main`, output 1 → input 0).
  - **Razón**: Sigue la rama falsa de las condiciones literales de la nota de `If`.
  - **Lógica**: Output 1: false; combinador `and`. Condiciones: `={{ $json.dentista_id }}` / `string.notEmpty` / ``.

### Update rows in a table

- **`Update rows in a table` → `Cerrar renegociación (cancelar dentista)`** (`main`, output 0 → input 0).
  - **Razón**: Tras cancelar en la base, marca cancelada la renegociación pendiente; después salen Calendar y el aviso al paciente.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Cerrar renegociación (cancelar dentista)

- **`Cerrar renegociación (cancelar dentista)` → `Call 'Sincronizar turno con Calendar'`** (`main`, output 0 → input 0).
  - **Razón**: Decisión 2b: cerrar la renegociación evita seguir desviando al paciente al agente de renegociación por un turno cancelado. Va en serie antes de Calendar y del aviso; los sucesores leen el trigger y Traer turno.
  - **Lógica**: Tras cancelar en la base, marca cancelada la renegociación pendiente; después salen Calendar y el aviso al paciente.
- **`Cerrar renegociación (cancelar dentista)` → `Buscar contacto en Chatwoot (cancelar dentista)`** (`main`, output 0 → input 0).
  - **Razón**: Decisión 2b: cerrar la renegociación evita seguir desviando al paciente al agente de renegociación por un turno cancelado. Va en serie antes de Calendar y del aviso; los sucesores leen el trigger y Traer turno.
  - **Lógica**: Tras cancelar en la base, marca cancelada la renegociación pendiente; después salen Calendar y el aviso al paciente.

### Call 'Sincronizar turno con Calendar'

- **`Call 'Sincronizar turno con Calendar'` → `¿Sync exitosa?`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### ¿Sync exitosa?

- **`¿Sync exitosa?` → `Responder cancelación confirmada`** (`main`, output 0 → input 0).
  - **Razón**: Sigue la rama verdadera de las condiciones literales de la nota de `¿Sync exitosa?`.
  - **Lógica**: Output 0: true; combinador `and`. Condiciones: `={{ $json.sync_exitosa }}` / `boolean.true` / ``.
- **`¿Sync exitosa?` → `Responder cancelación confirmada`** (`main`, output 1 → input 0).
  - **Razón**: Sigue la rama falsa de las condiciones literales de la nota de `¿Sync exitosa?`.
  - **Lógica**: Output 1: false; combinador `and`. Condiciones: `={{ $json.sync_exitosa }}` / `boolean.true` / ``.
- **`¿Sync exitosa?` → `Send a text message`** (`main`, output 1 → input 0).
  - **Razón**: Sigue la rama falsa de las condiciones literales de la nota de `¿Sync exitosa?`.
  - **Lógica**: Output 1: false; combinador `and`. Condiciones: `={{ $json.sync_exitosa }}` / `boolean.true` / ``.

### Buscar contacto en Chatwoot (cancelar dentista)

- **`Buscar contacto en Chatwoot (cancelar dentista)` → `Buscar conversación vigente (cancelar dentista)`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Buscar conversación vigente (cancelar dentista)

- **`Buscar conversación vigente (cancelar dentista)` → `Preparar mensaje de cancelación`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Preparar mensaje de cancelación

- **`Preparar mensaje de cancelación` → `Avisar al paciente (cancelar dentista)`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Avisar al paciente (cancelar dentista)

- **`Avisar al paciente (cancelar dentista)` → `Guardar aviso en historial (cancelar dentista)`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

## Estado actual del flujo

- **Implementados**: 15 nodos publicados.
- **En desarrollo**: N/A para esta tanda.
- **Pendientes / límites**: N/A para esta tanda; este mantenimiento documenta la configuración publicada y no ejecuta pruebas.

## Historial de cambios

- 2026-08-09: workflow clonado de "Cancelar turno" (paciente), con
  `cliente_id` reemplazado por `dentista_id`.
- 2026-08-10: activado.
- 2026-09-12/16 (aprox.): el `HTTP Request` directo de borrado en Calendar se
  reemplazó por `Call 'Sincronizar turno con Calendar'`, y se agregó la
  cadena de aviso al paciente (`today's plan/notificacion-acciones-dentista.md`, Función 2).
- 2026-09-24 (L6): índice creado por primera vez. 5 notas movidas por el L0
  revisadas/renumeradas/reescritas (15→01, 16→02, 17→03, 18→04, 19→09), 1
  movida a `_eliminados/` (20, nodo ya no existe), 9 notas nuevas (05-08,
  10-14). Verificado contra n8n en modo `full` (updatedAt
  2026-09-16T22:57:50.479Z).
- 2026-09-25 (L9b): corregido el texto literal del `mensaje` de `Edit Fields`
  (antes `"..."`) y la descripción de `Traer turno → If` con 0 filas (el `If`
  no corre, en vez de "0 filas = vacío"). Verificado contra n8n (modo
  `filtered`).
- 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): `Traer turno` con `alwaysOutputData: true` (cierra el tema 1 de `today's plan/hallazgos-documentacion.md` para este workflow) y `Edit Fields` con mensaje nuevo y `motivo: "turno_no_encontrado"`. Conexiones sin cambios (14/14). Verificado contra n8n (`updatedAt` 2026-10-02T23:55:58.523Z).
- 2026-10-03 (fecha-en-avisos): fecha en lenguaje natural en el aviso; `onError: continueRegularOutput` en los 3 nodos finales de la cadena. Conexiones sin cambios.
- 2026-10-12: tanda-renegociacion; conexiones contrastadas una por una contra la versión publicada. Decisión 2b: cerrar la renegociación evita seguir desviando al paciente al agente de renegociación por un turno cancelado. Va en serie antes de Calendar y del aviso; los sucesores leen el trigger y Traer turno.
