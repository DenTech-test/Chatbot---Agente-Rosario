# Índice del flujo: Agendar turno (dentista)

## Visión global

Agenda o reactiva un turno para un paciente, revalida disponibilidad y sincroniza Calendar. Después consulta los datos de contacto, prepara el mensaje y espera a `Avisar al paciente`. La respuesta conserva el éxito del turno y advierte si el envío al paciente falló; `ok_sin_memoria` conserva el éxito normal.

- **ID**: `2LPXRyLlHfLdU4lH`.
- **Verificación**: n8n-nativo, publicado = borrador; `updatedAt` `2026-11-09T19:32:33.724Z`; versión `1df35715-1a30-4dc1-86bf-2c4855506673`.

## Nodos principales

- [01-agendar-turno-trigger.md](<../../nodos/3-Dentista/Agendar turno (dentista)/01-agendar-turno-trigger.md>) — Recibe paciente, dentista, tratamiento, fecha y hora para agendar.
- [02-revalidar-slot-libre.md](<../../nodos/3-Dentista/Agendar turno (dentista)/02-revalidar-slot-libre.md>) — Consulta ocupación, superposición y hora ya pasada antes de escribir el turno.
- [03-slot-libre-if.md](<../../nodos/3-Dentista/Agendar turno (dentista)/03-slot-libre-if.md>) — Evalúa ocupado: true (turno superpuesto u hora ya pasada) rechaza el horario y false permite buscar un reintento previo.
- [04-responder-no-dispobible.md](<../../nodos/3-Dentista/Agendar turno (dentista)/04-responder-no-dispobible.md>) — Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
- [05-buscar-turno-error-existente.md](<../../nodos/3-Dentista/Agendar turno (dentista)/05-buscar-turno-error-existente.md>) — Busca una fila error del mismo paciente, dentista, tratamiento, fecha y hora.
- [06-existe-turno-error-previo-if.md](<../../nodos/3-Dentista/Agendar turno (dentista)/06-existe-turno-error-previo-if.md>) — Con id reutiliza la fila error; sin id consulta el tratamiento.
- [07-reactiva-turno-existente.md](<../../nodos/3-Dentista/Agendar turno (dentista)/07-reactiva-turno-existente.md>) — Pasa el turno error a confirmado y devuelve su id.
- [08-preparar-id-para-sync.md](<../../nodos/3-Dentista/Agendar turno (dentista)/08-preparar-id-para-sync.md>) — Unifica el id obtenido por inserción o reactivación.
- [09-call-sincronizar-turno-con-calendar.md](<../../nodos/3-Dentista/Agendar turno (dentista)/09-call-sincronizar-turno-con-calendar.md>) — Sincroniza el turno por id con el workflow compartido de Calendar.
- [10-sync-exitosa-if.md](<../../nodos/3-Dentista/Agendar turno (dentista)/10-sync-exitosa-if.md>) — Bifurca por sync_exitosa: true continúa el flujo confirmado; false procesa el fallo de Calendar.
- [11-responder-exito.md](<../../nodos/3-Dentista/Agendar turno (dentista)/11-responder-exito.md>) — Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
- [12-marcar-turno-con-error-de-sync.md](<../../nodos/3-Dentista/Agendar turno (dentista)/12-marcar-turno-con-error-de-sync.md>) — Marca estado error y modificado_por sistema por el id unificado.
- [13-responder-error-de-sincronizacion.md](<../../nodos/3-Dentista/Agendar turno (dentista)/13-responder-error-de-sincronizacion.md>) — Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
- [14-send-a-text-message.md](<../../nodos/3-Dentista/Agendar turno (dentista)/14-send-a-text-message.md>) — Intenta avisar por Telegram del fallo de Calendar y continúa en serie.
- [15-duracion-del-tratamiento.md](<../../nodos/3-Dentista/Agendar turno (dentista)/15-duracion-del-tratamiento.md>) — Consulta duración del tratamiento para calcular la hora de fin.
- [16-calcular-hora-fin.md](<../../nodos/3-Dentista/Agendar turno (dentista)/16-calcular-hora-fin.md>) — Suma la duración a la hora inicial.
- [17-insertar-turno.md](<../../nodos/3-Dentista/Agendar turno (dentista)/17-insertar-turno.md>) — Inserta el turno confirmado atribuido al rol que lo solicitó.
- [18-traer-datos-de-contacto.md](<../../nodos/3-Dentista/Agendar turno (dentista)/18-traer-datos-de-contacto.md>) — Consulta teléfono y nombres del paciente y dentista.
- [19-preparar-mensaje-de-agendado.md](<../../nodos/3-Dentista/Agendar turno (dentista)/19-preparar-mensaje-de-agendado.md>) — Arma telefono, mensaje con fecha legible y origen para el aviso compartido.
- [20-call-avisar-al-paciente.md](<../../nodos/3-Dentista/Agendar turno (dentista)/20-call-avisar-al-paciente.md>) — Espera al envío compartido y su resultado; continúa al Responder final aunque el Call falle.
- [21-tratamiento-existe-if.md](<../../nodos/3-Dentista/Agendar turno (dentista)/21-tratamiento-existe-if.md>) — Con duración presente calcula el fin; sin duración devuelve tratamiento_no_encontrado.
- [22-responder-tratamiento-no-encontrado.md](<../../nodos/3-Dentista/Agendar turno (dentista)/22-responder-tratamiento-no-encontrado.md>) — Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.

