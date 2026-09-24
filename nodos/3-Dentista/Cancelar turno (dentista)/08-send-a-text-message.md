# Nodo 08: Send a text message (Cancelar turno (dentista))

- **ID en n8n**: `cd2d2eb0-4a01-4125-b66e-b4ffae360ac6`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: Telegram (`n8n-nodes-base.telegram`, v1.2)
- **Nombre visible**: Send a text message
- **Grupo funcional**: Aviso de errores — notificación a Dueño
- **Estado**: Productivo.

- **Descripción**:
  Avisa por Telegram a Dueño que no se pudo borrar el evento de Google
  Calendar de un turno ya cancelado.

- **Rol en el sistema**:
  El turno ya quedó cancelado en base (irreversible); si el evento de
  Calendar no se pudo borrar, alguien tiene que borrarlo a mano — este aviso
  es el mecanismo (decisión 3 de `notificacion-acciones-dentista.md`).

- **Credenciales**:
  - `Aviso de errores` (`telegramApi`, id `MPve2V985WcfShFv`).

- **Entradas**: ítem de `¿Sync exitosa?` (rama false).

- **Parámetros técnicos**:
  - `chatId`: `<TELEGRAM_CHAT_ID>` (valor real en n8n: número de chat fijo de Dueño en Telegram).
  - `text`: `=No se pudo borrar el evento de Google Calendar del turno cancelado (turno id: {{ $('Traer turno').item.json.id }}, evento: {{ $('Traer turno').item.json.google_event_id }}). Borralo a mano.`
  - `additionalFields`: `{}`.
  - `webhookId`: `aed58e0d-d6be-4bdf-a9d5-efad06f230fe`.

- **Expresiones clave**:
  - `$('Traer turno').item.json.id` / `.google_event_id` → referencia directa a `Traer turno`.

- **Comportamiento**: Envía el mensaje a un chat de Telegram fijo.

- **Salidas**: confirmación de envío de Telegram. Nodo terminal.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Sync exitosa?` (rama false).
  - Nodo(s) siguiente(s): `None`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: Texto distinto al aviso equivalente de
  "Agendar"/"Reagendar" (dentista) — ahí el aviso es de falla de
  sincronización en general; acá es específico de "borrar el evento a mano".

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
