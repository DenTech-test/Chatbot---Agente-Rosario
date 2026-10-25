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

  - Ítem de `¿Sync exitosa?` → `Avisar fallo de borrado en Calendar` (`main`, output 1 → input 0).

- **Parámetros técnicos**:

```json
{
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "=No se pudo borrar el evento de Google Calendar del turno cancelado (turno id: {{ $('Traer turno').item.json.id }}, evento: {{ $('Traer turno').item.json.google_event_id }}). Borralo a mano.",
  "additionalFields": {}
}
```

  - `webhookId`: `72102051-1c14-46c4-9adc-597aba3c5590`.

- **Expresiones clave**:

```text
=No se pudo borrar el evento de Google Calendar del turno cancelado (turno id: {{ $('Traer turno').item.json.id }}, evento: {{ $('Traer turno').item.json.google_event_id }}). Borralo a mano.
```

- **Comportamiento**:

  - Intenta enviar el aviso interno de Calendar a `<TELEGRAM_CHAT_ID>`. Luego continúa al destino conectado, incluso si el envío falla.

- **Salidas**:

  - Respuesta de Telegram o ítem de error por la salida regular; no es la respuesta final del sub-workflow.
  - Sigue por `Avisar fallo de borrado en Calendar` → `Responder cancelación confirmada` (`main`, output 0 → input 0).

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Sync exitosa?` | `main` / 1 | `Avisar fallo de borrado en Calendar` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Avisar fallo de borrado en Calendar` | `main` / 0 | `Responder cancelación confirmada` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: `continueRegularOutput`.
  - `retryOnFail`: no configurado; sin reintento explícito.
  - `alwaysOutputData`: no configurado.

- **Notas / gotchas**:

  - `onError: continueRegularOutput` permite llegar al `Responder…` final aunque Telegram falle.

- **Historial de cambios**:

  - 2026-08-07: Documentación inicial (bajo el nombre "Crear turno en
    Google Calendar", nodo nativo HTTP Request DELETE directo, renombrado
    el mismo día a "Borrar turno en Google Calendar").
  - Fecha no registrada: reemplazado el HTTP Request directo por la
    llamada al sub-workflow compartido; este nodo de aviso de Telegram es
    nuevo (no existía en la versión de 6 nodos).
  - 2026-09-24: Nota creada por primera vez con el nombre y comportamiento
    actuales, verificada contra n8n.
  - 2026-10-25: documentado W5 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:52.025Z`.
