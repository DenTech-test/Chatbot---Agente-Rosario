# Índice del flujo: Reagendar turno (dentista)

## Visión global

Busca el turno del dentista, verifica que sea futuro y revalida el horario. Actualiza el turno, sincroniza Calendar y revierte el horario si falla. Con sync exitosa cierra la renegociación pendiente, prepara el mensaje y espera a Avisar al paciente antes de responder; la confirmación no evalúa la entrega del aviso.

- **ID**: `lY33QUWMDnhzyZMX`.
- **Verificación**: n8n-nativo, publicado = borrador; `updatedAt` `2026-11-09T19:32:34.996Z`; versión publicada `593334e9-65c7-473a-abd6-5d3a9007091d` (21 nodos, 20 conexiones). Incluye el arreglo "hora pasada" (🟠 3 y 4, versión `d2041147` del 09/11) y el idioma portugués (4a/4a-2).

## Nodos principales

- [01-reagendar-turno-trigger.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/01-reagendar-turno-trigger.md>) — Reagendar turno.
- [02-traer-turno.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/02-traer-turno.md>) — Busca un turno confirmado del dentista e incluye los datos de contacto del paciente.
- [03-if-turno-existe.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/03-if-turno-existe.md>) — Con turno encontrado verifica si es futuro; sin turno responde turno_no_encontrado.
- [04-turno-es-futuro-if.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/04-turno-es-futuro-if.md>) — Si es futuro revalida la nueva franja; si ya pasó responde sin moverlo.
- [05-revalidar-slot-libre.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/05-revalidar-slot-libre.md>) — Consulta ocupación y superposición antes de escribir el turno; desde el 2026-11-09 también marca ocupado si la nueva fecha y hora ya pasaron.
- [06-if-slot-libre.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/06-if-slot-libre.md>) — Evalúa ocupado: true rechaza el horario y false permite calcular el nuevo horario.
- [07-horario-no-disponible.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/07-horario-no-disponible.md>) — Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
- [08-duracion-del-tratamiento.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/08-duracion-del-tratamiento.md>) — Consulta duración del tratamiento para calcular la hora de fin.
- [09-calcular-nueva-hora-fin.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/09-calcular-nueva-hora-fin.md>) — Suma la duración a la nueva hora inicial.
- [10-actualizar-turno.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/10-actualizar-turno.md>) — Guarda la nueva fecha y horas con modificado_por dentista.
- [11-call-sincronizar-turno-con-calendar.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/11-call-sincronizar-turno-con-calendar.md>) — Sincroniza el turno por id con el workflow compartido de Calendar.
- [12-sync-exitosa-if.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/12-sync-exitosa-if.md>) — Bifurca por sync_exitosa: true continúa el flujo confirmado; false procesa el fallo de Calendar.
- [13-responder-exito.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/13-responder-exito.md>) — Devuelve la respuesta de negocio definida en sus assignments; nodo terminal. Si el aviso al paciente no salió (`enviado === false` o `error`), el mensaje lo aclara.
- [14-revertir-turno-a-horario-anterior.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/14-revertir-turno-a-horario-anterior.md>) — Si falla Calendar restaura la fecha y horas previas con modificado_por sistema.
- [15-responder-error-de-sincronizacion.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/15-responder-error-de-sincronizacion.md>) — Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
- [16-responder-turno-ya-pasado.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/16-responder-turno-ya-pasado.md>) — Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
- [17-edit-fields.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/17-edit-fields.md>) — Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
- [18-preparar-mensaje-de-reagendado.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/18-preparar-mensaje-de-reagendado.md>) — Arma telefono, mensaje con fecha legible y origen para el aviso compartido.
- [19-call-avisar-al-paciente.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/19-call-avisar-al-paciente.md>) — Espera al envío compartido y su resultado; continúa al Responder final aunque el Call falle.
- [20-cerrar-renegociacion-si-corresponde.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/20-cerrar-renegociacion-si-corresponde.md>) — Cierra como resuelta la renegociación antes de preparar el aviso.

- [21-mensaje-por-idioma.md](<../../nodos/3-Dentista/Reagendar turno (dentista)/21-mensaje-por-idioma.md>) → Mensaje por idioma: prepara el idioma sin perder los campos del pedido.

