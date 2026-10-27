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

- **Entradas**:

  - Ítem de `¿Sync exitosa?` → `Send a text message` (`main`, output 1 → input 0).

- **Parámetros técnicos**:

```json
{
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "=No se pudo borrar el evento de Google Calendar del turno cancelado (turno id: {{ $('Traer turno').item.json.id }}, evento: {{ $('Traer turno').item.json.google_event_id }}). Borralo a mano.",
  "additionalFields": {}
}
```

  - `webhookId`: `aed58e0d-d6be-4bdf-a9d5-efad06f230fe`.

- **Expresiones clave**:

```text
=No se pudo borrar el evento de Google Calendar del turno cancelado (turno id: {{ $('Traer turno').item.json.id }}, evento: {{ $('Traer turno').item.json.google_event_id }}). Borralo a mano.
```

- **Comportamiento**:

  - Intenta enviar el aviso interno de Calendar a `<TELEGRAM_CHAT_ID>`. Luego continúa al destino conectado, incluso si el envío falla.

- **Salidas**:

  - Respuesta de Telegram o ítem de error por la salida regular; no es la respuesta final del sub-workflow.
  - Sigue por `Send a text message` → `Preparar mensaje de cancelación` (`main`, output 0 → input 0).

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Sync exitosa?` | `main` / 1 | `Send a text message` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Send a text message` | `main` / 0 | `Preparar mensaje de cancelación` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: `continueRegularOutput`.
  - `retryOnFail`: no configurado; sin reintento explícito.
  - `alwaysOutputData`: no configurado.

- **Notas / gotchas**:

  - `onError: continueRegularOutput` permite llegar al `Responder…` final aunque Telegram falle.

- **Historial de cambios**:

  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-25: documentado W6 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:02:01.640Z`.

  - 2026-10-26: destino cotejado con n8n: Preparar mensaje de cancelación.
