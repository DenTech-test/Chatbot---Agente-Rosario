# Índice del flujo: Agendar turno

## Visión global

Agenda o reactiva un turno del paciente, revalida superposición, bloqueos y horario de atención y sincroniza Calendar. En caso de éxito lanza Avisar cambio al dentista sin esperar a que termine, y devuelve la confirmación al Cerebro. Si falla Calendar marca error, intenta Telegram y responde el fallo de sincronización.

- **ID**: `mzjO31ZGj9opz0d4`.
- **Verificación**: n8n-nativo, publicado = borrador; `updatedAt` `2026-10-25T23:57:13.094Z`; versión `88cfcdce-4b18-4844-a7f1-8caa4a5bb289`.

## Nodos principales

- [01-agendar-turno-trigger.md](<../../nodos/2-Paciente/Agendar turno/01-agendar-turno-trigger.md>) — Recibe paciente, dentista, tratamiento, fecha y hora para agendar.
- [02-revalidar-slot-libre.md](<../../nodos/2-Paciente/Agendar turno/02-revalidar-slot-libre.md>) — Consulta ocupación y superposición antes de escribir el turno.
- [03-slot-libre-if.md](<../../nodos/2-Paciente/Agendar turno/03-slot-libre-if.md>) — Evalúa ocupado: true rechaza el horario y false permite buscar un reintento previo.
- [04-responder-no-disponible.md](<../../nodos/2-Paciente/Agendar turno/04-responder-no-disponible.md>) — Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
- [05-buscar-turno-error-existente.md](<../../nodos/2-Paciente/Agendar turno/05-buscar-turno-error-existente.md>) — Busca una fila error del mismo paciente, dentista, tratamiento, fecha y hora.
- [06-existe-turno-error-previo-if.md](<../../nodos/2-Paciente/Agendar turno/06-existe-turno-error-previo-if.md>) — Con id reutiliza la fila error; sin id consulta el tratamiento.
- [07-reactiva-turno-existente.md](<../../nodos/2-Paciente/Agendar turno/07-reactiva-turno-existente.md>) — Pasa el turno error a confirmado y devuelve su id.
- [08-preparar-id-para-sync.md](<../../nodos/2-Paciente/Agendar turno/08-preparar-id-para-sync.md>) — Unifica el id obtenido por inserción o reactivación.
- [09-call-sincronizar-turno-con-calendar.md](<../../nodos/2-Paciente/Agendar turno/09-call-sincronizar-turno-con-calendar.md>) — Sincroniza el turno por id con el workflow compartido de Calendar.
- [10-sync-exitosa-if.md](<../../nodos/2-Paciente/Agendar turno/10-sync-exitosa-if.md>) — Bifurca por sync_exitosa: true continúa el flujo confirmado; false procesa el fallo de Calendar.
- [11-responder-exito.md](<../../nodos/2-Paciente/Agendar turno/11-responder-exito.md>) — Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
- [12-marcar-turno-con-error-de-sync.md](<../../nodos/2-Paciente/Agendar turno/12-marcar-turno-con-error-de-sync.md>) — Marca estado error y modificado_por sistema por el id unificado.
- [13-responder-error-de-sincronizacion.md](<../../nodos/2-Paciente/Agendar turno/13-responder-error-de-sincronizacion.md>) — Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
- [14-send-a-text-message.md](<../../nodos/2-Paciente/Agendar turno/14-send-a-text-message.md>) — Intenta avisar por Telegram del fallo de Calendar y continúa en serie.
- [15-duracion-del-tratamiento.md](<../../nodos/2-Paciente/Agendar turno/15-duracion-del-tratamiento.md>) — Consulta duración del tratamiento para calcular la hora de fin.
- [16-calcular-hora-fin.md](<../../nodos/2-Paciente/Agendar turno/16-calcular-hora-fin.md>) — Suma la duración a la hora inicial.
- [17-insertar-turno.md](<../../nodos/2-Paciente/Agendar turno/17-insertar-turno.md>) — Inserta el turno confirmado atribuido al rol que lo solicitó.
- [18-tratamiento-existe-if.md](<../../nodos/2-Paciente/Agendar turno/18-tratamiento-existe-if.md>) — Con duración presente calcula el fin; sin duración devuelve tratamiento_no_encontrado.
- [19-responder-tratamiento-no-encontrado.md](<../../nodos/2-Paciente/Agendar turno/19-responder-tratamiento-no-encontrado.md>) — Devuelve la respuesta de negocio definida en sus assignments; nodo terminal.
- [20-call-avisar-cambio-al-dentista.md](<../../nodos/2-Paciente/Agendar turno/20-call-avisar-cambio-al-dentista.md>) — Lanza el aviso al dentista con el id unificado, sin esperar la entrega.

