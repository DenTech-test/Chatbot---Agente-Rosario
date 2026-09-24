# Nodo 05: Borrar turno en Google Calendar

- **ID en n8n**: `8818027d-1887-4558-bdc9-dd3b3df8304d`
- **Workflow / archivo**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.4)
- **Nombre visible**: Borrar turno en Google Calendar
- **Grupo funcional**: sincronización con Google Calendar — rama de borrado
- **Estado**: Productivo

- **Descripción**:
  Borra el evento del turno cancelado en el calendario de Google del
  dentista, vía la API REST directa (no el nodo nativo de Google Calendar).

- **Rol en el sistema**:
  Mantiene el calendario visual del dentista sincronizado con Supabase:
  si un turno se cancela, el evento tiene que desaparecer del calendario,
  no quedar fantasma.

- **Credenciales**:
  - `Google Calendar account - Agente Rosario` (id `eCXzXyJlThce1mKA`),
    tipo `googleCalendarOAuth2Api`, usada como "Predefined Credential Type"
    de un `HTTP Request` — no el nodo nativo `Google Calendar` (bug
    conocido del nodo nativo con `POST`/creación de eventos, ver
    `REFERENCES.md`; acá se aplica el mismo patrón de HTTP Request directo
    de forma consistente para las 3 operaciones de Calendar del
    sub-workflow).

- **Entradas**: `{ google_calendar_id, google_event_id }` (de `Traer turno
  completo`, referenciado por nombre de nodo). Viene de: `¿tiene
  google_event_id?` (rama true).

- **Parámetros técnicos**:
  - Method: `DELETE`.
  - URL: `=https://www.googleapis.com/calendar/v3/calendars/{{
    encodeURIComponent($('Traer turno completo').item.json.google_calendar_id)
    }}/events/{{ $('Traer turno completo').item.json.google_event_id }}`.
  - Authentication: `Predefined Credential Type` → `Google Calendar OAuth2
    API`.
  - Retry On Fail: sí, `waitBetweenTries: 2000` (ms).
  - On Error: `continueErrorOutput` (segunda salida para el camino de
    error, en vez de detener el workflow).

- **Expresiones clave**:
  - `{{ encodeURIComponent($('Traer turno completo').item.json.google_calendar_id) }}`
    → el `id` del calendario de Google se codifica como componente de URL
    (los IDs de calendario de Google suelen incluir `@group.calendar.google.com`).
  - `{{ $('Traer turno completo').item.json.google_event_id }}` → el evento
    a borrar.

- **Comportamiento**: si el `DELETE` responde OK, sigue por la salida de
  éxito; si falla (después de reintentar una vez), sigue por la salida de
  error sin detener el sub-workflow.

- **Salidas**: respuesta de la API de Google (vacía en un `DELETE`
  exitoso). Dos salidas: éxito → `Marcar sync exitosa3`; error → `Marcar
  borrado fallido`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿tiene google_event_id?` (rama true).
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (éxito) | `DELETE` responde OK | `Marcar sync exitosa3` |
    | Output 1 (error) | `onError: continueErrorOutput` | `Marcar borrado fallido` |

- **Manejo de errores (configuración)**:
  - `onError`: `continueErrorOutput`.
  - `retryOnFail`: true, `waitBetweenTries`: 2000 ms.
  - `alwaysOutputData`: no seteado (default).

- **Notas / gotchas**:
  Si el evento ya no existe del lado de Google (borrado manual, o ya
  borrado por una ejecución anterior), la API devuelve un error — ese caso
  cae en la rama de error igual que cualquier otro fallo, sin distinguir
  "no existía" de "falló de verdad".

- **Historial de cambios**:
  - Fecha exacta no registrada en el proyecto (workflow creado 2026-08-14):
    documentación inicial.
  - 2026-09-24: nota creada por primera vez en
    `nodos/6-Calendar/Sincronizar turno con Calendar/` (L4), verificada
    contra n8n (updatedAt 2026-09-06T20:49:08.954Z).
