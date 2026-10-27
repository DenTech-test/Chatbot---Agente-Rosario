# Índice del flujo: Cancelar turno (dentista)

## Visión global

Busca el turno confirmado del dentista, lo cancela, cierra la renegociación pendiente y sincroniza Calendar. Con sync exitosa prepara el aviso al paciente; con fallo de Calendar intenta Telegram y luego prepara el mismo aviso. El Call compartido precede a la confirmación final; la respuesta no evalúa si el aviso fue entregado.

- **ID**: `dOYqA4iAM1OVenKT`.
- **Verificación**: n8n-nativo, publicado = borrador; `updatedAt` `2026-10-25T22:53:51.241Z`; versión `ab86923b-5bd1-4b0a-9a66-4923fd28dde6`.

## Nodos principales

- [01-when-executed-by-another-workflow.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/01-when-executed-by-another-workflow.md>) — Recibe los inputs declarados por el llamador.
- [02-traer-turno.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/02-traer-turno.md>) — Busca un turno confirmado del dentista e incluye los datos de contacto del paciente.
- [03-if.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/03-if.md>) — Con turno encontrado continúa la cancelación; sin turno responde turno_no_encontrado.
- [04-update-rows-in-a-table.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/04-update-rows-in-a-table.md>) — Cancela el turno en la base y atribuye el cambio al dentista.
- [05-call-sincronizar-turno-con-calendar.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/05-call-sincronizar-turno-con-calendar.md>) — Sincroniza el turno por id con el workflow compartido de Calendar.
- [06-sync-exitosa-if.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/06-sync-exitosa-if.md>) — Bifurca por sync_exitosa: true continúa el flujo confirmado; false procesa el fallo de Calendar.
- [07-responder-cancelacion-confirmada.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/07-responder-cancelacion-confirmada.md>) — Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
- [08-send-a-text-message.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/08-send-a-text-message.md>) — Intenta avisar por Telegram del fallo de Calendar y continúa en serie.
- [09-edit-fields.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/09-edit-fields.md>) — Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
- [10-preparar-mensaje-de-cancelacion.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/10-preparar-mensaje-de-cancelacion.md>) — Arma telefono, mensaje con fecha legible y origen para el aviso compartido.
- [11-call-avisar-al-paciente.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/11-call-avisar-al-paciente.md>) — Espera al envío compartido y su resultado; continúa al Responder final aunque el Call falle.
- [12-cerrar-renegociacion-cancelar-dentista.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/12-cerrar-renegociacion-cancelar-dentista.md>) — Cierra como cancelada la renegociación pendiente antes de Calendar.

## Conexiones y lógica

### When Executed by Another Workflow → Traer turno

- **`When Executed by Another Workflow` → `Traer turno`** (`main`, salida 0 → entrada 0).
  - **Razón**: Busca un turno confirmado del dentista e incluye los datos de contacto del paciente.
  - **Lógica**: Salida regular; Busca un turno confirmado del dentista e incluye los datos de contacto del paciente.

### Traer turno → If

- **`Traer turno` → `If`** (`main`, salida 0 → entrada 0).
  - **Razón**: Con turno encontrado continúa la cancelación; sin turno responde turno_no_encontrado.
  - **Lógica**: Salida regular; Con turno encontrado continúa la cancelación; sin turno responde turno_no_encontrado.

### If → Update rows in a table

- **`If` → `Update rows in a table`** (`main`, salida 0 → entrada 0).
  - **Razón**: Cancela el turno en la base y atribuye el cambio al dentista.
  - **Lógica**: Rama true; condición literal: `={{ $json.dentista_id }}` / `string.notEmpty`.

### Update rows in a table → Cerrar renegociación (cancelar dentista)

- **`Update rows in a table` → `Cerrar renegociación (cancelar dentista)`** (`main`, salida 0 → entrada 0).
  - **Razón**: Cierra como cancelada la renegociación pendiente antes de Calendar.
  - **Lógica**: Salida regular; Cierra como cancelada la renegociación pendiente antes de Calendar.

### Cerrar renegociación (cancelar dentista) → Call 'Sincronizar turno con Calendar'

