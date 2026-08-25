# Nodo 11: Guardar google_event_id

- **ID en n8n**: `d56e36a1-7821-4e20-b245-a5be3ce2e6a5`
- **Workflow / archivo**: `Agendar turno.json`
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Guardar google_event_id
- **Grupo funcional**: forma parte del flujo Calendario — persistencia del turno
- **Estado**: Productivo

- **Descripción**:
  Actualiza la fila del turno recién insertado con el `id` del evento de
  Google Calendar creado en el nodo anterior.

- **Rol en el sistema**:
  `google_event_id` es necesario para poder editar o cancelar el evento de
  Google Calendar más adelante (en "Cancelar turno" y "Reagendar turno") sin
  tener que buscarlo por otros medios.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `id` (del turno) — viene de `Insertar turno`.
  - `id` (del evento de Google) — viene de `Crear turno en Google Calendar` (item actual, campo `id` de la respuesta de la API).

- **Parámetros técnicos**:
  - Operation: Update, tabla `turnos`, matching column `id`.
  - Columnas asignadas: `id = {{$('Insertar turno').item.json.id}}`,
    `google_event_id = {{$json.id}}`.

- **Expresiones clave**:
  - `{{$('Insertar turno').item.json.id}}` → id del turno insertado en el nodo 07.
  - `{{$json.id}}` → id del evento devuelto por la API de Google Calendar.

- **Comportamiento**:
  Es el último paso del flujo feliz: cierra el ciclo dejando el turno
  completamente sincronizado entre base de datos y Google Calendar.

- **Salidas**:
  - Fila de `turnos` actualizada.
  - Nodo terminal (no tiene salida conectada).

- **Conexiones**:
  - Nodo(s) anterior(es): `Crear turno en Google Calendar`
  - Nodo(s) siguiente(s): None (fin del sub-workflow en el flujo feliz)

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  Si `Crear turno en Google Calendar` falla, este nodo no se ejecuta y el
  turno queda insertado en base de datos con `google_event_id = NULL` —
  no hay rollback del insert ni reintento automático de la sincronización con
  Google Calendar.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
