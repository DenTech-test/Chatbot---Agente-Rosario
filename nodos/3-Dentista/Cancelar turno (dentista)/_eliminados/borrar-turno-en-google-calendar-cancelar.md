# Nodo 20: Borrar turno en Google Calendar (Cancelar turno (dentista))

- **ID en n8n**: `d0fab4af-770d-453a-ab92-a0a0d99cbc1a`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.4)
- **Nombre visible**: Borrar turno en Google Calendar
- **Grupo funcional**: Reflejo de la cancelación en Google Calendar
- **Estado**: Productivo.

- **Descripción**:
  Borra el evento del turno cancelado en el Google Calendar del dentista.

- **Rol en el sistema**:
  Mantiene sincronizado el calendario visual del dentista con el estado real
  en Supabase — sin esto, el turno cancelado seguiría apareciendo como
  ocupado en el Google Calendar aunque ya esté liberado en la base.

- **Credenciales**:
  - `Google Calendar - Clínica rosario` (`googleCalendarOAuth2Api`, id `PlZ11gRe5Yc83HUJ`).

- **Entradas**:
  - `{ dentista_id, google_event_id, google_calendar_id }` (de `Traer turno`).
  - Viene de: `Update rows in a table`.

- **Parámetros técnicos**:
  - Method: `DELETE`.
  - URL: `=https://www.googleapis.com/calendar/v3/calendars/{{ encodeURIComponent($('Traer turno').item.json.google_calendar_id) }}/events/{{ $('Traer turno').item.json.google_event_id }}`.
  - Authentication: `Predefined Credential Type` → `Google Calendar OAuth2 API`.

- **Expresiones clave**:
  - `$('Traer turno').item.json.google_calendar_id` / `.google_event_id` →
    referencian el resultado de `Traer turno`, no el ítem actual (que a esta
    altura viene de `Update rows in a table`, sin esos campos).

- **Comportamiento**: Elimina el evento correspondiente al turno cancelado.

- **Salidas**: respuesta vacía de Google (204 No Content). Nodo final del workflow.

- **Conexiones**:
  - Nodo(s) anterior(es): `Update rows in a table`.
  - Nodo(s) siguiente(s): `None` (nodo final).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Idéntico al nodo homónimo del "Cancelar turno" original — usa `HTTP
    Request` con credencial predefinida, mismo patrón que todos los nodos
    de Google Calendar del proyecto (ver `REFERENCES.md`, bug conocido del
    nodo nativo).

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original.
  - 2026-09-24 (L6): el nodo ya no existe en n8n (updatedAt 2026-09-16T22:57:50.479Z) — reemplazado por `Call 'Sincronizar turno con Calendar'` (sub-workflow compartido), igual que ya pasó con "Agendar turno" y "Reagendar turno" (paciente) en el L3/L4. Movida a `_eliminados/`.
