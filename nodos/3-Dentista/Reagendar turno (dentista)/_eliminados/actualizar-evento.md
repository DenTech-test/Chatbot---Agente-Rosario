# Nodo 31: Actualizar evento

- **ID en n8n**: `774b6997-6b98-4700-ac70-c66b5d7553f2`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.4)
- **Nombre visible**: Actualizar evento
- **Grupo funcional**: Reflejo del reagendado en Google Calendar
- **Estado**: Productivo.

- **Descripción**:
  Actualiza (`PATCH`) el evento del turno en el Google Calendar del
  dentista, con la nueva fecha/hora.

- **Rol en el sistema**:
  Mantiene sincronizado el calendario visual con el estado real en
  Supabase, igual que el nodo equivalente en "Agendar turno"/"Cancelar
  turno (dentista)".

- **Credenciales**:
  - `Google Calendar - Clínica rosario` (`googleCalendarOAuth2Api`, id `PlZ11gRe5Yc83HUJ`).

- **Entradas**: `{ success: true }` (de `Actualizar turno`), más referencias
  cruzadas a `Traer turno`, `Reagendar turno` (trigger) y `Calcular
  nueva_hora_fin`.

- **Parámetros técnicos**:
  - Method: `PATCH`.
  - URL: `=https://www.googleapis.com/calendar/v3/calendars/{{ encodeURIComponent($('Traer turno').item.json.google_calendar_id) }}/events/{{ $('Traer turno').item.json.google_event_id }}`.
  - Authentication: `Predefined Credential Type` → `Google Calendar OAuth2 API`.
  - Body → JSON:
    ```
    ={
      "start": { "dateTime": "{{ $('Reagendar turno').item.json.nueva_fecha.slice(0,10) }}T{{ $('Calcular nueva_hora_fin').item.json.nueva_hora_inicio }}:00-03:00" },
      "end": { "dateTime": "{{ $('Reagendar turno').item.json.nueva_fecha.slice(0,10) }}T{{ $('Calcular nueva_hora_fin').item.json.nueva_hora_fin }}:00-03:00" }
    }
    ```

- **Expresiones clave**:
  - `{{ $('Reagendar turno').item.json.nueva_fecha.slice(0,10) }}` → a
    diferencia de "Bloquear horario" (donde `.slice(0,10)` sobre `fecha`
    resultaba en `undefined` porque venía de una columna `date` de
    Postgres), acá `nueva_fecha` es un input de tipo String que llega
    directo del `AI Agent`/trigger — sí es un string real, `.slice()`
    funciona sin problema. No es el mismo bug que el de "Insertar bloqueo".

- **Comportamiento**: Actualiza `start`/`end` del evento existente con la
  fecha/hora nueva.

- **Salidas**: respuesta de la API de Google Calendar (evento actualizado).
  Nodo final del workflow.

- **Conexiones**:
  - Nodo(s) anterior(es): `Actualizar turno`.
  - Nodo(s) siguiente(s): `None` (nodo final).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Idéntico al nodo homónimo del "Reagendar turno" original — usa `HTTP
    Request` con credencial predefinida, mismo patrón que todos los nodos
    de Google Calendar del proyecto.

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original.
  - 2026-09-24 (L6): el nodo ya no existe en n8n (updatedAt 2026-09-16T22:54:36.622Z) — reemplazado por `Call 'Sincronizar turno con Calendar'` (sub-workflow compartido), mismo patrón que "Agendar turno" y "Cancelar turno (dentista)". Movida a `_eliminados/`.