- [23-mensaje-por-idioma.md](<../../nodos/3-Dentista/Agendar turno (dentista)/23-mensaje-por-idioma.md>) → Mensaje por idioma: prepara el idioma sin perder los campos del pedido.

## Conexiones y lógica

### Agendar turno → Revalidar slot libre

- **`Agendar turno` → `Revalidar slot libre`** (`main`, salida 0 → entrada 0).
  - **Razón**: Consulta ocupación, superposición y hora ya pasada antes de escribir el turno.
  - **Lógica**: Salida regular; Consulta ocupación, superposición y hora ya pasada antes de escribir el turno.

### Revalidar slot libre → ¿Slot libre?

- **`Revalidar slot libre` → `¿Slot libre?`** (`main`, salida 0 → entrada 0).
  - **Razón**: Evalúa ocupado: true (turno superpuesto u hora ya pasada) rechaza el horario y false permite buscar un reintento previo.
  - **Lógica**: Salida regular; `ocupado` sale `true` si hay un turno confirmado superpuesto o si fecha + hora pedidas son iguales o anteriores a la hora actual de Argentina (desde 2026-11-09); en ambos casos el destino es el mismo rechazo.

### ¿Slot libre? → Responder no dispobible

- **`¿Slot libre?` → `Responder no dispobible`** (`main`, salida 0 → entrada 0).
  - **Razón**: Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
  - **Lógica**: Rama true; condición literal: `={{$json.ocupado}}` / `boolean.true`.

### ¿Slot libre? → Buscar turno error existente

- **`¿Slot libre?` → `Buscar turno error existente`** (`main`, salida 1 → entrada 0).
  - **Razón**: Busca una fila error del mismo paciente, dentista, tratamiento, fecha y hora.
  - **Lógica**: Rama false; condición literal: `={{$json.ocupado}}` / `boolean.true`.

### Buscar turno error existente → ¿existe turno error previo?

- **`Buscar turno error existente` → `¿existe turno error previo?`** (`main`, salida 0 → entrada 0).
  - **Razón**: Con id reutiliza la fila error; sin id consulta el tratamiento.
  - **Lógica**: Salida regular; Con id reutiliza la fila error; sin id consulta el tratamiento.

### ¿existe turno error previo? → Reactiva turno existente

- **`¿existe turno error previo?` → `Reactiva turno existente`** (`main`, salida 0 → entrada 0).
  - **Razón**: Pasa el turno error a confirmado y devuelve su id.
  - **Lógica**: Rama true; condición literal: `={{ $json.id ? String($json.id) : '' }}` / `string.notEmpty`.

### Reactiva turno existente → Preparar id para sync

- **`Reactiva turno existente` → `Preparar id para sync`** (`main`, salida 0 → entrada 0).
  - **Razón**: Unifica el id obtenido por inserción o reactivación.
  - **Lógica**: Salida regular; Unifica el id obtenido por inserción o reactivación.

### Preparar id para sync → Call 'Sincronizar turno con Calendar'

- **`Preparar id para sync` → `Call 'Sincronizar turno con Calendar'`** (`main`, salida 0 → entrada 0).
  - **Razón**: Sincroniza el turno por id con el workflow compartido de Calendar.
  - **Lógica**: Salida regular; Sincroniza el turno por id con el workflow compartido de Calendar.

