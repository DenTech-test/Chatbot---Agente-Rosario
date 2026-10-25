# Nodo 07: Crear evento bloque en google calendar

- **ID en n8n**: `9261eb0c-de73-4d7f-a876-640cd828b917`
- **Workflow / archivo**: "Bloquear horario" (`pysarHA4RAN2DVit`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.4)
- **Nombre visible**: Crear evento bloque en google calendar
- **Grupo funcional**: Reflejo de bloqueos en Google Calendar (decisión 9 de `asesor-dentista.md`)
- **Estado**: Productivo, probado el 2026-08-11 (4 eventos creados, confirmado en el Google Calendar real del dentista).

- **Descripción**:
  Crea un evento en el Google Calendar del dentista por cada fila de
  `bloqueos_agenda` insertada — un evento por día del rango, no un único
  evento multi-día.

- **Rol en el sistema**:
  Hasta esta extensión, los 4 calendarios de Google (uno por dentista) solo
  reflejaban `turnos` — un bloqueo de agenda no aparecía visualmente. Como
  esos calendarios se van a compartir entre dentistas (ver `futuras mejoras/
  compartir-calendarios-con-dentistas.md`), sin este nodo nadie podría ver
  los bloqueos de los demás a simple vista. Mismo patrón 1:1 que ya usa
  `turnos`/`google_event_id`: una fila de Supabase, un evento de Calendar —
  permite en el futuro borrar/editar un día puntual sin tocar el resto del
  bloqueo (decisión 9, alcance explícitamente limitado a creación, sin
  update/delete todavía).

- **Credenciales**:
  - `Google Calendar account - Agente Rosario` (`googleCalendarOAuth2Api`,
    id `eCXzXyJlThce1mKA`) — vía Predefined Credential Type. Distinta, en
    nombre e id, de la que documentaba la nota anterior (`Google Calendar -
    Clínica rosario`, id `PlZ11gRe5Yc83HUJ`) — ver "Notas / gotchas".

- **Entradas**:
  - `{ id, dentista_id, fecha, hora_inicio, hora_fin, motivo }` (de `Insertar bloqueo`) + `{ google_calendar_id }` (de `Buscar calendario del dentista`).
  - Viene de: `Buscar calendario del dentista`.

- **Parámetros técnicos**:
  - Method: `POST`.
  - URL: `=https://www.googleapis.com/calendar/v3/calendars/{{ encodeURIComponent($('Buscar calendario del dentista').item.json.google_calendar_id) }}/events`.
  - Authentication: `Predefined Credential Type` → `Google Calendar OAuth2 API`.
  - Body → JSON:
    ```
    ={
      "summary": "Bloqueado{{ $('Insertar bloqueo').item.json.motivo ? ' - ' + $('Insertar bloqueo').item.json.motivo : '' }}",
      "start": { "dateTime": "{{ $('Insertar bloqueo').item.json.fecha }}T{{ $('Insertar bloqueo').item.json.hora_inicio }}-03:00" },
      "end": { "dateTime": "{{ $('Insertar bloqueo').item.json.fecha }}T{{ $('Insertar bloqueo').item.json.hora_fin }}-03:00" }
    }
    ```

- **Expresiones clave**:
  - `{{ $('Insertar bloqueo').item.json.fecha }}` → texto plano
    `YYYY-MM-DD` (sin `.slice()`, ya viene casteado desde el `RETURNING` de
    "Insertar bloqueo" con `to_char()` — ver bug corregido ahí).
  - `{{ $('Insertar bloqueo').item.json.hora_inicio }}` / `.hora_fin` →
    vienen `HH:MM:SS` directo de la columna `time` de `bloqueos_agenda`, se
    concatenan tal cual sin transformación.

- **Comportamiento**: Por cada fila del bloqueo, arma el body con el resumen
  ("Bloqueado" + motivo si lo hay) y el rango horario exacto de esa fila, y
  crea el evento en el calendario del dentista correspondiente.

