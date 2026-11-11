# Índice del flujo: Agendar turno

## Visión global

Agenda o reactiva un turno del paciente. Primero comprueba que el dentista atienda la obra social del paciente (salvo que venga como particular), después revalida superposición, bloqueos, horario de atención y que la hora no haya pasado, y sincroniza Calendar. En caso de éxito lanza Avisar cambio al dentista sin esperar a que termine, y devuelve la confirmación al Cerebro. Si falla Calendar marca error, intenta Telegram y responde el fallo de sincronización.

- **ID**: `mzjO31ZGj9opz0d4`.
- **Verificación**: n8n-nativo (11/11/2026), publicado = borrador (`activeVersion.sameAsDraft`), activo; 25 nodos; `updatedAt` `2026-11-01T18:33:59.603Z`; versión `1a17130e-644e-4dce-b275-ae81dacc5f9c` ("Obra social ronda 1: comprobar antes de agendar").

## Nodos principales

- [01-agendar-turno-trigger.md](<../../nodos/2-Paciente/Agendar turno/01-agendar-turno-trigger.md>) — Recibe paciente, dentista, tratamiento, fecha, hora y `como_particular` para agendar.
- [02-revalidar-slot-libre.md](<../../nodos/2-Paciente/Agendar turno/02-revalidar-slot-libre.md>) — Consulta ocupación, superposición, horario de atención y hora ya pasada antes de escribir el turno.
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
- [21-toma-su-obra-social.md](<../../nodos/2-Paciente/Agendar turno/21-toma-su-obra-social.md>) — Consulta si hay que filtrar por obra social y qué dentistas la aceptan.
- [22-comprobo-la-obra-social.md](<../../nodos/2-Paciente/Agendar turno/22-comprobo-la-obra-social.md>) — Separa "la consulta respondió" de "la consulta falló".
- [23-dentista-compatible.md](<../../nodos/2-Paciente/Agendar turno/23-dentista-compatible.md>) — Deja pasar si no hay filtro o si el dentista está entre los que aceptan la obra social.
- [24-responder-no-toma-su-obra-social.md](<../../nodos/2-Paciente/Agendar turno/24-responder-no-toma-su-obra-social.md>) — Devuelve `no_toma_obra_social`; nodo terminal.
- [25-responder-error-de-obra-social.md](<../../nodos/2-Paciente/Agendar turno/25-responder-error-de-obra-social.md>) — Devuelve `error_obra_social`; nodo terminal.

## Conexiones y lógica

### Agendar turno → ¿Toma su obra social?

- **`Agendar turno` → `¿Toma su obra social?`** (`main`, salida 0 → entrada 0).
  - **Razón**: Antes de mirar el horario hay que saber si el dentista elegido atiende la obra social del paciente.
  - **Lógica**: Salida regular; la consulta usa `cliente_id` y `como_particular` del trigger.

### ¿Toma su obra social? → ¿Comprobó la obra social?

- **`¿Toma su obra social?` → `¿Comprobó la obra social?`** (`main`, salida 0 → entrada 0).
  - **Razón**: El Postgres sigue por la salida regular aunque falle (`onError: continueRegularOutput`); hay que distinguir ese caso.
  - **Lógica**: Salida regular; el If evalúa `typeof $json.filtra === 'boolean'`.

### ¿Comprobó la obra social? → ¿Dentista compatible?

- **`¿Comprobó la obra social?` → `¿Dentista compatible?`** (`main`, salida 0 → entrada 0).
  - **Razón**: La consulta respondió; se puede decidir con `filtra` y `aceptan_ids`.
  - **Lógica**: Rama true; condición literal: `={{ typeof $json.filtra === 'boolean' }}` / `boolean.true`.

### ¿Comprobó la obra social? → Responder error de obra social

- **`¿Comprobó la obra social?` → `Responder error de obra social`** (`main`, salida 1 → entrada 0).
  - **Razón**: Si la consulta falló no se agenda a ciegas.
  - **Lógica**: Rama false; devuelve `disponible: false`, `motivo: error_obra_social`; nodo terminal.

### ¿Dentista compatible? → Revalidar slot libre

- **`¿Dentista compatible?` → `Revalidar slot libre`** (`main`, salida 0 → entrada 0).
  - **Razón**: Sin filtro, o con el dentista entre los que aceptan la obra social, se sigue con la disponibilidad.
  - **Lógica**: Rama true; condición literal: `={{ $json.filtra !== true || (Array.isArray($json.aceptan_ids) ? $json.aceptan_ids : JSON.parse($json.aceptan_ids || '[]')).map(Number).includes(Number($('Agendar turno').item.json.dentista_id)) }}` / `boolean.true`. `Revalidar slot libre` lee sus datos del trigger por nombre de nodo.

### ¿Dentista compatible? → Responder no toma su obra social

- **`¿Dentista compatible?` → `Responder no toma su obra social`** (`main`, salida 1 → entrada 0).
  - **Razón**: Un dentista que no atiende la obra social del paciente no puede recibir el turno.
  - **Lógica**: Rama false; devuelve `disponible: false`, `motivo: no_toma_obra_social`; nodo terminal.

### Revalidar slot libre → ¿Slot libre?

- **`Revalidar slot libre` → `¿Slot libre?`** (`main`, salida 0 → entrada 0).
  - **Razón**: Evalúa ocupado: true rechaza el horario y false permite buscar un reintento previo.
  - **Lógica**: Salida regular; `ocupado` es true también si el inicio solicitado ya pasó (zona `America/Argentina/Buenos_Aires`).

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

- **Implementados**: 25 nodos publicados y 25 conexiones contrastadas una por una (11/11/2026).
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
- 2026-11-11: puesta al día contra la versión `1a17130e-644e-4dce-b275-ae81dacc5f9c` (`updatedAt` `2026-11-01T18:33:59.603Z`, 25 nodos, publicado = borrador). Cinco nodos nuevos de la ronda 1 de obra social (21 a 25) antes de `Revalidar slot libre`, que ahora lee los datos del trigger por nombre; `Revalidar slot libre` rechaza también horas ya pasadas (🟠 4 de `arreglos-auditoria-26-10`, probado el 09/11); input `como_particular` en el trigger; `Reactiva turno existente` e `Insertar turno` escriben `obra_social`. La conexión `Agendar turno` → `Revalidar slot libre` fue reemplazada por la cadena de obra social.
