# Nodo 10: Crear turno en Google Calendar

- **ID en n8n**: `84aa45f8-0f35-4ecd-b1f5-50b3f98284a1`
- **Workflow / archivo**: `Agendar turno.json`
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.4)
- **Nombre visible**: Crear turno en Google Calendar
- **Grupo funcional**: forma parte del flujo Calendario — integración con Google Calendar
- **Estado**: Productivo

- **Descripción**:
  Crea el evento del turno directamente en la API REST de Google Calendar,
  vía HTTP Request en vez del nodo nativo de Google Calendar.

- **Rol en el sistema**:
  Sincroniza el turno confirmado en base de datos con el calendario real del
  dentista, para que lo vea en Google Calendar.

- **Credenciales**:
  - `Google Calendar - Clínica rosario` (`googleCalendarOAuth2Api`, id `PlZ11gRe5Yc83HUJ`) — usada como `predefinedCredentialType` sobre el nodo HTTP Request.

- **Entradas**:
  - `google_calendar_id` — viene de `Buscar calendario del dentista`.
  - `nombre` (paciente) — viene de `Buscar nombre del paciente` (item actual).
  - `nombre` (tratamiento) — viene de `Duración del tratamiento`.
  - `fecha` — viene de `Agendar turno` (trigger).
  - `hora_inicio`, `hora_fin` — vienen de `Calcular hora_fin`.

- **Parámetros técnicos**:
  - Método: POST
  - URL: `https://www.googleapis.com/calendar/v3/calendars/{{ encodeURIComponent($('Buscar calendario del dentista').item.json.google_calendar_id) }}/events`
  - Authentication: Predefined Credential Type (`googleCalendarOAuth2Api`)
  - Body (JSON):
    ```json
    {
      "summary": "{{$('Buscar nombre del paciente').item.json.nombre}} - {{$('Duración del tratamiento').item.json.nombre}}",
      "start": { "dateTime": "{{ $('Agendar turno').item.json.fecha.slice(0,10) }}T{{ $('Calcular hora_fin').item.json.hora_inicio }}:00-03:00" },
      "end": { "dateTime": "{{ $('Agendar turno').item.json.fecha.slice(0,10) }}T{{ $('Calcular hora_fin').item.json.hora_fin }}:00-03:00" }
    }
    ```

- **Expresiones clave**:
  - `encodeURIComponent($('Buscar calendario del dentista').item.json.google_calendar_id)` → id del calendario, URL-encodeado (los IDs de Google Calendar suelen ser emails).
  - `$('Agendar turno').item.json.fecha.slice(0,10)` → toma solo la parte `YYYY-MM-DD` de `fecha`.
  - `-03:00` hardcodeado → offset de zona horaria de Uruguay.

- **Comportamiento**:
  Llama directamente al endpoint REST `events.insert` de Google Calendar en
  vez de usar el nodo nativo `n8n-nodes-base.googleCalendar`. Devuelve el
  evento creado, incluyendo su `id`.

- **Salidas**:
  - Respuesta completa de la API de Google Calendar (incluye `id` del evento).
  - Va a `Guardar google_event_id`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar nombre del paciente`
  - Nodo(s) siguiente(s): `Guardar google_event_id`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  Este nodo reemplaza al nodo nativo `Create an event` (nodo 12, ver más
  abajo) porque ese nodo nativo (`n8n-nodes-base.googleCalendar`, v1.3) tenía
  un bug real que devolvía error 400 al crear eventos — documentado en
  memoria del proyecto (`project_debug_google_calendar_400`). El nodo nativo
  quedó en el canvas pero desconectado, sin recibir ni enviar datos.
  Pendiente confirmar si el mismo fix (HTTP Request) ya se replicó también en
  `Cancelar turno` y `Reagendar turno`.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial (fix de reemplazo del nodo nativo ya
    aplicado antes de esta sesión, fecha exacta no registrada en el
    proyecto).