## Conexiones y lógica

### Agendar turno → Revalidar slot libre

- **`Agendar turno` → `Revalidar slot libre`** (`main`, salida 0 → entrada 0).
  - **Razón**: Consulta ocupación y superposición antes de escribir el turno.
  - **Lógica**: Salida regular; Consulta ocupación y superposición antes de escribir el turno.

### Revalidar slot libre → ¿Slot libre?

- **`Revalidar slot libre` → `¿Slot libre?`** (`main`, salida 0 → entrada 0).
  - **Razón**: Evalúa ocupado: true rechaza el horario y false permite buscar un reintento previo.
  - **Lógica**: Salida regular; Evalúa ocupado: true rechaza el horario y false permite buscar un reintento previo.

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

### ¿Sync exitosa? → Call 'Avisar cambio al dentista'

- **`¿Sync exitosa?` → `Call 'Avisar cambio al dentista'`** (`main`, salida 0 → entrada 0).
  - **Razón**: Lanza el aviso al dentista con el id unificado, sin esperar la entrega.
  - **Lógica**: Rama true; condición literal: `={{ $json.sync_exitosa }}` / `boolean.true`.

### Call 'Avisar cambio al dentista' → Responder éxito

- **`Call 'Avisar cambio al dentista'` → `Responder éxito`** (`main`, salida 0 → entrada 0).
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
| `Call 'Avisar cambio al dentista'` | `30sSU3xC2lEeiRWb` | `waitForSubWorkflow`: false; Lanza el aviso al dentista con el id unificado, sin esperar la entrega. |

## Estado actual del flujo

- **Implementados**: 20 nodos publicados y 20 conexiones contrastadas una por una.
- **En desarrollo**: N/A en este alcance documental.
- **Pendientes**: N/A para las conexiones de este lote. Los riesgos de comportamiento se conservan en las notas de nodo; no se modificó n8n.

## Historial de cambios

- 2026-08-07: Documentación inicial (bloque directo con Google Calendar, 12 nodos).
- Fecha no registrada (entre 2026-08-07 y 2026-08-23): se extrajo la
  integración con Calendar a un sub-workflow compartido, y se agregó el fix
  de deduplicación de reintentos.
- 2026-09-24: Índice reescrito desde cero contra el estado real de n8n (17
  nodos, `updatedAt` 2026-08-23T17:03:30.179Z) — la documentación archivada
  describía una estructura (bloque directo de Calendar) que ya no existe.
- 2026-10-06 (tanda 1): conexiones contrastadas una por una contra la versión
  publicada `8ab19472-3cc1-48eb-a8bd-fc61981d2eea` (updatedAt 2026-10-06T22:18:23.328Z);
  nodos nuevos y respuestas para resultados vacíos documentados.
- 2026-10-25: W1 de respuesta-subworkflows-y-horario, publicado el 2026-10-21 15:07 UTC: recableado en serie con `Responder…` al final. 19/19 conexiones contrastadas una por una con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-20T23:01:19.238Z`.
- 2026-10-26: pase final del lote 45/52/53; notas vigentes por ID, numeración y todas las conexiones cotejadas contra la versión publicada.
