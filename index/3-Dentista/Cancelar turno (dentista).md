# Índice del flujo: Cancelar turno (dentista)

## Visión global

Busca el turno confirmado del dentista, lo cancela, cierra la renegociación pendiente y sincroniza Calendar. Con sync exitosa prepara el aviso al paciente; con fallo de Calendar intenta Telegram y luego prepara el mismo aviso. El Call compartido precede a la confirmación final; la respuesta distingue si el aviso salió (`enviado`) o falló (`enviado === false` o `error`), y en ese caso pide al dentista que avise él al paciente.

- **ID**: `dOYqA4iAM1OVenKT`.
- **Verificación**: n8n-nativo, publicado = borrador; `updatedAt` `2026-11-09T19:32:34.722Z`; versión `49f5a56f-5cfd-44e9-a1d4-30987974fa5f`.

## Nodos principales

- [01-when-executed-by-another-workflow.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/01-when-executed-by-another-workflow.md>) — Recibe los inputs declarados por el llamador.
- [02-traer-turno.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/02-traer-turno.md>) — Busca un turno confirmado del dentista e incluye los datos de contacto del paciente.
- [03-if.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/03-if.md>) — Con turno encontrado continúa la cancelación; sin turno responde turno_no_encontrado.
- [04-update-rows-in-a-table.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/04-update-rows-in-a-table.md>) — Cancela el turno en la base y atribuye el cambio al dentista.
- [05-call-sincronizar-turno-con-calendar.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/05-call-sincronizar-turno-con-calendar.md>) — Sincroniza el turno por id con el workflow compartido de Calendar.
- [06-sync-exitosa-if.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/06-sync-exitosa-if.md>) — Bifurca por sync_exitosa: true continúa el flujo confirmado; false procesa el fallo de Calendar.
- [07-responder-cancelacion-confirmada.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/07-responder-cancelacion-confirmada.md>) — Devuelve la respuesta de negocio definida en sus assignments (el texto avisa si el paciente no pudo ser avisado); nodo terminal.
- [08-send-a-text-message.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/08-send-a-text-message.md>) — Intenta avisar por Telegram del fallo de Calendar y continúa en serie.
- [09-edit-fields.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/09-edit-fields.md>) — Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
- [10-preparar-mensaje-de-cancelacion.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/10-preparar-mensaje-de-cancelacion.md>) — Arma telefono, mensaje con fecha legible y origen para el aviso compartido.
- [11-call-avisar-al-paciente.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/11-call-avisar-al-paciente.md>) — Espera al envío compartido y su resultado; continúa al Responder final aunque el Call falle.
- [12-cerrar-renegociacion-cancelar-dentista.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/12-cerrar-renegociacion-cancelar-dentista.md>) — Cierra como cancelada la renegociación pendiente antes de Calendar.

- [13-mensaje-por-idioma.md](<../../nodos/3-Dentista/Cancelar turno (dentista)/13-mensaje-por-idioma.md>) → Mensaje por idioma: prepara el idioma sin perder los campos del pedido.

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

### Preparar mensaje de cancelación → Mensaje por idioma

- **`Preparar mensaje de cancelación` → `Mensaje por idioma`** (`main`, output 0 → input 0).
  - **Razón**: elegir el idioma antes de generar o enviar la respuesta.
  - **Lógica**: el nodo previo conserva su preparación en español; el siguiente selecciona portugués solo con `pt-BR`.

### Mensaje por idioma

- **`Mensaje por idioma` → `Call 'Avisar al paciente'`** (`main`, output 0 → input 0).
  - **Razón**: entregar el texto y los campos necesarios al siguiente nodo.
  - **Lógica**: conserva los demás campos; usa el mensaje español de entrada como respaldo.

### Call 'Avisar al paciente' → Responder cancelación confirmada

- **`Call 'Avisar al paciente'` → `Responder cancelación confirmada`** (`main`, salida 0 → entrada 0).
  - **Razón**: Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
  - **Lógica**: Salida regular; el `mensaje` del Responder lee `enviado`/`error` de la salida de este Call: si el aviso falló, avisa al dentista que el turno quedó cancelado pero el paciente no fue avisado. Nodo terminal.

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

- **Implementados**: 13 nodos publicados; 13 conexiones contrastadas una por una. Publicado = borrador; `updatedAt: 2026-11-09T19:32:34.722Z`.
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
- 2026-11-09: idioma portugués (4a/4a-2): `Preparar mensaje de cancelación` salida 0 → `Mensaje por idioma` entrada 0; `Mensaje por idioma` salida 0 → `Call 'Avisar al paciente'` entrada 0. Llamadas a otros workflows sin cambios.
- 2026-11-09: 🟠 3 de `today's plan/arreglos-auditoria-26-10.md`: `Responder cancelación confirmada` pasa a mensaje con expresión (aviso enviado vs. "Turno cancelado, pero no se pudo avisar al paciente…"); sin cambios de conexiones (13/13 contrastadas una por una con n8n-nativo). Corregido además el texto de las notas 04 y 05 que seguía diciendo "ramas en paralelo" (en serie desde W6, 2026-10-21) y agregado `idioma_paciente` a las salidas de `Traer turno` en las notas 02-04. Publicado = borrador; versión `49f5a56f-5cfd-44e9-a1d4-30987974fa5f`; `updatedAt` `2026-11-09T19:32:34.722Z`.