## Conexiones y lógica

### Reagendar turno → Traer turno

- **`Reagendar turno` → `Traer turno`** (`main`, salida 0 → entrada 0).
  - **Razón**: Busca un turno confirmado del dentista e incluye los datos de contacto del paciente.
  - **Lógica**: Salida regular; Busca un turno confirmado del dentista e incluye los datos de contacto del paciente.

### Traer turno → If: ¿turno existe?

- **`Traer turno` → `If: ¿turno existe?`** (`main`, salida 0 → entrada 0).
  - **Razón**: Con turno encontrado verifica si es futuro; sin turno responde turno_no_encontrado.
  - **Lógica**: Salida regular; Con turno encontrado verifica si es futuro; sin turno responde turno_no_encontrado.

### If: ¿turno existe? → ¿Turno es futuro?

- **`If: ¿turno existe?` → `¿Turno es futuro?`** (`main`, salida 0 → entrada 0).
  - **Razón**: Si es futuro revalida la nueva franja; si ya pasó responde sin moverlo.
  - **Lógica**: Rama true; condición literal: `={{ $json.dentista_id }}` / `string.notEmpty`.

### ¿Turno es futuro? → Revalidar slot libre

- **`¿Turno es futuro?` → `Revalidar slot libre`** (`main`, salida 0 → entrada 0).
  - **Razón**: Consulta ocupación y superposición antes de escribir el turno.
  - **Lógica**: Rama true; condición literal: `={{ $json.es_futuro }}` / `boolean.true`.

### Revalidar slot libre → If: ¿Slot libre?

- **`Revalidar slot libre` → `If: ¿Slot libre?`** (`main`, salida 0 → entrada 0).
  - **Razón**: Evalúa ocupado: true rechaza el horario y false permite calcular el nuevo horario. Desde el 2026-11-09 `ocupado` es true también si la nueva hora ya pasó.
  - **Lógica**: Salida regular; Evalúa ocupado: true rechaza el horario y false permite calcular el nuevo horario.

### If: ¿Slot libre? → horario no disponible

- **`If: ¿Slot libre?` → `horario no disponible`** (`main`, salida 0 → entrada 0).
  - **Razón**: Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
  - **Lógica**: Rama true; condición literal: `={{$json.ocupado}}` / `boolean.true`.

### If: ¿Slot libre? → Duración del tratamiento

- **`If: ¿Slot libre?` → `Duración del tratamiento`** (`main`, salida 1 → entrada 0).
  - **Razón**: Consulta duración del tratamiento para calcular la hora de fin.
  - **Lógica**: Rama false; condición literal: `={{$json.ocupado}}` / `boolean.true`.

### Duración del tratamiento → Calcular nueva_hora_fin

- **`Duración del tratamiento` → `Calcular nueva_hora_fin`** (`main`, salida 0 → entrada 0).
  - **Razón**: Suma la duración a la nueva hora inicial.
  - **Lógica**: Salida regular; Suma la duración a la nueva hora inicial.

### Calcular nueva_hora_fin → Actualizar turno

- **`Calcular nueva_hora_fin` → `Actualizar turno`** (`main`, salida 0 → entrada 0).
  - **Razón**: Guarda la nueva fecha y horas con modificado_por dentista.
  - **Lógica**: Salida regular; Guarda la nueva fecha y horas con modificado_por dentista.

### Actualizar turno → Call 'Sincronizar turno con Calendar'

- **`Actualizar turno` → `Call 'Sincronizar turno con Calendar'`** (`main`, salida 0 → entrada 0).
  - **Razón**: Sincroniza el turno por id con el workflow compartido de Calendar.
  - **Lógica**: Salida regular; Sincroniza el turno por id con el workflow compartido de Calendar.

### Call 'Sincronizar turno con Calendar' → ¿Sync exitosa?

- **`Call 'Sincronizar turno con Calendar'` → `¿Sync exitosa?`** (`main`, salida 0 → entrada 0).
  - **Razón**: Bifurca por sync_exitosa: true continúa el flujo confirmado; false procesa el fallo de Calendar.
  - **Lógica**: Salida regular; Bifurca por sync_exitosa: true continúa el flujo confirmado; false procesa el fallo de Calendar.

