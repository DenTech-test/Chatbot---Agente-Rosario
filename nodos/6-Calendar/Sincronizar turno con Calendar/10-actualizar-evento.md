# Nodo 10: Actualizar evento

- **ID en n8n**: `dc028817-6d96-418c-9ba1-7e01c8b5f144`
- **Workflow / archivo**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.4)
- **Nombre visible**: Actualizar evento
- **Grupo funcional**: sincronización con Google Calendar — rama de crear/actualizar
- **Estado**: Productivo

- **Descripción**:
  Actualiza el horario (`start`/`end`) del evento existente en Google
  Calendar — típicamente después de un reagendamiento.

- **Rol en el sistema**:
  Evita borrar y recrear el evento cuando solo cambió el horario: un
  `PATCH` puntual sobre `start`/`end` alcanza, y preserva el resto de los
  campos del evento (`summary`, invitados, etc., si los hubiera).

- **Credenciales**:
  - `Google Calendar account - Agente Rosario` (id `eCXzXyJlThce1mKA`),
    tipo `googleCalendarOAuth2Api`, vía `HTTP Request` (mismo patrón que
    `05-borrar-turno-en-google-calendar.md` — no el nodo nativo de Google
    Calendar).

- **Entradas**: `{ google_calendar_id, google_event_id, fecha,
  hora_inicio, hora_fin }` (de `Traer turno completo`, referenciado por
  nombre de nodo). Viene de: `¿tiene google_event_id? (confirmado)` (rama
  true).

- **Parámetros técnicos**:
  - Method: `PATCH`.
  - URL: `=https://www.googleapis.com/calendar/v3/calendars/{{
    encodeURIComponent($('Traer turno completo').item.json.google_calendar_id)
    }}/events/{{ $('Traer turno completo').item.json.google_event_id }}`.
  - Authentication: `Predefined Credential Type` → `Google Calendar OAuth2
    API`.
  - Body (JSON):
    ```json
    {
      "start": { "dateTime": "{{ $('Traer turno completo').item.json.fecha.slice(0,10) }}T{{ $('Traer turno completo').item.json.hora_inicio }}-03:00" },
      "end": { "dateTime": "{{ $('Traer turno completo').item.json.fecha.slice(0,10) }}T{{ $('Traer turno completo').item.json.hora_fin }}-03:00" }
    }
    ```
  - Retry On Fail: sí, `waitBetweenTries: 2000` (ms).
  - On Error: `continueErrorOutput`.

- **Expresiones clave**:
  - `{{ $('Traer turno completo').item.json.fecha.slice(0,10) }}` → recorta
    la fecha a `YYYY-MM-DD` (ya viene normalizada así desde `to_char` en
    `Traer turno completo`, el `.slice` es defensivo).
  - `-03:00` → offset fijo de {{CIUDAD}}, hardcodeado (ver "Notas /
    gotchas").

- **Comportamiento**: si el `PATCH` responde OK, sigue por la salida de
  éxito; si falla, sigue por la salida de error (que intenta crear un
  evento nuevo en vez de reintentar el `PATCH`, ver "Conexiones").

- **Salidas**: respuesta de la API de Google (el evento actualizado).

- **Conexiones**:
  - Nodo(s) anterior(es): `¿tiene google_event_id? (confirmado)` (rama
    true).
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (éxito) | `PATCH` responde OK | `Marcar sync exitosa1` |
    | Output 1 (error) | `onError: continueErrorOutput` | `Buscar nombre del paciente` |

- **Manejo de errores (configuración)**:
  - `onError`: `continueErrorOutput`.
  - `retryOnFail`: true, `waitBetweenTries`: 2000 ms.

- **Notas / gotchas**:
  - **`-03:00` hardcodeado**: es el offset fijo de {{CIUDAD}} respecto a
    UTC, sin usar la zona horaria dinámica de la instancia de n8n. Es
    intencional y está catalogado como "anda bien porque Argentina no
    cambia la hora en verano" en `Archivo/Reagendar turno/planes/2026-09-28.md` (sección
    "Lo que no se toca") — no entra en el alcance de ese plan.
  - **Fallback a creación si el `PATCH` falla**: si actualizar el evento
    existente falla (por ejemplo, el evento fue borrado manualmente del
    lado de Google y el `google_event_id` guardado ya no existe), el
    sub-workflow no reintenta el `PATCH` indefinidamente — cae a crear un
    evento nuevo desde cero (`Buscar nombre del paciente` → ... → `Crear
    turno en Google Calendar1`), dejando un `google_event_id` nuevo
    guardado al final. El evento viejo roto queda huérfano del lado de
    Google si en algún momento sí existió pero no se pudo tocar (caso
    distinto de "ya no existe", donde el `PATCH` simplemente crea uno
    nuevo sin dejar basura).
  - **Bug histórico ya corregido**: el body de este nodo tenía un `:00`
    extra que armaba un `dateTime` inválido — corregido antes del
    2026-08-16 (ver `Archivo/Integridad Calendar-DB/planes/2026-08-16.md`,
    Próximos pasos, paso 3). El formato real hoy no tiene ese bug.

- **Historial de cambios**:
  - Fecha exacta no registrada en el proyecto (workflow creado 2026-08-14):
    documentación inicial.
  - Antes de 2026-08-16: corregido el bug del `:00` extra en el `dateTime`.
  - 2026-09-24: nota creada por primera vez en
    `nodos/6-Calendar/Sincronizar turno con Calendar/` (L4), verificada
    contra n8n (updatedAt 2026-09-06T20:49:08.954Z).
