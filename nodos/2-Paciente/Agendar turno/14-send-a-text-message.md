# Nodo 14: Send a text message

- **ID en n8n**: `53ef812b-b4a8-41d1-a761-c22373b9b639`

- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)

- **Tipo**: Telegram (`n8n-nodes-base.telegram`, v1.2)

- **Nombre visible**: Send a text message

- **Grupo funcional**: Aviso de errores — notificación a Dueño

- **Estado**: Productivo

- **Descripción**:

  Manda un mensaje de Telegram avisando que falló la sincronización con
  Calendar de un turno.

- **Rol en el sistema**:

  Aviso directo a Dueño (fuera de WhatsApp) para que se entere de fallas de
  sincronización sin tener que revisar ejecuciones de n8n.

- **Credenciales**:

  - `Aviso de errores` (`telegramApi`, id `MPve2V985WcfShFv`)

- **Entradas**:

  - Ítem de `Marcar turno con error de sync` → `Send a text message` (`main`, output 0 → input 0).

- **Parámetros técnicos**:

```json
{
  "chatId": "=<TELEGRAM_CHAT_ID>",
  "text": "= Falló la sincronización con Calendar. Turno {{ $('Preparar id para sync').item.json.id }}, dentista {{ $('Agendar turno').item.json.dentista_id }}, {{ $('Agendar turno').item.json.fecha }} {{ $('Agendar turno').item.json.hora_inicio }}",
  "additionalFields": {}
}
```

  - `webhookId`: `e47fb513-5202-4428-a922-d51c0823b74c`.

- **Expresiones clave**:

```text
= Falló la sincronización con Calendar. Turno {{ $('Preparar id para sync').item.json.id }}, dentista {{ $('Agendar turno').item.json.dentista_id }}, {{ $('Agendar turno').item.json.fecha }} {{ $('Agendar turno').item.json.hora_inicio }}
```

- **Comportamiento**:

  - Intenta enviar el aviso interno de Calendar a `<TELEGRAM_CHAT_ID>`. Luego continúa al destino conectado, incluso si el envío falla.

- **Salidas**:

  - Respuesta de Telegram o ítem de error por la salida regular; no es la respuesta final del sub-workflow.
  - Sigue por `Send a text message` → `Responder error de sincronización` (`main`, output 0 → input 0).

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Marcar turno con error de sync` | `main` / 0 | `Send a text message` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Send a text message` | `main` / 0 | `Responder error de sincronización` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: `continueRegularOutput`.
  - `retryOnFail`: no configurado; sin reintento explícito.
  - `alwaysOutputData`: no configurado.

- **Notas / gotchas**:

  - `onError: continueRegularOutput` permite llegar al `Responder…` final aunque Telegram falle.

- **Historial de cambios**:

  - Fecha exacta no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-10-08: publicado el id desde `Preparar id para sync` y `onError: continueRegularOutput`.
  - 2026-10-25: documentado W1 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:19.238Z`.