- **`Cerrar renegociación (cancelar dentista)` → `Call 'Sincronizar turno con Calendar'`** (`main`, salida 0 → entrada 0).
  - **Razón**: Sincroniza el turno por id con el workflow compartido de Calendar.
  - **Lógica**: Salida regular; Sincroniza el turno por id con el workflow compartido de Calendar.

### Call 'Sincronizar turno con Calendar' → ¿Sync exitosa?

- **`Call 'Sincronizar turno con Calendar'` → `¿Sync exitosa?`** (`main`, salida 0 → entrada 0).
  - **Razón**: Bifurca por sync_exitosa: true continúa el flujo confirmado; false procesa el fallo de Calendar.
  - **Lógica**: Salida regular; Bifurca por sync_exitosa: true continúa el flujo confirmado; false procesa el fallo de Calendar.

### ¿Sync exitosa? → Preparar mensaje de cancelación

- **`¿Sync exitosa?` → `Preparar mensaje de cancelación`** (`main`, salida 0 → entrada 0).
  - **Razón**: Arma telefono, mensaje con fecha legible y origen para el aviso compartido.
  - **Lógica**: Rama true; condición literal: `={{ $json.sync_exitosa }}` / `boolean.true`.

### Preparar mensaje de cancelación → Call 'Avisar al paciente'

- **`Preparar mensaje de cancelación` → `Call 'Avisar al paciente'`** (`main`, salida 0 → entrada 0).
  - **Razón**: Espera al envío compartido y su resultado; continúa al Responder final aunque el Call falle.
  - **Lógica**: Salida regular; Espera al envío compartido y su resultado; continúa al Responder final aunque el Call falle.

### Call 'Avisar al paciente' → Responder cancelación confirmada

- **`Call 'Avisar al paciente'` → `Responder cancelación confirmada`** (`main`, salida 0 → entrada 0).
  - **Razón**: Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
  - **Lógica**: Salida regular; Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.

### ¿Sync exitosa? → Send a text message

- **`¿Sync exitosa?` → `Send a text message`** (`main`, salida 1 → entrada 0).
  - **Razón**: Intenta avisar por Telegram del fallo de Calendar y continúa en serie.
  - **Lógica**: Rama false; condición literal: `={{ $json.sync_exitosa }}` / `boolean.true`.

### Send a text message → Preparar mensaje de cancelación

- **`Send a text message` → `Preparar mensaje de cancelación`** (`main`, salida 0 → entrada 0).
  - **Razón**: Arma telefono, mensaje con fecha legible y origen para el aviso compartido.
  - **Lógica**: Salida regular; Arma telefono, mensaje con fecha legible y origen para el aviso compartido.

### If → Edit Fields

- **`If` → `Edit Fields`** (`main`, salida 1 → entrada 0).
  - **Razón**: Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
  - **Lógica**: Rama false; condición literal: `={{ $json.dentista_id }}` / `string.notEmpty`.

## Llamadas a otros workflows

| Nodo | Workflow llamado (ID) | Espera / finalidad |
|---|---|---|
| `Call 'Sincronizar turno con Calendar'` | `EiYAShjmkhLNSSpj` | `waitForSubWorkflow`: no configurado (predeterminado: espera); Sincroniza el turno por id con el workflow compartido de Calendar. |
| `Call 'Avisar al paciente'` | `JZEfWBgoX5MWKhxJ` | `waitForSubWorkflow`: true; Espera al envío compartido y su resultado; continúa al Responder final aunque el Call falle. |

## Estado actual del flujo

- **Implementados**: 12 nodos publicados y 12 conexiones contrastadas una por una.
- **En desarrollo**: N/A en este alcance documental.
- **Pendientes**: N/A para las conexiones de este lote. Los riesgos de comportamiento se conservan en las notas de nodo; no se modificó n8n.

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
- 2026-10-25: W6 de respuesta-subworkflows-y-horario, publicado el 2026-10-21 15:07 UTC: recableado en serie con `Responder…` al final. 15/15 conexiones contrastadas una por una con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-20T23:02:01.640Z`.
- 2026-10-26: pase final del lote 45/52/53; notas vigentes por ID, numeración y todas las conexiones cotejadas contra la versión publicada.
