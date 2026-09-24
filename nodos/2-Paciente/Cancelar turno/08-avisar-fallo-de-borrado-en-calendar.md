# Nodo 08: Avisar fallo de borrado en Calendar

- **ID en n8n**: `0180dfc5-ef6c-473b-a3e9-3e2dd6eb7309`
- **Workflow / archivo**: `"Cancelar turno"` (`PG4C3sSwatVgIMjx`)
- **Tipo**: Telegram (`n8n-nodes-base.telegram`, v1.2)
- **Nombre visible**: Avisar fallo de borrado en Calendar
- **Grupo funcional**: Aviso de errores — notificación a Dueño
- **Estado**: Productivo

- **Descripción**:
  Manda un mensaje de Telegram avisando que no se pudo borrar el evento de
  Google Calendar de un turno ya cancelado en base de datos.

- **Rol en el sistema**:
  Aviso directo a Dueño para que borre el evento a mano si hace falta —
  sin este aviso, el evento quedaría visible en el calendario del dentista
  sin que nadie se entere.

- **Credenciales**:
  - `Aviso de errores` (`telegramApi`, id `MPve2V985WcfShFv`)

- **Entradas**:
  - `id`, `google_event_id` (de `Traer turno`) — viene de `¿Sync exitosa?`
    (rama false).

- **Parámetros técnicos**:
  - `chatId`: `<TELEGRAM_CHAT_ID>` (valor fijo)
  - `text`: `=No se pudo borrar el evento de Google Calendar del turno
    cancelado (turno id: {{ $('Traer turno').item.json.id }}, evento: {{
    $('Traer turno').item.json.google_event_id }}). Borralo a mano.`
  - `additionalFields`: `{}` (sin opciones extra)
  - `webhookId`: `72102051-1c14-46c4-9adc-597aba3c5590`

- **Expresiones clave**:
  - `$('Traer turno').item.json.id` → id del turno cancelado.
  - `$('Traer turno').item.json.google_event_id` → id del evento que no se
    pudo borrar.

- **Comportamiento**:
  Envía el mensaje de texto armado a un chat de Telegram fijo.

- **Salidas**:
  - Confirmación de envío de Telegram.
  - Nodo terminal (no tiene salida conectada).

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Sync exitosa?` (rama false)
  - Nodo(s) siguiente(s): `None`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  A diferencia del nodo equivalente de "Agendar turno" (`Send a text
  message`, que referencia `Insertar turno` de forma potencialmente rota),
  este nodo referencia `Traer turno`, que sí corre siempre en toda
  ejecución de "Cancelar turno" — no tiene el mismo problema.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial (bajo el nombre "Crear turno en
    Google Calendar", nodo nativo HTTP Request DELETE directo, renombrado
    el mismo día a "Borrar turno en Google Calendar").
  - Fecha no registrada: reemplazado el HTTP Request directo por la
    llamada al sub-workflow compartido; este nodo de aviso de Telegram es
    nuevo (no existía en la versión de 6 nodos).
  - 2026-09-24: Nota creada por primera vez con el nombre y comportamiento
    actuales, verificada contra n8n.
