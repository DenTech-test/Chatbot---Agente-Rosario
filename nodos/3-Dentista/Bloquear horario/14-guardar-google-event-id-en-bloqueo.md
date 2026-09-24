# Nodo 14: Guardar google_event_id en bloqueo

- **ID en n8n**: `558e9e72-ab8a-4a6f-9cd9-9c3b9a6e7fd9`
- **Workflow / archivo**: "Bloquear horario" (`pysarHA4RAN2DVit`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Guardar google_event_id en bloqueo
- **Grupo funcional**: Reflejo de bloqueos en Google Calendar (decisión 9 de `asesor-dentista.md`)
- **Estado**: Productivo, probado el 2026-08-11.

- **Descripción**:
  Guarda en `bloqueos_agenda.google_event_id` el id del evento recién creado
  en Google Calendar, para esa fila puntual.

- **Rol en el sistema**:
  Cierra el patrón 1:1 fila-evento (decisión 9) — sin este `UPDATE`, no
  habría forma de encontrar/editar/borrar el evento de Calendar
  correspondiente a un bloqueo puntual más adelante.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - `{ id: <id del evento de Google>, ... }` (respuesta de la API de
    Calendar) + referencia cruzada a `Insertar bloqueo` para el `id` de la
    fila en `bloqueos_agenda`.
  - Viene de: `Crear evento bloque en google calendar`.

- **Parámetros técnicos**:
  - Query: `UPDATE bloqueos_agenda SET google_event_id = $1 WHERE id = $2`.
  - Query Replacement: `={{ [$json.id, $('Insertar bloqueo').item.json.id] }}`.

- **Expresiones clave**:
  - `$json.id` → id del evento creado en Google Calendar (respuesta de la
    API), **no** confundir con el id de la fila en `bloqueos_agenda`.
  - `$('Insertar bloqueo').item.json.id` → id de la fila en
    `bloqueos_agenda` que corresponde a este evento, el que va en el `WHERE`.

- **Comportamiento**: Por cada fila del bloqueo, actualiza esa fila
  puntual con el `google_event_id` del evento que le corresponde.

- **Salidas**: `{ success: true }` por fila. No conecta a ningún nodo más —
  es el nodo final del sub-workflow.

- **Conexiones**:
  - Nodo(s) anterior(es): `Crear evento bloque en google calendar`.
  - Nodo(s) siguiente(s): `None` (nodo final).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - El nombre del campo (`$json.id`) es ambiguo si se lee fuera de
    contexto — viene de la respuesta de Google Calendar en este punto del
    flujo, no de Supabase. Cuidado al copiar este patrón a otro nodo sin
    revisar de qué nodo viene cada `id`.
  - Requiere que `bloqueos_agenda` tenga la columna `google_event_id`
    (agregada con `ALTER TABLE public.bloqueos_agenda ADD COLUMN
    google_event_id text;`, corrido por Dueño en el SQL Editor de Supabase
    el 2026-08-11 — la tabla no la tenía desde su creación original,
    confirmado con `mcp__supabase__list_tables`).

- **Historial de cambios**:
  - 2026-08-11: nodo creado, confirmado guardando los 4 `google_event_id`
    de la prueba real (ejecución `3091`).