### Call 'Sincronizar turno con Calendar' → ¿Sync exitosa?

- **`Call 'Sincronizar turno con Calendar'` → `¿Sync exitosa?`** (`main`, salida 0 → entrada 0).
  - **Razón**: Bifurca por sync_exitosa: true continúa el flujo confirmado; false procesa el fallo de Calendar.
  - **Lógica**: Salida regular; Bifurca por sync_exitosa: true continúa el flujo confirmado; false procesa el fallo de Calendar.

### ¿Sync exitosa? → Traer datos de contacto

- **`¿Sync exitosa?` → `Traer datos de contacto`** (`main`, salida 0 → entrada 0).
  - **Razón**: Consulta teléfono y nombres del paciente y dentista.
  - **Lógica**: Rama true; condición literal: `={{ $json.sync_exitosa }}` / `boolean.true`.

### Traer datos de contacto → Preparar mensaje de agendado

- **`Traer datos de contacto` → `Preparar mensaje de agendado`** (`main`, salida 0 → entrada 0).
  - **Razón**: Arma telefono, mensaje con fecha legible y origen para el aviso compartido.
  - **Lógica**: Salida regular; Arma telefono, mensaje con fecha legible y origen para el aviso compartido.

### Preparar mensaje de agendado → Mensaje por idioma

- **`Preparar mensaje de agendado` → `Mensaje por idioma`** (`main`, output 0 → input 0).
  - **Razón**: elegir el idioma antes de generar o enviar la respuesta.
  - **Lógica**: el nodo previo conserva su preparación en español; el siguiente selecciona portugués solo con `pt-BR`.

### Mensaje por idioma

- **`Mensaje por idioma` → `Call 'Avisar al paciente'`** (`main`, output 0 → input 0).
  - **Razón**: entregar el texto y los campos necesarios al siguiente nodo.
  - **Lógica**: conserva los demás campos; usa el mensaje español de entrada como respaldo.

### Call 'Avisar al paciente' → Responder éxito

- **`Call 'Avisar al paciente'` → `Responder éxito`** (`main`, salida 0 → entrada 0).
  - **Razón**: Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
  - **Lógica**: Salida regular; Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.

### ¿Sync exitosa? → Marcar turno con error de sync

- **`¿Sync exitosa?` → `Marcar turno con error de sync`** (`main`, salida 1 → entrada 0).
  - **Razón**: Marca estado error y modificado_por sistema por el id unificado.
  - **Lógica**: Rama false; condición literal: `={{ $json.sync_exitosa }}` / `boolean.true`.

### Marcar turno con error de sync → Send a text message

- **`Marcar turno con error de sync` → `Send a text message`** (`main`, salida 0 → entrada 0).
  - **Razón**: Intenta avisar por Telegram del fallo de Calendar y continúa en serie.
  - **Lógica**: Salida regular; Intenta avisar por Telegram del fallo de Calendar y continúa en serie.

### Send a text message → Responder error de sincronización

- **`Send a text message` → `Responder error de sincronización`** (`main`, salida 0 → entrada 0).
  - **Razón**: Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
  - **Lógica**: Salida regular; Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.

### ¿existe turno error previo? → Duración del tratamiento

- **`¿existe turno error previo?` → `Duración del tratamiento`** (`main`, salida 1 → entrada 0).
  - **Razón**: Consulta duración del tratamiento para calcular la hora de fin.
  - **Lógica**: Rama false; condición literal: `={{ $json.id ? String($json.id) : '' }}` / `string.notEmpty`.

### Duración del tratamiento → ¿Tratamiento existe?

- **`Duración del tratamiento` → `¿Tratamiento existe?`** (`main`, salida 0 → entrada 0).
  - **Razón**: Con duración presente calcula el fin; sin duración devuelve tratamiento_no_encontrado.
  - **Lógica**: Salida regular; Con duración presente calcula el fin; sin duración devuelve tratamiento_no_encontrado.

### ¿Tratamiento existe? → Calcular hora_fin

- **`¿Tratamiento existe?` → `Calcular hora_fin`** (`main`, salida 0 → entrada 0).
  - **Razón**: Suma la duración a la hora inicial.
  - **Lógica**: Rama true; condición literal: `={{ $json.duracion_minutos }}` / `number.exists`.