### ¿Sync exitosa? → Cerrar renegociación si corresponde

- **`¿Sync exitosa?` → `Cerrar renegociación si corresponde`** (`main`, salida 0 → entrada 0).
  - **Razón**: Cierra como resuelta la renegociación antes de preparar el aviso.
  - **Lógica**: Rama true; condición literal: `={{ $json.sync_exitosa }}` / `boolean.true`.

### Cerrar renegociación si corresponde → Preparar mensaje de reagendado

- **`Cerrar renegociación si corresponde` → `Preparar mensaje de reagendado`** (`main`, salida 0 → entrada 0).
  - **Razón**: Arma telefono, mensaje con fecha legible y origen para el aviso compartido.
  - **Lógica**: Salida regular; Arma telefono, mensaje con fecha legible y origen para el aviso compartido.

### Preparar mensaje de reagendado → Mensaje por idioma

- **`Preparar mensaje de reagendado` → `Mensaje por idioma`** (`main`, output 0 → input 0).
  - **Razón**: elegir el idioma antes de generar o enviar la respuesta.
  - **Lógica**: el nodo previo conserva su preparación en español; el siguiente selecciona portugués solo con `pt-BR`.

### Mensaje por idioma → Call 'Avisar al paciente'

- **`Mensaje por idioma` → `Call 'Avisar al paciente'`** (`main`, output 0 → input 0).
  - **Razón**: entregar el texto y los campos necesarios al siguiente nodo.
  - **Lógica**: conserva los demás campos; usa el mensaje español de entrada como respaldo.

### Call 'Avisar al paciente' → Responder éxito

- **`Call 'Avisar al paciente'` → `Responder éxito`** (`main`, salida 0 → entrada 0).
  - **Razón**: Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
  - **Lógica**: Salida regular; Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.

### ¿Sync exitosa? → Revertir turno a horario anterior

- **`¿Sync exitosa?` → `Revertir turno a horario anterior`** (`main`, salida 1 → entrada 0).
  - **Razón**: Si falla Calendar restaura la fecha y horas previas con modificado_por sistema.
  - **Lógica**: Rama false; condición literal: `={{ $json.sync_exitosa }}` / `boolean.true`.

### Revertir turno a horario anterior → Responder error de sincronización

- **`Revertir turno a horario anterior` → `Responder error de sincronización`** (`main`, salida 0 → entrada 0).
  - **Razón**: Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
  - **Lógica**: Salida regular; Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.

### ¿Turno es futuro? → Responder turno ya pasado

- **`¿Turno es futuro?` → `Responder turno ya pasado`** (`main`, salida 1 → entrada 0).
  - **Razón**: Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
  - **Lógica**: Rama false; condición literal: `={{ $json.es_futuro }}` / `boolean.true`.

### If: ¿turno existe? → Edit Fields

- **`If: ¿turno existe?` → `Edit Fields`** (`main`, salida 1 → entrada 0).
  - **Razón**: Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
  - **Lógica**: Rama false; condición literal: `={{ $json.dentista_id }}` / `string.notEmpty`.

## Llamadas a otros workflows

| Nodo | Workflow llamado (ID) | Espera / finalidad |
|---|---|---|
| `Call 'Sincronizar turno con Calendar'` | `EiYAShjmkhLNSSpj` | `waitForSubWorkflow`: no configurado (predeterminado: espera); Sincroniza el turno por id con el workflow compartido de Calendar. |
| `Call 'Avisar al paciente'` | `JZEfWBgoX5MWKhxJ` | `waitForSubWorkflow`: true; Espera al envío compartido y su resultado; continúa al Responder final aunque el Call falle. |

## Estado actual del flujo

- **Implementados**: 21 nodos publicados; 20 conexiones contrastadas una por una (todas las de la sección anterior). Publicado = borrador; `updatedAt: 2026-11-09T19:32:34.996Z`; versión `593334e9-65c7-473a-abd6-5d3a9007091d`.
- **En desarrollo**: N/A en este alcance documental.
- **Pendientes**: N/A para las conexiones de este lote. Los riesgos de comportamiento se conservan en las notas de nodo; no se modificó n8n.

## Historial de cambios