- **Salidas**: respuesta de la API de Google Calendar (`{ id, htmlLink, ... }`
  del evento creado). Va a: `Guardar google_event_id en bloqueo`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar calendario del dentista`.
  - Nodo(s) siguiente(s): `Guardar google_event_id en bloqueo`.

- **Manejo de errores (configuración)**: `onError: continueRegularOutput` —
  si falla la creación del evento en Google Calendar, el workflow sigue
  igual con la salida regular (no corta la ejecución de ese tramo). Esto
  **no** coincide con lo que documentaba la nota anterior ("N/A, default de
  n8n — corta el workflow"); ver "Notas / gotchas".

- **Notas / gotchas**:
  - Usa `HTTP Request` con credencial predefinida, **no** el nodo nativo
    `nodes-base.googleCalendar` — mismo patrón que "Crear turno en Google
    Calendar" de "Agendar turno", por el bug conocido del nodo nativo
    (`REFERENCES.md`).
  - **2 bugs reales encontrados y corregidos en la primera prueba
    (2026-08-11, diagnóstico completo con `n8n_executions` en
    `asesor-dentista-proceso.md`, sección "2026-08-11 (bis)")**:
    1. **401 "Authorization failed"** (ejecución `3086`): el nodo había
       quedado con `authentication: genericCredentialType` /
       `genericAuthType: httpHeaderAuth`, apuntando a la credencial `Header
       Auth - Agent Bot (Recepción Anterior)` — la del bot de WhatsApp, no
       de Google. Corregido a `Predefined Credential Type` → `Google
       Calendar OAuth2 API` con `Google Calendar - Clínica rosario`,
       comparando contra el nodo gemelo `Crear turno en Google Calendar` de
       "Agendar turno".
    2. **400 "Bad Request"** (ejecución `3088`), después de corregir el
       auth: el body enviado a Google traía `"start": {"dateTime":
       "T00:00:00-03:00"}` — la fecha vacía antes de la `T`. Causa: `fecha`
       sin castear en el `RETURNING` de "Insertar bloqueo" (ver esa nota
       para el detalle completo del diagnóstico). Se resolvió ahí, no en
       este nodo — acá el fix fue sacar el `.slice(0,10)` que ya no hacía
       falta.
  - Confirmado el fix con la ejecución `3091` (`finished: true`), 4 eventos
    creados en el Google Calendar del dentista (`Dentista A - Turnos`,
    confirmado por `id`/`htmlLink` de la respuesta de Google).
  - **Credencial cambiada, sin registro en ningún plan del repo**: la
    credencial real hoy (`Google Calendar account - Agente Rosario`, id
    `eCXzXyJlThce1mKA`) no es la que documentaba la nota anterior
    (`Google Calendar - Clínica rosario`, id `PlZ11gRe5Yc83HUJ`) — ver "A
    confirmar con Dueño" en `project status/node-list-sistema.md`.
  - **`onError: continueRegularOutput`** (Riesgo B de
    `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`, paso
    3b): si Google Calendar falla, el flujo sigue en vez de cortar, así la
    cascada de renegociación arranca igual. No hay nodo de guarda: `Guardar
    google_event_id en bloqueo` recibe `{ error }` sin `id`, y el `UPDATE`
    debería dejar `google_event_id` en NULL y seguir hacia `Call 'Detectar
    turnos afectados'`. Razonado, no probado: el caso 8 de la verificación
    de ese plan era opcional y no se corrió (revisado 25/10: ninguna
    ejecución de este workflow con Calendar en error).

- **Historial de cambios**:
  - 2026-08-11: nodo creado, 2 bugs de configuración corregidos en la misma
    sesión (ver "Notas / gotchas"), confirmado funcionando end-to-end.
  - 2026-09-05 (`Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`,
    paso 3b): `onError` seteado a `continueRegularOutput`.
  - Fecha no registrada: credencial cambiada de `Google Calendar - Clínica
    {{CIUDAD}}` (`PlZ11gRe5Yc83HUJ`) a `Google Calendar account - Agente
    {{CIUDAD}}` (`eCXzXyJlThce1mKA`); Dueño confirmó el 06/10 que es la única
    credencial de Calendar (pregunta 8f).
  - 2026-09-24 (L5): nota revisada, renumerada de 13 a 07. Verificado contra
    n8n (updatedAt 2026-09-11T23:19:35.699Z): credencial y `onError`
    corregidos a los valores reales (ver "Notas / gotchas").
