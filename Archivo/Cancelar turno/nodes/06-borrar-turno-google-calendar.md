# Nodo 06: Borrar turno en Google Calendar

- **ID en n8n**: `6ce82a97-4a01-49ef-94d2-e610229e54c8`
- **Workflow / archivo**: `Cancelar turno.json`
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.4)
- **Nombre visible**: Borrar turno en Google Calendar
- **Grupo funcional**: forma parte del flujo Calendario — integración con Google Calendar
- **Estado**: Productivo

- **Descripción**:
  Borra el evento del turno cancelado en Google Calendar, vía HTTP Request
  directo a la API REST.

- **Rol en el sistema**:
  Sincroniza la cancelación con el calendario real del dentista — sin este
  paso, el evento seguiría apareciendo en Google Calendar aunque el turno ya
  esté cancelado en base de datos.

- **Credenciales**:
  - `Google Calendar - Clínica rosario` (`googleCalendarOAuth2Api`, id `PlZ11gRe5Yc83HUJ`) — usada como `predefinedCredentialType` sobre el nodo HTTP Request.

- **Entradas**:
  - `google_calendar_id`, `google_event_id` — vienen de `Traer turno`.

- **Parámetros técnicos**:
  - Método: DELETE
  - URL: `https://www.googleapis.com/calendar/v3/calendars/{{ encodeURIComponent($('Traer turno').item.json.google_calendar_id) }}/events/{{ $('Traer turno').item.json.google_event_id }}`
  - Authentication: Predefined Credential Type (`googleCalendarOAuth2Api`)

- **Expresiones clave**:
  - `encodeURIComponent($('Traer turno').item.json.google_calendar_id)` → id del calendario, URL-encodeado.
  - `$('Traer turno').item.json.google_event_id` → id del evento a borrar, resuelto por `Traer turno`.

- **Comportamiento**:
  Llama al endpoint REST `events.delete` de Google Calendar con el
  `google_event_id` del turno cancelado.

- **Salidas**:
  - Respuesta vacía de la API (204 No Content en caso exitoso).
  - Nodo terminal (no tiene salida conectada).

- **Conexiones**:
  - Nodo(s) anterior(es): `Update rows in a table`
  - Nodo(s) siguiente(s): None (fin del sub-workflow en el flujo feliz)

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  Es un nodo copiado del workflow "Agendar turno" (mismo `httpRequest` v4.4,
  misma credencial), al que se le cambió el método a DELETE y la URL. Hasta
  el 2026-08-07 conservaba el nombre original "Crear turno en Google
  Calendar" (engañoso, porque en realidad borra); Dueño lo renombró en n8n a
  "Borrar turno en Google Calendar" el mismo día.
  Si `Update rows in a table` marca el turno como cancelado pero este DELETE
  falla (evento ya borrado manualmente, credencial expirada, etc.), el turno
  queda cancelado en base de datos pero el evento sigue visible en Google
  Calendar — no hay reintento ni rollback.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial (nodo documentado con el nombre
    original "Crear turno en Google Calendar").
  - 2026-08-07: Dueño renombró el nodo en n8n a "Borrar turno en Google
    Calendar"; se actualiza esta nota y las referencias en `flow.json`,
    `node-list-Calendario.md` e `index-Calendario.md`.