### Calcular hora_fin → Insertar turno

- **`Calcular hora_fin` → `Insertar turno`** (`main`, salida 0 → entrada 0).
  - **Razón**: Inserta el turno confirmado atribuido al rol que lo solicitó.
  - **Lógica**: Salida regular; Inserta el turno confirmado atribuido al rol que lo solicitó.

### Insertar turno → Preparar id para sync

- **`Insertar turno` → `Preparar id para sync`** (`main`, salida 0 → entrada 0).
  - **Razón**: Unifica el id obtenido por inserción o reactivación.
  - **Lógica**: Salida regular; Unifica el id obtenido por inserción o reactivación.

### ¿Tratamiento existe? → Responder tratamiento no encontrado

- **`¿Tratamiento existe?` → `Responder tratamiento no encontrado`** (`main`, salida 1 → entrada 0).
  - **Razón**: Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
  - **Lógica**: Rama false; condición literal: `={{ $json.duracion_minutos }}` / `number.exists`.

## Llamadas a otros workflows

| Nodo | Workflow llamado (ID) | Espera / finalidad |
|---|---|---|
| `Call 'Sincronizar turno con Calendar'` | `EiYAShjmkhLNSSpj` | `waitForSubWorkflow`: no configurado (predeterminado: espera); Sincroniza el turno por id con el workflow compartido de Calendar. |
| `Call 'Avisar al paciente'` | `JZEfWBgoX5MWKhxJ` | `waitForSubWorkflow`: true; Espera al envío compartido y su resultado; continúa al Responder final aunque el Call falle. |

## Estado actual del flujo

- **Implementados**: 23 nodos publicados; 23 conexiones contrastadas una por una. Publicado = borrador; versión `1df35715-1a30-4dc1-86bf-2c4855506673`; `updatedAt: 2026-11-09T19:32:33.724Z`.
- **En desarrollo**: N/A en este alcance documental.
- **Pendientes**: N/A para las conexiones de este lote. Los riesgos de comportamiento se conservan en las notas de nodo; no se modificó n8n.

## Historial de cambios

- 2026-09-12: workflow creado, clonando "Agendar turno" (`mzjO31ZGj9opz0d4`)
  y agregando la cadena de aviso al paciente
  (`today's plan/notificacion-acciones-dentista.md`, Función 1).
- 2026-09-24 (L6): índice creado por primera vez, junto con las 23 notas de
  nodo. Verificado contra n8n en modo `full` (updatedAt 2026-09-16T22:56:46.090Z).
- 2026-10-03 (fecha-en-avisos): texto del aviso con fecha en lenguaje natural; `onError: continueRegularOutput` en los 3 nodos finales de la cadena. Conexiones sin cambios.
- 2026-10-06 (tanda 1): conexiones contrastadas una por una contra la versión
  publicada `1238d9a0-c31f-4b7b-9ffe-777920fb7426` (updatedAt 2026-10-06T22:18:23.817Z);
  nodos nuevos y respuestas para resultados vacíos documentados.
- 2026-10-25: W2 de respuesta-subworkflows-y-horario, publicado el 2026-10-21 15:07 UTC: recableado en serie con `Responder…` al final. 25/25 conexiones contrastadas una por una con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-20T23:01:29.582Z`.
- 2026-10-26: pase final del lote 45/52/53; notas vigentes por ID, numeración y todas las conexiones cotejadas contra la versión publicada.
- 2026-11-09: idioma portugués (4a/4a-2): `Preparar mensaje de agendado` salida 0 → `Mensaje por idioma` entrada 0; `Mensaje por idioma` salida 0 → `Call 'Avisar al paciente'` entrada 0. Llamadas a otros workflows sin cambios.
- 2026-11-09 (🟠 3 y 4, hora pasada): `Revalidar slot libre` termina en `OR (($2::date + $3::time) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')) AS ocupado`, así que `¿Slot libre?` también rechaza horas ya pasadas con "Ese horario ya no está disponible". Conexiones sin cambios: se recontrastaron las 23 una por una contra n8n-nativo (23 nodos, publicado = borrador, versión `1df35715-1a30-4dc1-86bf-2c4855506673`, `updatedAt` `2026-11-09T19:32:33.724Z`). Corregida la versión citada en "Visión global" (decía `1b52287d…`).
