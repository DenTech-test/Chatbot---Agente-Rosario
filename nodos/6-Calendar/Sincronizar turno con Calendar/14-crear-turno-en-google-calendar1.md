# Nodo 14: Crear turno en Google Calendar1

- **ID en n8n**: `096f57dd-c2d0-4604-8005-0506de903030`
- **Workflow / archivo**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.4)
- **Nombre visible**: Crear turno en Google Calendar1
- **Grupo funcional**: sincronización con Google Calendar — creación de evento
- **Estado**: Productivo

- **Descripción**:
  Crea un evento nuevo en el calendario de Google del dentista, con
  `summary` armado a partir del nombre del paciente y del tratamiento.

- **Rol en el sistema**:
  Es el único punto donde el sub-workflow crea un evento desde cero —
  cubre tanto un turno que nunca se sincronizó como un turno cuya
  actualización falló (ver `12-buscar-nombre-del-paciente.md`).

- **Credenciales**:
  - `Google Calendar account - Agente Rosario` (id `eCXzXyJlThce1mKA`),
    tipo `googleCalendarOAuth2Api`, vía `HTTP Request` (mismo patrón que
    los otros 2 nodos de Calendar de este workflow — no el nodo nativo).

- **Entradas**: `{ nombre }` (de `Buscar nombre del paciente`), `{ nombre
  }` (de `Buscar tratamiento`), `{ google_calendar_id, fecha, hora_inicio,
  hora_fin }` (de `Traer turno completo`) — las tres referenciadas por
  nombre de nodo. Viene de: `Buscar tratamiento`.

- **Parámetros técnicos**:
  - Method: `POST`.
  - URL: `=https://www.googleapis.com/calendar/v3/calendars/{{
    encodeURIComponent($('Traer turno completo').item.json.google_calendar_id)
    }}/events`.
  - Authentication: `Predefined Credential Type` → `Google Calendar OAuth2
    API`.
  - Body (JSON):
    ```json
    {
      "summary": "{{ $('Buscar nombre del paciente').item.json.nombre }} - {{ $('Buscar tratamiento').item.json.nombre }}",
      "start": { "dateTime": "{{ $('Traer turno completo').item.json.fecha.slice(0,10) }}T{{ $('Traer turno completo').item.json.hora_inicio }}-03:00" },
      "end": { "dateTime": "{{ $('Traer turno completo').item.json.fecha.slice(0,10) }}T{{ $('Traer turno completo').item.json.hora_fin }}-03:00" }
    }
    ```
  - Retry On Fail: sí, `waitBetweenTries: 2000` (ms).
  - On Error: `continueErrorOutput`.

- **Expresiones clave**:
  - `{{ $('Buscar nombre del paciente').item.json.nombre }} - {{ $('Buscar
    tratamiento').item.json.nombre }}` → título del evento, ej. "Paciente
    P1 - Blanqueamiento" (nombres reales, no anonimizados por Google
    Calendar).
  - `-03:00` → mismo offset fijo de {{CIUDAD}} que `10-actualizar-evento.md`.

- **Comportamiento**: si el `POST` responde OK, sigue por la salida de
  éxito (el evento creado, con su `id`); si falla, sigue por la salida de
  error.

- **Salidas**: `{ id, ... }` (el evento de Google Calendar creado,
  incluido su `id` real). Dos salidas: éxito → `Guardar google_event_id`;
  error → `Marcar sync fallida`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar tratamiento`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (éxito) | `POST` responde OK | `Guardar google_event_id` |
    | Output 1 (error) | `onError: continueErrorOutput` | `Marcar sync fallida` |

- **Manejo de errores (configuración)**:
  - `onError`: `continueErrorOutput`.
  - `retryOnFail`: true, `waitBetweenTries`: 2000 ms.

- **Notas / gotchas**:
  - El sufijo `1` en el nombre visible ("...Calendar**1**") viene de que
    este nodo reemplazó a un nodo nativo `Create an event` deprecado
    (bug de 400 confirmado, ver `REFERENCES.md`) — n8n le puso el sufijo
    automáticamente al no poder reusar el nombre original.
  - El `summary` lleva el nombre real del paciente (`clientes.nombre`) tal
    cual, sin anonimizar — visible para quien tenga acceso al calendario de
    Google del dentista.

- **Historial de cambios**:
  - Fecha exacta no registrada en el proyecto (workflow creado 2026-08-14):
    documentación inicial. Su `dateTime` ya estaba bien formado desde el
    principio — es la referencia contra la que se comparó `Actualizar
    evento` al corregir el bug del `:00` extra (ver
    `Archivo/Integridad Calendar-DB/planes/2026-08-16.md`, Próximos pasos,
    paso 3).
  - 2026-09-24: nota creada por primera vez en
    `nodos/6-Calendar/Sincronizar turno con Calendar/` (L4), verificada
    contra n8n (updatedAt 2026-09-06T20:49:08.954Z).