- 2026-08-09: workflow clonado de "Reagendar turno" (paciente), con
  `cliente_id` reemplazado por `dentista_id`.
- 2026-08-10: activado.
- Fecha exacta no registrada (posterior al 08-10): agregado `¿Turno es
  futuro?`/`Responder turno ya pasado`, igual que en el original de pacientes.
- 2026-09-12/16 (aprox.): el `HTTP Request` directo de actualización en
  Calendar (`Actualizar evento`, PATCH) se reemplazó por `Call 'Sincronizar
  turno con Calendar'` con reversión (`Revertir turno a horario anterior`) si
  falla, y se agregó la cadena de aviso al paciente
  (`today's plan/notificacion-acciones-dentista.md`, Función 3).
- 2026-09-24 (L6): índice creado por primera vez. 10 notas movidas por el L0
  revisadas/renumeradas (21→01, 22→02, 23→03, 24→17, 25→05, 26→06, 27→07,
  28→08, 29→09, 30→10), 1 movida a `_eliminados/` (31, nodo ya no existe), 11
  notas nuevas (04, 11-16, 18-22). Verificado contra n8n en modo `full`
  (updatedAt 2026-09-16T22:54:36.622Z).
- 2026-09-25 (L9b): corregido "0 filas = vacío" por "con 0 filas el `If` no
  corre (sin `alwaysOutputData`)", mismo ajuste que el L5b aplicó a
  "Reagendar turno" (paciente).
- 2026-09-28 (L11): revisado contra n8n (`updatedAt` 2026-09-26T18:36:14.418Z): 22/22 nodos y 21/21 conexiones sin cambios; la corrección de zona horaria de `Traer turno` (`es_futuro`) ya estaba documentada.
- 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): `Traer turno` con `alwaysOutputData: true` (cierra el tema 1 de `today's plan/hallazgos-documentacion.md` para este workflow) y `Edit Fields` con mensaje nuevo (`No encontré ese turno como vigente en tu agenda: puede que ya se haya cancelado o movido.`) y `motivo: "turno_no_encontrado"`. Conexiones sin cambios (21/21). Verificado contra n8n (`updatedAt` 2026-10-02T23:55:58.842Z).
- 2026-10-03 (fecha-en-avisos): fecha en lenguaje natural en el aviso y en `Responder turno ya pasado`; `onError: continueRegularOutput` en los 3 nodos finales de la cadena. Conexiones sin cambios.
- 2026-10-12: tanda-renegociacion; conexiones contrastadas una por una contra la versión publicada. Decisión 2b: cerrar la renegociación impide que el cron cancele a las 72 h el turno que el dentista acaba de mover. Va en serie antes de la respuesta y del aviso; los sucesores leen el trigger y Traer turno, no dependen de su $json.
- 2026-10-25: W4 de respuesta-subworkflows-y-horario, publicado el 2026-10-21 15:07 UTC: recableado en serie con `Responder…` al final. 22/22 conexiones contrastadas una por una con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-20T23:01:44.963Z`.
- 2026-10-26: pase final del lote 45/52/53; notas vigentes por ID, numeración y todas las conexiones cotejadas contra la versión publicada.
- 2026-11-09: idioma portugués (4a/4a-2): `Preparar mensaje de reagendado` salida 0 → `Mensaje por idioma` entrada 0; `Mensaje por idioma` salida 0 → `Call 'Avisar al paciente'` entrada 0. Llamadas a otros workflows sin cambios.
- 2026-11-09 (🟠 3 y 4 de `today's plan/arreglos-auditoria-26-10.md`, publicados el 09/11 con OK de Dueño, según el plan versión `d2041147`): `Revalidar slot libre` termina en `OR (($2::date + $3::time) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')) AS ocupado` (rechaza horas ya pasadas con el mensaje de `horario no disponible`) y `Responder éxito` avisa si el paciente no recibió el aviso (`enviado === false` o `error`). Conexiones sin cambios (20/20 cotejadas una por una con n8n-nativo; 21 nodos; publicado = borrador; `updatedAt` `2026-11-09T19:32:34.996Z`, versión `593334e9-65c7-473a-abd6-5d3a9007091d`). Corregida la versión del encabezado (decía `4c5578d9`, que era la publicada antes del 09/11).
