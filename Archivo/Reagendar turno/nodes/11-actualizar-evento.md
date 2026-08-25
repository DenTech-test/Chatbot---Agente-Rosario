# Nodo 11: Actualizar evento

- **ID en n8n**: `19e521eb-2221-499b-bf28-c18670c9259d`
- **Workflow / archivo**: `Reagendar turno`
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.4)
- **Nombre visible**: Actualizar evento
- **Grupo funcional**: sincronización con Google Calendar
- **Estado**: Productivo

- **Descripción**:
  Actualiza el horario del evento existente en Google Calendar (PATCH),
  usando el `google_event_id` y `google_calendar_id` traídos por `Traer
  turno`.

- **Rol en el sistema**:
  Mantiene el calendario del dentista sincronizado con la base de datos —
  el evento no se borra ni se recrea, solo se mueve de horario.

- **Credenciales**:
  - Google Calendar: `Google Calendar - Clínica rosario`
    (`googleCalendarOAuth2Api`, id `PlZ11gRe5Yc83HUJ`)

- **Entradas**:
  - `google_calendar_id`, `google_event_id` (de `Traer turno`),
    `nueva_fecha` (del trigger), `nueva_hora_inicio`/`nueva_hora_fin` (de
    `Calcular nueva_hora_fin`).

- **Parámetros técnicos**:
  - Method: PATCH
  - URL: `https://www.googleapis.com/calendar/v3/calendars/{{
    encodeURIComponent($('Traer turno').item.json.google_calendar_id) }}/events/{{
    $('Traer turno').item.json.google_event_id }}`
  - Authentication: Predefined Credential Type (`googleCalendarOAuth2Api`)
  - Body (JSON):
    ```json
    {
      "start": { "dateTime": "<nueva_fecha>T<nueva_hora_inicio>:00-03:00" },
      "end": { "dateTime": "<nueva_fecha>T<nueva_hora_fin>:00-03:00" }
    }
    ```

- **Expresiones clave**:
  - `encodeURIComponent($('Traer turno').item.json.google_calendar_id)` →
    calendario del dentista, URL-encoded.
  - `$('Traer turno').item.json.google_event_id` → id del evento a
    actualizar.
  - `$('Reagendar turno').item.json.nueva_fecha.slice(0,10)` → fecha en
    formato `YYYY-MM-DD`.
  - `$('Calcular nueva_hora_fin').item.json.nueva_hora_inicio` /
    `.nueva_hora_fin` → horarios calculados.

- **Comportamiento**:
  Llama directo a la API REST de Google Calendar (`events.patch`), igual
  que "Agendar turno" y "Cancelar turno" usan HTTP Request en vez del nodo
  nativo de Google Calendar, por el bug 400 conocido del nodo nativo. Solo
  actualiza `start`/`end`, sin tocar el resto del evento (título,
  descripción, etc.).

- **Salidas**:
  - Respuesta de la API de Google Calendar con el evento actualizado.
  - Es el output final del sub-workflow (sin nodos después).

- **Conexiones**:
  - Nodo(s) anterior(es): `Actualizar turno`
  - Nodo(s) siguiente(s): None (fin del workflow)

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  - El offset de zona horaria `-03:00` (Argentina) está hardcodeado en el
    body, igual que en "Agendar turno" — no usa la constante `TIMEZONE`
    declarada en otros nodos Code del proyecto.
  - Corre después de `Actualizar turno` (ver nota de ese nodo sobre el
    orden update-DB-antes-que-Calendar).

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
